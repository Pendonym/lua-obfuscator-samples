# lua-obfuscator-samples

A big collection of obfuscated Lua and Luau samples from a bunch of different obfuscators like Luraph, Goofyscator, LuaObfuscator, and more. Everything is sorted by obfuscator and version so it's easy to find what you're looking for.

Tens of thousands of samples and counting.

---

### What's Inside

Samples live in `samples/`, split up by obfuscator and then by version.

```
samples/
├── Luraph/
│   ├── v14.3/
│   └── v15.0/
├── LuaObfuscator/
│   └── 0.10.9/
└── Moonsec/
    └── v3/
```

---

### File Names

Every file is named after the first **16** characters of its SHA-256 hash with a `.luau` extension, like `e500e33f2cdec21f.luau`. Line endings are converted to CRLF before hashing so the same sample always gets the same name, which means no duplicates.

---

### Adding Samples

Drop your files anywhere in the repo (`.lua`, `.luau`, or `.txt`) then run the renamer. You'll need [Rust](https://rustup.rs) installed.

```
cd helpers/rename_to_hash
cargo run --release
```

It walks every folder, renames everything to its hash, and moves any duplicates to `helpers/duplicates/` along with a `duplicates.md` that says where each file used to be. If the same sample exists in both `samples/` and `needs-sorting/`, the one in `samples/` stays.

| Helper                    | What it does                                          |
| ------------------------- | ----------------------------------------------------- |
| `helpers/rename_to_hash`  | Renames samples to their hash and moves duplicates    |
| `helpers/delete_empty.py` | Lists empty files, run with `--delete` to remove them |

---

### Todo

- Sort everything left in `needs-sorting/`
- Add more obfuscators and versions

---

**Missing an obfuscator?** Open an issue or a pull request with some samples and I'll get them added :3
