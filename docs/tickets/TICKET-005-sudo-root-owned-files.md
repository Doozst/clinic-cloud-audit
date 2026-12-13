# TICKET-005: nano "No such file or directory", then sudo created root-owned files

**Date:** 2026-12-05 | **Severity:** Low | **Status:** Resolved | **Project:** clinic-cloud-audit

## Symptom
Saving a ticket in nano failed with:

    Error writing docs/tickets/TICKET-001-wrong-directory.md: No such file or directory

The terminal title showed I was inside `~/projects/clinic-cloud-audit/docs`.

## Investigation
- `ls` inside `docs/` showed a `tickets` folder, so the folder existed, just not where nano looked.
- I was running `nano docs/tickets/...` from inside `docs/`, so the path resolved to `docs/docs/tickets/...`, which does not exist.
- Later `ls -l` showed ticket files with permissions `-rw-r--r--` while older files had `-rw-rw-r--`. Different permission patterns showed the files were created differently.

## Root cause
1. Wrong working directory with a relative path. Nano does not create missing parent folders.
2. I then re-ran the same path with `sudo nano`. `sudo` raises privileges, but "No such file or directory" is a path problem, not a permission problem, so it fixed nothing.
3. Running `sudo nano TICKET-00X...` from `docs/` created new files owned by root:root.

## Impact
Files in my own project that my normal user could not edit cleanly, and a risk of ownership problems with Git. No data was lost. This was operational, not an attack: privilege escalation means an attacker gaining extra access, which did not happen. The real security point is least privilege: using sudo by reflex means a typo runs with root rights.

## Resolution
    cd ~/projects/clinic-cloud-audit && pwd
    sudo chown -R <user>:<user> docs
    mv docs/TICKET-002-*.md docs/TICKET-003-*.md docs/TICKET-004-*.md docs/tickets/
    nano docs/tickets/TICKET-00X-....md      # edited as my own user

`chown <user>:<user>` changes both the owner and the group (`chgrp` would change only the group).

## Verification
`ls -l docs docs/tickets` showed every file as `<user> <user>`, the stray checksum file was moved out of the repo, and `git status --short` showed only the intended ticket files.

## Lessons learned
1. Read the error literally: "No such file or directory" means check the path (`pwd`, `ls`). "Permission denied" means check ownership or permissions.
2. `pwd` before creating or editing files.
3. Use sudo only for system-level tasks (installing software, system settings), not for editing my own project files.
4. After any sudo that touches the project, run `ls -l` and fix ownership immediately.
