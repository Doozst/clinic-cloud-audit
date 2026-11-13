# Findings: Fictional Medical-Tourism Clinic (Terraform, scanned with Checkov)

All data and resources are invented. Nothing was deployed.

**Result:** before = 12 passed / 20 failed. After = 33 passed / 7 failed.
13 findings fixed, 1 new finding (KMS key policy) fixed, 7 documented as decisions.

## Fixed

| Check | Severity | Clinic impact | Fix |
|---|---|---|---|
| CKV_AWS_20 | Critical | Patient documents publicly readable | Removed public ACL |
| CKV2_AWS_6 | Critical | No guard against future public exposure | Added public access block |
| CKV_AWS_17 | Critical | Booking database reachable from the internet | publicly_accessible = false |
| CKV_AWS_24 | Critical | SSH open to the whole internet | Restricted to admin range 10.0.0.0/24 |
| CKV_AWS_16 | Critical | Database unencrypted at rest | storage_encrypted with KMS key |
| CKV_AWS_145 | High | Bucket not encrypted with a managed key | KMS encryption by default |
| CKV_AWS_21 | High | No recovery from ransomware or deletion | Enabled versioning |
| CKV_AWS_129 | High | No database logs for investigations | Enabled log exports |
| CKV_AWS_161 | High | Password-only database logins | IAM authentication |
| CKV_AWS_293 | Medium | Database deletable by accident | Deletion protection |
| CKV_AWS_226 | Medium | Missed security patches | Auto minor upgrades |
| CKV2_AWS_64 | Medium | Key access rules not explicit | Added key policy (see lesson 1) |
| CKV_AWS_23 | Low | Undocumented firewall rules | Added descriptions |
| CKV2_AWS_60 | Low | Backups lose their labels | copy_tags_to_snapshot |

## Accepted or deferred (decisions, not ignored)

| Check | Decision | Reason | Revisit |
|---|---|---|---|
| CKV_AWS_144 cross-region replication | Accepted | Copying patient data abroad may breach data residency rules | Needs legal input |
| CKV2_AWS_61 lifecycle | Deferred | Retention period must come from law, not the scanner | Needs legal input |
| CKV_AWS_157 Multi-AZ | Accepted | Availability vs cost; depends on the clinic's downtime tolerance | Client decision |
| CKV_AWS_18 access logging | Deferred | Audit trail for patient documents; needs a hardened log bucket or central logging | Session 5 |
| CKV_AWS_118 enhanced monitoring | Deferred | Needs an extra IAM role; part of monitoring work | Session 5 |
| CKV2_AWS_62 event notifications | Accepted | Low value in this setup | None |
| CKV2_AWS_5 unattached security group | Accepted | Artifact of the toy setup (no server attached) | None |

## Lessons

1. A passing scan is not the same as secure. The KMS key policy satisfies Checkov but matches the default; real hardening separates key administrators from key users.
2. A pass can hide a gap. The database passed "has backups" and "encrypted in transit" while failing "encrypted at rest".
3. Not every failure should be fixed. Replication and retention are legal and business decisions, not scanner tasks.
4. Managed services (RDS) shift the work, they do not remove it: access, encryption settings and data remain the customer's responsibility.
