# TICKET-001: First commit contained 1 file; project files were in the home folder

**Date:** 2026-11-11 | **Severity:** Low | **Status:** Resolved | **Project:** clinic-cloud-audit

## Symptom
- `git log` and `git commit` first failed with `fatal: not a git repository`.
- After running `git init`, `git add .` and `git commit`, Git reported only `1 file changed, 23 insertions(+)` and `create mode 100644 before/main.tf`.
- `ls -a` in the project showed only `. .. before .git`. The `after/`, `docs/` and `.gitignore` I had created were missing.

## Investigation
```bash
ls -a
find ~ -maxdepth 4 -name kms.tf 2>/dev/null
# result: /home/karim/after/kms.tf
```
The file I created last was in my home folder, not in the project.

## Root cause
A new terminal opens in `~`. I ran `mkdir after`, `cat > after/main.tf` and `cat > docs/findings.md` without first running `cd ~/projects/clinic-cloud-audit`. Relative paths resolved against my home folder.

## Resolution
```bash
ls ~/after ~/docs        # confirmed they held only project files
cat ~/.gitignore
mv ~/after ~/docs ~/.gitignore ~/projects/clinic-cloud-audit/
cd ~/projects/clinic-cloud-audit
git add .
git commit -m "Add hardened version, scan evidence, findings and gitignore"
```

## Verification
`git ls-files` listed 7 files: `.gitignore`, `after/kms.tf`, `after/main.tf`, `before/main.tf`, `docs/findings.md`, `docs/scan-after.txt`, `docs/scan-before.txt`. `git log --oneline` showed 2 commits.

## Lessons learned
1. Always start a session with `cd ~/projects/clinic-cloud-audit && pwd`.
2. Run `git status --short` before every commit and compare it to what I expect.
3. A commit message that says "insecure before, hardened after" must match what is in the commit (`git show --stat`).
4. Check `pwd` before any command that creates files.
5. Recurrence (2026-12-05): I ran `nano docs/tickets/...` while inside `docs/`, so nano tried to write `docs/docs/tickets/` and failed with "No such file or directory". Same cause: wrong working directory. Fix: check the terminal title or `pwd` first.
