import os
import sys

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
REPO_ROOT = os.path.dirname(SCRIPT_DIR)

args = [a for a in sys.argv[1:] if not a.startswith("--")]
DELETE = "--delete" in sys.argv
WHITESPACE = "--whitespace" in sys.argv

SRC_DIR = os.path.abspath(args[0]) if args else REPO_ROOT
EXTENSIONS = (".lua", ".luau", ".txt")
SKIP_DIRS = {".git", "node_modules"}
DUPES_DIR = os.path.normcase(os.path.join(SCRIPT_DIR, "duplicates"))


def rel(path):
    try:
        return os.path.relpath(path, REPO_ROOT).replace("\\", "/")
    except ValueError:
        return path.replace("\\", "/")


def is_empty(path):
    size = os.path.getsize(path)
    if size == 0:
        return True
    if WHITESPACE and size <= 65536:
        with open(path, "rb") as f:
            return f.read().strip() == b""
    return False


print("Scanning:", SRC_DIR)
print("Mode:", "DELETE" if DELETE else "dry run (pass --delete to actually remove)")
print()

found = 0
deleted = 0

for root, dirs, files in os.walk(SRC_DIR):
    dirs[:] = [
        d for d in dirs
        if d not in SKIP_DIRS
        and os.path.normcase(os.path.abspath(os.path.join(root, d))) != DUPES_DIR
    ]

    for name in files:
        if not name.lower().endswith(EXTENSIONS):
            continue
        path = os.path.join(root, name)
        try:
            if not is_empty(path):
                continue
            found += 1
            if DELETE:
                os.remove(path)
                deleted += 1
                print("Deleted:", rel(path))
            else:
                print("Empty:", rel(path))
        except Exception as e:
            print("Skipped:", rel(path), e)

print()
if DELETE:
    print(f"Done. {deleted} empty file(s) deleted.")
else:
    print(f"Done. {found} empty file(s) found. Run again with --delete to remove them.")