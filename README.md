# Clinic Cloud Audit

A hands-on cloud security project: a **fictional medical-tourism clinic** described as Infrastructure as Code (Terraform), scanned with Checkov, hardened, and documented.

> All resources and data are invented. Nothing was deployed to any cloud account.

## Why this project
Clinics hold the most sensitive kind of personal data. Cloud misconfigurations (public storage, exposed databases, open SSH) are a common cause of leaks. This repo shows the audit workflow: find, rank by clinic impact, fix, verify, explain.

## Result
| | Passed | Failed |
|---|---|---|
| `before/` (insecure on purpose) | 12 | 20 |
| `after/` (hardened) | 33 | 7 |

The 7 remaining findings are documented decisions (legal, cost, or out of scope), not oversights. See [docs/findings.md](docs/findings.md).

## Structure
- `before/main.tf`: deliberately insecure setup
- `after/`: hardened version (`main.tf`, `kms.tf`)
- `docs/findings.md`: findings table with severity, clinic impact, and decision
- `docs/scan-before.txt`, `docs/scan-after.txt`: raw scanner output

## Run it yourself
Install Checkov, then scan each folder:

    pipx install checkov
    checkov -d before/ --compact --quiet
    checkov -d after/ --compact --quiet

## Key lessons
1. A passing scan is not the same as secure.
2. Not every failure should be "fixed": some are legal or business decisions.
3. Managed services shift security work to the customer, they do not remove it.

## Scope note
This is an educational lab. It is not legal advice and is not a compliance certification.
