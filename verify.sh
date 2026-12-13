#!/usr/bin/env bash
# Pre-flight check for the repo. Read-only apart from 'git fetch'.
cd "$(git rev-parse --show-toplevel)" || exit 2
fail=0
ok()  { echo "PASS  $1"; }
bad() { echo "FAIL  $1"; fail=1; }

# 1. clean and in sync with GitHub
[ -z "$(git status --porcelain)" ] && ok "working tree clean" || bad "uncommitted changes (git status)"
if git fetch -q 2>/dev/null && [ "$(git rev-parse HEAD)" = "$(git rev-parse '@{u}' 2>/dev/null)" ]; then
  ok "in sync with GitHub"
else
  bad "not in sync with GitHub (or fetch failed)"
fi

# 2. no username, home path or email in tracked files
name=$(id -un)
pattern="/home/|${name:?}|[[:alnum:]._%+-]+@[[:alnum:].-]+\.[[:alpha:]]{2,}"
hits=$(git grep -nIiE "$pattern" -- . ':!verify.sh')
hits=$(echo "$hits" | grep -v "TICKET-003.*users\.noreply\.github\.com")
[ -z "$hits" ] && ok "no personal data found" || { bad "possible personal data:"; echo "$hits"; }

# 3. license tracked
git ls-files --error-unmatch LICENSE >/dev/null 2>&1 && ok "LICENSE tracked" || bad "LICENSE not tracked"

# 4. tag on GitHub
git ls-remote --exit-code --tags origin refs/tags/v0.1 >/dev/null 2>&1 && ok "v0.1 on GitHub" || bad "v0.1 not on GitHub"

# 5. scan (information only: accepted findings still exist)
if command -v checkov >/dev/null; then
  checkov -d after/ --compact --quiet; echo "INFO  checkov exit code: $?"
else
  bad "checkov not installed"
fi
exit $fail
