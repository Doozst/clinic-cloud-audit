# TICKET-006: Evidence file committed with 0 bytes

**Date:** 2026-12-05 | **Severity:** Low | **Status:** Resolved | **Project:** clinic-cloud-audit

## Symptom
`ls -l docs` showed `scan-before.txt` at 0 bytes, while the README presented it as the "before" scan evidence. A visitor opening the file would see nothing.

## Investigation
- `scan-after.txt` was 2165 bytes, so the scan worked for `after/`.
- `before/` lives in the project folder only.
- Inference (to confirm against my shell history): the first scan was run from my home folder, where `before/` does not exist. Checkov printed its error to the screen and the redirect `> docs/scan-before.txt` left an empty file.

## Root cause
Same family as TICKET-001: wrong working directory when running the command. Plus a process gap: I never opened the evidence file after creating it, and it was committed unchecked.

## Resolution
    cd ~/projects/clinic-cloud-audit && pwd
    checkov -d before/ --compact --quiet > docs/scan-before.txt
    checkov -d after/ --compact --quiet > docs/scan-after.txt
    git add docs/scan-before.txt docs/scan-after.txt
    git commit -m "Regenerate scan evidence from project root"
    git push

## Verification
    wc -c docs/scan-*.txt
    2165 docs/scan-after.txt
    6053 docs/scan-before.txt
    grep "Passed checks" docs/scan-*.txt
    scan-after.txt:  Passed checks: 33, Failed checks: 7, Skipped checks: 0
    scan-before.txt: Passed checks: 12, Failed checks: 20, Skipped checks: 0

The numbers match the README.

## Lessons learned
1. Evidence I have not opened is not evidence. Check size (`wc -c`) and read the first lines (`head`).
2. A redirect `>` creates the file even when the command fails, so an empty file can look like success.
3. Run `pwd` before any scan or command that writes output.
4. Keep a session log so the facts survive a long or interrupted conversation.
