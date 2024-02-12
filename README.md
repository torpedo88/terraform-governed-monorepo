# Terraform Governed Monorepo

## Why I Built This

Terraform sprawl without governance leads to three predictable failures:

1. **Drift** - Manual changes accumulate. Nobody knows what's actually deployed vs. what's in code.
2. **Cost overruns** - Resources get created without ownership tags. Nobody knows who to bill. Zombie infrastructure lives forever.
3. **Security gaps** - Public S3 buckets, wide-open security groups, unencrypted databases. Each one is a headline waiting to happen.

This repository treats those problems as engineering problems, not process problems. Governance is encoded in OPA policies, enforced in CI, and verified nightly.

## Problem Statement

Most Terraform setups start simple: one directory, one state file, `terraform apply` from a laptop. Then it grows. Somebody copies a directory for staging. Somebody else creates a "quick" module. Within six months you have:

- Inconsistent resource naming across environments
- No policy enforcement before apply
- State files in S3 buckets nobody remembers creating
- Modules with no documentation or versioning
- Zero visibility into configuration drift

This repo is a reference architecture that solves all of the above from day one.

## Architecture

```
terraform-governed-monorepo/
├── environments/          # Per-environment configurations
│   ├── dev/
│   ├── staging/
│   └── prod/
├── modules/               # Reusable, versioned modules
│   ├── vpc/
│   ├── eks/
│   └── rds/
├── policies/              # OPA/Rego policy-as-code
├── .github/workflows/     # CI/CD and drift detection
├── scripts/               # Automation helpers
├── runbooks/              # Operational documentation
└── docs/                  # Design and governance docs
```

**Key design choices:**

- Environments are isolated directories with their own state, not workspaces. This gives hard boundaries between blast radii.
- Modules are local (in-repo). Pin them to git tags or commit SHAs when you extract them to a registry.
- Policies run in CI via Conftest. A failing policy blocks the merge. No exceptions, no overrides without a policy change.
- Drift detection runs nightly on a cron. Detected drift opens a GitHub Issue so it cannot be ignored.

## Usage

### Prerequisites

- Terraform >= 1.5
- tflint
- conftest (OPA)
- AWS credentials configured

### Common Commands

```bash
# Format all Terraform files
make fmt

# Validate a specific environment
make validate-dev

# Run policy checks
make lint

# Plan for dev
make plan-dev

# Apply to dev (CI only for staging/prod)
make apply-dev
```

### Adding a New Environment

See [runbooks/adding-new-environment.md](runbooks/adding-new-environment.md).

### Creating or Updating Modules

See [runbooks/module-development.md](runbooks/module-development.md).

## Design Tradeoffs

| Decision | Tradeoff |
|---|---|
| **Directories over workspaces** | More files to maintain, but hard isolation between environments. A bad apply in dev cannot touch prod state. |
| **Local modules over registry** | Atomic commits across module + consumer. Loses independent versioning. Extract to registry when team size exceeds ~5. |
| **OPA over Sentinel** | Open source, no vendor lock-in. Sentinel has better Terraform integration but requires Terraform Cloud. |
| **Nightly drift detection** | Catches manual changes within 24 hours. Real-time detection requires Terraform Cloud or a custom controller. |
| **Single repo over multi-repo** | Easier to enforce consistent policies. Gets unwieldy past ~50 modules. Split by domain boundary at that point. |
| **Makefile over Terragrunt** | Zero additional dependencies. Terragrunt adds DRY config but also adds a layer of abstraction that new team members must learn. |

## Cost Notes

- All resources are tagged with `CostCenter` and `Owner` tags, enforced by OPA policy. This enables AWS Cost Explorer filtering by team/project.
- The EKS module defaults to `t3.medium` nodes in dev, `m5.large` in prod. Review instance types before applying.
- RDS uses `db.t3.medium` in dev with no Multi-AZ. Prod uses Multi-AZ by default. Expect roughly 2x the RDS cost in prod.
- Budget alerts are not provisioned by this repo. See [docs/cost-management.md](docs/cost-management.md) for the recommended setup.
- Drift detection runs `terraform plan` nightly. This is API-call-only and incurs no AWS cost, but does count against API rate limits.
