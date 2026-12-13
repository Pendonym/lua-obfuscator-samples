use chrono::Local;
use rayon::prelude::*;
use sha2::{Digest, Sha256};
use std::collections::HashMap;
use std::ffi::OsStr;
use std::fs::{self, File, OpenOptions};
use std::io::Write;
use std::path::{Path, PathBuf};
use walkdir::{DirEntry, WalkDir};

const EXTENSIONS: [&str; 4] = ["lua", "luau", "txt", "json"];

struct Entry {
    path: PathBuf,
    needs_fix: bool,
}

fn has_ext(p: &Path) -> bool {
    p.extension().and_then(|e| e.to_str()).map_or(false, |e| {
        EXTENSIONS.contains(&e.to_ascii_lowercase().as_str())
    })
}

fn target_ext(p: &Path) -> &'static str {
    match p.extension().and_then(|e| e.to_str()) {
        Some(e) if e.eq_ignore_ascii_case("json") => "json",
        _ => "luau",
    }
}

fn rel(root: &Path, p: &Path) -> String {
    p.strip_prefix(root)
        .unwrap_or(p)
        .to_string_lossy()
        .replace('\\', "/")
}

fn hex(bytes: &[u8]) -> String {
    bytes.iter().map(|b| format!("{:02x}", b)).collect()
}

fn normalize_crlf(raw: &[u8]) -> Vec<u8> {
    let mut out = Vec::with_capacity(raw.len() + raw.len() / 16);
    let mut i = 0;
    while i < raw.len() {
        match raw[i] {
            b'\r' => {
                out.extend_from_slice(b"\r\n");
                if i + 1 < raw.len() && raw[i + 1] == b'\n' {
                    i += 1;
                }
            }
            b'\n' => out.extend_from_slice(b"\r\n"),
            b => out.push(b),
        }
        i += 1;
    }
    out
}

fn trim_blank_edges(data: &[u8]) -> Vec<u8> {
    let is_ws = |b: u8| matches!(b, b' ' | b'\t' | b'\r' | b'\n');

    let mut end = data.len();
    while end > 0 && is_ws(data[end - 1]) {
        end -= 1;
    }

    let mut start = 0;
    let mut i = 0;
    while i < end {
        match data[i] {
            b'\n' => start = i + 1,
            b' ' | b'\t' | b'\r' => {}
            _ => break,
        }
        i += 1;
    }

    data[start..end].to_vec()
}

fn normalize(raw: &[u8]) -> Vec<u8> {
    trim_blank_edges(&normalize_crlf(raw))
}

fn find_repo_root() -> PathBuf {
    if let Ok(exe) = std::env::current_exe() {
        for a in exe.ancestors() {
            if a.file_name()
                .map_or(false, |n| n.eq_ignore_ascii_case("helpers"))
            {
                if let Some(parent) = a.parent() {
                    return parent.to_path_buf();
                }
            }
        }
    }
    std::env::current_dir().unwrap()
}

fn unique_dest(dir: &Path, name: &OsStr) -> PathBuf {
    let p = Path::new(name);
    let stem = p.file_stem().unwrap_or(name).to_string_lossy().to_string();
    let ext = p
        .extension()
        .map(|e| format!(".{}", e.to_string_lossy()))
        .unwrap_or_default();
    let mut c = dir.join(name);
    let mut n = 1;
    while c.exists() {
        c = dir.join(format!("{stem}_{n}{ext}"));
        n += 1;
    }
    c
}

fn move_file(from: &Path, to: &Path) -> std::io::Result<()> {
    if fs::rename(from, to).is_ok() {
        return Ok(());
    }
    fs::copy(from, to)?;
    fs::remove_file(from)
}

struct DupLog {
    path: PathBuf,
    file: Option<File>,
}

impl DupLog {
    fn write(&mut self, root: &Path, original: &Path, kept: &Path, moved: &Path) {
        if self.file.is_none() {
            let is_new = !self.path.exists();
            let mut f = OpenOptions::new()
                .create(true)
                .append(true)
                .open(&self.path)
                .expect("could not open duplicates log");
            if is_new {
                writeln!(f, "# Duplicates\n").ok();
                writeln!(
                    f,
                    "Files moved here by `rename_to_hash` because an identical file already existed.\n"
                )
                .ok();
                writeln!(
                    f,
                    "| Moved | Original location | Identical to (kept) | Now at |"
                )
                .ok();
                writeln!(f, "|---|---|---|---|").ok();
            }
            self.file = Some(f);
        }
        writeln!(
            self.file.as_mut().unwrap(),
            "| {} | `{}` | `{}` | `{}` |",
            Local::now().format("%Y-%m-%d %H:%M:%S"),
            rel(root, original),
            rel(root, kept),
            rel(root, moved)
        )
        .ok();
    }
}

fn main() {
    let repo_root = fs::canonicalize(find_repo_root()).expect("bad repo root");
    let scan_root = match std::env::args().nth(1) {
        Some(p) => fs::canonicalize(p).expect("bad folder argument"),
        None => repo_root.clone(),
    };
    let dupes_dir = repo_root.join("helpers").join("duplicates");
    let dupes_log_path = dupes_dir.join("duplicates.md");

    println!("Scanning: {}", scan_root.display());

    let skip = |e: &DirEntry| -> bool {
        if !e.file_type().is_dir() {
            return false;
        }
        let name = e.file_name().to_string_lossy();
        name == ".git"
            || name == "node_modules"
            || e.path() == dupes_dir
            || (name == "target"
                && e.path()
                    .parent()
                    .map_or(false, |p| p.join("Cargo.toml").exists()))
    };

    let files: Vec<PathBuf> = WalkDir::new(&scan_root)
        .into_iter()
        .filter_entry(|e| !skip(e))
        .filter_map(Result::ok)
        .filter(|e| e.file_type().is_file() && has_ext(e.path()))
        .map(|e| e.into_path())
        .collect();

    println!(
        "Found {} candidate file(s), hashing in parallel...",
        files.len()
    );

    let hashed: Vec<((String, &'static str), Entry)> = files
        .par_iter()
        .filter_map(|p| {
            let raw = match fs::read(p) {
                Ok(r) => r,
                Err(e) => {
                    eprintln!("Skipped: {} ({})", rel(&repo_root, p), e);
                    return None;
                }
            };
            let fixed = if std::str::from_utf8(&raw).is_ok() {
                normalize(&raw)
            } else {
                raw.clone()
            };
            let hash = hex(&Sha256::digest(&fixed));
            Some((
                (hash, target_ext(p)),
                Entry {
                    path: p.clone(),
                    needs_fix: fixed != raw,
                },
            ))
        })
        .collect();

    let mut map: HashMap<(String, &'static str), Vec<Entry>> = HashMap::new();
    for (k, e) in hashed {
        map.entry(k).or_default().push(e);
    }
    let mut groups: Vec<((String, &'static str), Vec<Entry>)> = map.into_iter().collect();
    groups.sort_by(|a, b| a.0.cmp(&b.0));

    println!(
        "{} unique file(s). Renaming and moving duplicates...\n",
        groups.len()
    );

    let mut renamed = 0usize;
    let mut already = 0usize;
    let mut moved_count = 0usize;
    let mut log = DupLog {
        path: dupes_log_path.clone(),
        file: None,
    };
    let total_groups = groups.len();

    for (i, ((hash, ext), members)) in groups.iter_mut().enumerate() {
        if i > 0 && i % 5000 == 0 {
            println!("...{} / {}", i, total_groups);
        }
        let target_name = format!("{}.{}", &hash[..16], ext);

        let unsorted = |e: &Entry| {
            rel(&repo_root, &e.path)
                .split('/')
                .any(|c| c.eq_ignore_ascii_case("needs-sorting"))
        };
        let named_ok = |e: &Entry| {
            e.path.file_name().map_or(false, |n| {
                n.to_string_lossy().eq_ignore_ascii_case(&target_name)
            })
        };
        members.sort_by(|a, b| {
            unsorted(a)
                .cmp(&unsorted(b))
                .then((!named_ok(a)).cmp(&!named_ok(b)))
                .then(a.path.cmp(&b.path))
        });

        let keeper = &members[0];
        let mut final_path = keeper.path.clone();

        if keeper.needs_fix {
            match fs::read(&keeper.path) {
                Ok(raw) => {
                    if let Err(e) = fs::write(&keeper.path, normalize(&raw)) {
                        eprintln!("Could not rewrite {}: {}", rel(&repo_root, &keeper.path), e);
                    }
                }
                Err(e) => eprintln!("Could not read {}: {}", rel(&repo_root, &keeper.path), e),
            }
        }

        let target_path = keeper.path.with_file_name(&target_name);
        let keeper_named_ok = keeper.path.file_name().map_or(false, |n| {
            n.to_string_lossy().eq_ignore_ascii_case(&target_name)
        });

        if keeper_named_ok {
            already += 1;
        } else if target_path.exists() {
            eprintln!(
                "WARNING: {} exists with different content, left alone: {}",
                rel(&repo_root, &target_path),
                rel(&repo_root, &keeper.path)
            );
        } else {
            match fs::rename(&keeper.path, &target_path) {
                Ok(_) => {
                    renamed += 1;
                    final_path = target_path;
                }
                Err(e) => eprintln!("Could not rename {}: {}", rel(&repo_root, &keeper.path), e),
            }
        }

        for dup in &members[1..] {
            if let Err(e) = fs::create_dir_all(&dupes_dir) {
                eprintln!("Could not create duplicates folder: {}", e);
                break;
            }
            let moved_path = unique_dest(&dupes_dir, dup.path.file_name().unwrap());
            match move_file(&dup.path, &moved_path) {
                Ok(_) => {
                    log.write(&repo_root, &dup.path, &final_path, &moved_path);
                    moved_count += 1;
                    println!(
                        "Duplicate moved: {} -> {}",
                        rel(&repo_root, &dup.path),
                        rel(&repo_root, &moved_path)
                    );
                }
                Err(e) => eprintln!("Could not move {}: {}", rel(&repo_root, &dup.path), e),
            }
        }
    }

    println!(
        "\nDone. {} renamed, {} already correct, {} duplicate(s) moved to {}.",
        renamed,
        already,
        moved_count,
        rel(&repo_root, &dupes_dir)
    );
    if moved_count > 0 {
        println!("Log: {}", rel(&repo_root, &dupes_log_path));
    }
}

trait LenHint {
    fn len_hint(&self) -> usize;
}
impl<T> LenHint for Vec<T> {
    fn len_hint(&self) -> usize {
        self.len()
    }
}
