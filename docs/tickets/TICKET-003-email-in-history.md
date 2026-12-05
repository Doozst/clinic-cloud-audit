# TICKET-003: Personal email address in commit history before first push

**Date:** 2026-11-13 / 2026-11-14 | **Severity:** Medium (privacy) | **Status:** Resolved before publication | **Project:** clinic-cloud-audit

## Symptom
```bash
git log --format='%an <%ae>'
# Doozst <[personal email redacted]>
# Doozst <[personal email redacted]>
```
Both local commits carried my personal email address. The repo was about to be published.

## Root cause
Git uses the identity in `git config`, which held my personal address. GitHub's setting "Keep my email addresses private" was already On, but it only affects web-based Git operations. Commits made on the command line use whatever my local config says. The setting "Block command line pushes that expose my email" was Off, so nothing would have stopped the push.

## Resolution
```bash
git config --global user.name "Doozst"
git config --global user.email "91382894+Doozst@users.noreply.github.com"
git rebase --root --exec "git commit --amend --no-edit --reset-author"
```
This rewrites both commits with the noreply address. It was safe because nothing had been pushed. I also turned On "Block command line pushes that expose my email" in GitHub settings.

## Verification
```bash
git log --format='%an <%ae>'
# Doozst <91382894+Doozst@users.noreply.github.com>
# Doozst <91382894+Doozst@users.noreply.github.com>
```
The push succeeded, and the repository page showed no personal address.

## Lessons learned
1. Set `user.name` and `user.email` before the first commit, and check them with `git config --global --list`.
2. History rewrite is cheap before publishing and costly after: a pushed email stays in clones and forks.
3. Enable the "block pushes that expose my email" guard.
4. Screenshots of settings pages can contain my email. Crop or blur them before posting.
5. The same rule applies to secrets: assume anything public is copied, and revoke before cleaning history.
