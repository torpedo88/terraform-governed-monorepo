# Cost Management

## Tagging Strategy

All resources are tagged via the AWS provider `default_tags` block. The OPA policy `require-tags.rego` enforces the following tags on every resource:

| Tag | Purpose | Example |
|---|---|---|
| `CostCenter` | Maps to internal billing code | `engineering` |
| `Owner` | Team responsible for the resource | `platform-team` |
| `Environment` | Deployment environment | `dev`, `staging`, `prod` |
| `ManagedBy` | How the resource is managed | `terraform` |

## AWS Cost Explorer

With consistent tags, use Cost Explorer to:

1. Filter costs by `CostCenter` to see per-team spend
2. Filter by `Environment` to compare dev vs. prod costs
3. Filter by `Owner` to identify which team to contact about unexpected spend

## Budget Alerts

Set up AWS Budgets for each environment. Recommended thresholds:

```
Dev:     $500/month  - alert at 80%, 100%
Staging: $1000/month - alert at 80%, 100%
Prod:    $5000/month - alert at 50%, 80%, 100%, 120%
```

Configure alerts to go to a Slack channel or PagerDuty for prod.

AWS Budgets can be provisioned via Terraform but are intentionally excluded from this repo to avoid circular dependencies (budget alerts about the infrastructure that creates them). Manage budgets in a separate administrative account or via the AWS console.

## Cost Optimization Practices

- **Dev environments**: Use smaller instance types (`t3.medium` for EKS, `db.t3.medium` for RDS). Consider shutting down outside business hours.
- **Staging**: Size to match prod topology but with fewer nodes. Use reserved instances only if staging runs 24/7.
- **Prod**: Use reserved instances or savings plans for baseline capacity. Use on-demand or spot for burst.
- **NAT Gateways**: Each AZ has its own NAT gateway. In dev, consider reducing to a single NAT gateway to save roughly $30/month per removed gateway.
- **RDS**: Dev has no Multi-AZ (saves ~50% on RDS cost). Prod has Multi-AZ enabled.

## Identifying Waste

Run a monthly review:

1. Check for unused EBS volumes, unattached EIPs, idle load balancers
2. Review RDS Performance Insights for oversized instances
3. Check EKS node utilization - right-size node groups
4. Look for resources without the `ManagedBy=terraform` tag (indicates manual creation)
