# Governance Model

## Policy-as-Code

This repository enforces governance through OPA (Open Policy Agent) policies written in Rego. Policies are evaluated against the Terraform plan JSON output before any infrastructure changes are applied.

### How It Works

1. Developer opens a PR with Terraform changes
2. CI runs `terraform plan` and exports the plan as JSON
3. Conftest evaluates all `.rego` policies against the plan JSON
4. If any policy returns a `deny` message, the CI job fails and the PR cannot be merged
5. Once all policies pass and the PR is approved, merging to main triggers `terraform apply`

### Current Policies

| Policy | File | What It Enforces |
|---|---|---|
| No public S3 | `policies/no-public-s3.rego` | S3 buckets cannot have public ACLs or missing public access blocks |
| Required tags | `policies/require-tags.rego` | All resources must have CostCenter, Owner, Environment, ManagedBy tags |
| No wide security groups | `policies/no-wide-security-groups.rego` | Security groups cannot allow ingress from 0.0.0.0/0 or ::/0 |
| Require encryption | `policies/require-encryption.rego` | RDS, EBS, EFS, and S3 must have encryption enabled |

### Adding a New Policy

1. Create a new `.rego` file in `policies/`
2. Use a unique package name (e.g., `package terraform.<domain>`)
3. Define `deny` rules that return human-readable error messages
4. Test locally: `conftest test tfplan.json -p policies/`
5. Open a PR. The policy will be enforced on all subsequent PRs.

## Change Management

### Dev

- Any team member can merge to dev after CI passes
- No manual approval required

### Staging

- CI must pass
- One approval required from a team member

### Prod

- CI must pass
- Two approvals required, at least one from a senior engineer
- GitHub Environment protection rules enforce this
- Apply runs sequentially (one environment at a time)

## Drift Management

Nightly drift detection runs `terraform plan` for each environment. If the plan shows changes, a GitHub Issue is created automatically. See [runbooks/handling-drift.md](../runbooks/handling-drift.md).

## Audit Trail

All changes flow through PRs, which provides:

- Who proposed the change
- What the Terraform plan showed
- Who approved it
- When it was applied
- Whether policies passed

GitHub's audit log combined with AWS CloudTrail gives full visibility into both the intent (PR) and the effect (API calls).
