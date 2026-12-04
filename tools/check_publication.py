#!/usr/bin/env python3
"""
check_publication.py

Checks a project before its repository goes public (Playbook Part V → Public and Private
Content). Run it from the project root at the end of Phase 5, after check_figures.py:

    python3 tools/check_publication.py

It reads only files Git tracks (so ignored data and private files are skipped) and reports:

  1. Template comments left in Markdown (<!-- ... -->). They do not show on GitHub's page but
     do show in the raw file, and they are written for the author, not the reader.
  2. Template placeholders: {{NAME}}, "To be defined in Phase ...", "[Project subtitle]",
     "[Dataset name...", "[Method, rule or definition]", and table rows with no content.
  3. Absolute local paths (/Users/..., /home/..., C:\\Users\\...) in any tracked text file,
     including notebook outputs and Tableau workbooks. They expose folder and user names and
     break on any other machine.
  4. Private notes committed by mistake (learning_notes*.md). Those belong in the private
     analyst-knowledge-base repository.
  5. Scaffolding left from new_project.py:
       - template text in .sql files ("SQL goes here", "Describe ...", {{NAME}}, "To be
         defined in Phase ..."): an untouched stub is deleted, a used file is filled in;
       - .gitkeep files: in a folder that now holds other files the .gitkeep is not needed,
         and a folder holding only a .gitkeep was never used (delete it, and its line in
         the README's folder tree);
       - a .figures-allow with no figures listed, only the template's comment lines;
       - template placeholder values in .env.example (e.g. bigquery-public-data.dataset_name).
         Values that are private to each user, such as GCP_PROJECT_ID, stay placeholders.

Exit code 0 when nothing is found, 1 otherwise. It is not a commit hook: comments and
placeholders are expected while the project is in progress.
"""

import re
import subprocess
import sys
from pathlib import Path

COMMENT = re.compile(r"<!--.*?-->", re.S)
PLACEHOLDERS = [
    re.compile(r"\{\{[A-Z_]+\}\}"),
    re.compile(r"To be defined in Phase \d"),
    re.compile(r"\[(Project subtitle|Dataset name[^\]]*|Method, rule or definition|One paragraph[^\]]*)\]"),
]
EMPTY_ROW = re.compile(r"^\|(\s*\|)+\s*$", re.M)          # | | | with nothing in any cell
LOCAL_PATH = re.compile(r"(/Users/[^/\s\"']+|/home/[^/\s\"']+|[A-Za-z]:\\\\?Users\\\\?[^\\\s\"']+)")
PRIVATE = re.compile(r"(^|/)learning_notes[^/]*\.md$")

# Scaffolding from new_project.py (check 5).
SQL_TEMPLATE_TEXT = [
    re.compile(r"SQL goes here\."),
    re.compile(r"Describe (the purpose of this script|what this section accomplishes|the analytical objective)\."),
    re.compile(r"(Document important assumptions|Record dependencies where applicable)\."),
]
# .env.example values that are the template's own examples, not a setting the project uses.
ENV_PLACEHOLDER_VALUE = re.compile(r"dataset_name|table_name|<[^>]+>")
TEXT_SUFFIXES = {".md", ".ipynb", ".py", ".sql", ".txt", ".csv", ".json", ".html", ".twb", ".yaml", ".yml", ".toml", ".cfg"}
SKIP = {"tools/check_publication.py"}  # this file contains the patterns it looks for
SKIP_DIRS = (".github/", "tools/")      # PR template comments are prompts on purpose; tools/ holds the checks themselves, whose patterns would match


def tracked_files():
    out = subprocess.run(["git", "ls-files"], capture_output=True, text=True)
    if out.returncode != 0:
        sys.exit("Run from the project root, inside the Git repository.")
    return [Path(p) for p in out.stdout.splitlines()]


def line_of(text, index):
    return text.count("\n", 0, index) + 1


def scaffolding_problems(files):
    """Check 5: files new_project.py created that were never used or never filled in."""
    problems = []
    names = {p.as_posix() for p in files}
    for path in files:
        name = path.as_posix()
        if path.name == ".gitkeep":
            folder = path.parent.as_posix()
            others = [n for n in names if n != name and n.startswith(folder + "/")]
            if others:
                problems.append(f"{name}: not needed, the folder now holds files; delete the .gitkeep")
            else:
                problems.append(f"{name}: folder never used; delete it and its line in the README folder tree")
        elif name == ".figures-allow" and path.is_file():
            lines = [l.strip() for l in path.read_text(encoding="utf-8").splitlines() if l.strip()]
            if all(l.startswith("#") for l in lines):
                problems.append(f"{name}: no figures listed, only the template comments; delete the file")
        elif name == ".env.example" and path.is_file():
            for i, line in enumerate(path.read_text(encoding="utf-8").splitlines(), start=1):
                if "=" in line and not line.lstrip().startswith("#"):
                    key, value = line.split("=", 1)
                    if ENV_PLACEHOLDER_VALUE.search(value):
                        problems.append(f"{name}:{i}: template placeholder value: {key.strip()}={value.strip()}")
    return problems


def main():
    problems = []
    files = tracked_files()
    problems += scaffolding_problems([p for p in files if not p.as_posix().startswith(SKIP_DIRS)])
    for path in files:
        name = path.as_posix()
        if name in SKIP or name.startswith(SKIP_DIRS):
            continue
        if PRIVATE.search(name):
            problems.append(f"{name}: private learning notes; remove with `git rm --cached` and keep them in analyst-knowledge-base")
            continue
        if path.suffix.lower() not in TEXT_SUFFIXES or not path.is_file():
            continue
        try:
            text = path.read_text(encoding="utf-8")
        except UnicodeDecodeError:
            continue

        if path.suffix.lower() == ".md":
            for m in COMMENT.finditer(text):
                snippet = " ".join(m.group(0).split())[:70]
                problems.append(f"{name}:{line_of(text, m.start())}: template comment: {snippet}")
            for rx in PLACEHOLDERS:
                for m in rx.finditer(text):
                    problems.append(f"{name}:{line_of(text, m.start())}: placeholder: {m.group(0)}")
            for m in EMPTY_ROW.finditer(text):
                problems.append(f"{name}:{line_of(text, m.start())}: empty table row")

        if path.suffix.lower() == ".sql":
            # One line per file: an untouched stub has many template lines, and the fix is the same for all.
            found = sorted((line_of(text, m.start()), m.group(0))
                           for rx in SQL_TEMPLATE_TEXT + PLACEHOLDERS for m in rx.finditer(text))
            if found:
                first_line, first_text = found[0]
                problems.append(f"{name}:{first_line}: SQL template text on {len(found)} line(s), "
                                f"first: {first_text}")

        for m in LOCAL_PATH.finditer(text):
            problems.append(f"{name}:{line_of(text, m.start())}: absolute local path: {m.group(0)}")

    if problems:
        print(f"{len(problems)} item(s) to fix before publishing:\n")
        for p in problems:
            print("  - " + p)
        return 1
    print("Ready to publish: no template comments, placeholders, local paths, private notes or scaffolding found.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
