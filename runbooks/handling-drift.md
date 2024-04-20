# Handling Drift

## What Is Drift?

Drift occurs when the actual state of infrastructure diverges from what Terraform expects. Common causes:

- Manual changes via the AWS console
- Changes made by other automation tools
- AWS service-initiated changes (e.g., auto-scaling events, security patches)
- Terraform state corruption

## When You Get a Drift Alert

Drift issues are created automatically by the nightly drift detection workflow. Each issue contains the `terraform plan` output showing exactly what changed.

## Resolution Steps

### 1. Assess the drift

Read the plan output in the GitHub Issue. Determine whether the drift is:

- **Intentional** - Someone made an emergency change. The Terraform code needs to be updated to match.
- **Unintentional** - Someone clicked something in the console by accident, or another tool made changes.
- **Benign** - AWS updated something automatically (e.g., default security group rules). May not need action.

### 2. If the drift should be kept (code catches up to reality)

Update the Terraform code to reflect the current state:

```bash
# Check what changed
cd environments/<env>
terraform plan

# Update the .tf files to match desired state
# Commit and push via PR
```

### 3. If the drift should be reverted (reality catches up to code)

Run a targeted apply to revert the changes:

```bash
cd environments/<env>
terraform plan    # Confirm the plan will revert the drift
terraform apply   # Apply to revert
```

For production, always go through the CI/CD pipeline (merge to main).

### 4. If the drift is in state only

Sometimes the state file gets out of sync without real infrastructure changes. Use import or state manipulation carefully:

```bash
terraform state pull > backup.tfstate  # Always back up first
terraform refresh                       # Deprecated but sometimes useful
terraform plan                          # Verify
```

### 5. Close the issue

Once resolved, close the GitHub Issue with a comment explaining what caused the drift and what was done. This builds an audit trail.

## Prevention

- Restrict console access in production AWS accounts
- Use AWS Config rules to detect and alert on manual changes in real-time
- Require all changes go through Terraform PRs
- Enable CloudTrail and review who made changes outside of Terraform
