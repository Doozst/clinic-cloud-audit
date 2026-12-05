# TICKET-002: Terraform block pasted into the shell, "command not found" errors

**Date:** 2026-11-11 | **Severity:** Low | **Status:** Resolved | **Project:** clinic-cloud-audit

## Symptom
Pasting the KMS key block at the prompt produced:
- `Command 'data' not found`, `Command 'resource' not found`
- `description: command not found`, `enable_key_rotation: command not found`
- `bash: syntax error near unexpected token '('`
- `bash: arn:aws:iam::${data.aws_caller_identity.current.account_id}:root: bad substitution`

## Root cause
I pasted file content straight into the shell. Bash treats every line as a command, so the HCL (Terraform syntax) was parsed as shell commands. The `${...}` text was also interpreted as a shell variable.

## Impact
None. No file was modified, because bash never ran a valid command from that block.

## Resolution
```bash
# 1. remove the old KMS block from main.tf
sed -i '/^resource "aws_kms_key" "clinic"/,/^}/d' after/main.tf
grep -c aws_kms_key after/main.tf      # printed 2

# 2. write the new block into its own file
cat > after/kms.tf <<'EOF'
... new KMS block ...
EOF
```
The `grep` printed 2, not the 1 I was told to expect. I checked why: the key is referenced twice (the bucket encryption and the database), and the old `resource` line was gone. So the result was correct and the expected number was wrong.

## Verification
```bash
checkov -d after/ --compact --quiet
# Passed checks: 33, Failed checks: 7
```
The KMS key policy finding (CKV2_AWS_64) was gone.

## Lessons learned
1. A terminal runs commands. File content must go through a file-writing command (`nano`, or `cat > file <<'EOF'`).
2. Quoting the delimiter (`'EOF'`) stops the shell from expanding `${...}`.
3. Check what a count means before judging it: `grep -n aws_kms_key` shows the matching lines, and a count alone does not.
4. Verify the result with the scanner, not by assumption.
