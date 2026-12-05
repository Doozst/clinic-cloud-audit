# TICKET-004: Push succeeded but the README was missing on GitHub

**Date:** 2026-11-14 | **Severity:** Low | **Status:** Resolved | **Project:** clinic-cloud-audit

## Symptom
- The repository page showed 2 commits and the folders `after`, `before`, `docs`, plus `.gitignore`, but **no README**.
- `git ls-files` listed 7 files and no `README.md`.
- At one point I also opened `github.com/new` with "Add README" switched On, intending to fix it there.

## Root cause
I ran `nano README.md` and then moved on without saving (Ctrl+O, Enter, Ctrl+X) and without `git add` and `git commit`. I pushed without running `git status --short`, so the missing file never showed up.

## Why creating the README on GitHub would have been wrong
The repo already existed with my history. A README created on the GitHub side makes a commit my computer does not have, so my next `git push` would be rejected until I merged two diverging histories. I closed the form without submitting it.

## Resolution
```bash
cd ~/projects/clinic-cloud-audit
ls README.md                 # file missing
cat > README.md <<'EOF'
... README text ...
EOF
git add README.md
git commit -m "Add README"
git push
```

## Verification
The README rendered under the file list on `github.com/Doozst/clinic-cloud-audit`, and `git log --format='%an <%ae> %s'` showed 3 commits under the noreply address.

## Lessons learned
1. Run `git status --short` before every commit and push.
2. Verify on the remote after pushing, not only locally.
3. Never create content on the remote side when a local history already exists.
4. A secret-scan grep (`grep -i password`) matched a harmless table row, which is a false positive. Read each hit before reacting to it.
