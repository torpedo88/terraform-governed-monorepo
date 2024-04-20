# Module Development

## Structure

Every module must follow this structure:

```
modules/<name>/
├── main.tf          # Resource definitions
├── variables.tf     # Input variables (all documented and typed)
├── outputs.tf       # Output values (all documented)
```

## Creating a New Module

### 1. Create the directory and files

```bash
mkdir -p modules/<name>
touch modules/<name>/{main.tf,variables.tf,outputs.tf}
```

### 2. Write the module

Follow these conventions:

- All variables must have `description` and `type`
- All outputs must have `description`
- Use `var.environment` for environment-aware naming
- Use `Name` tags on all resources
- Never hardcode regions, account IDs, or ARNs
- Use `lifecycle` blocks where appropriate (e.g., `create_before_destroy` for security groups)

### 3. Use the module from an environment

```hcl
module "<name>" {
  source = "../../modules/<name>"

  environment = "dev"
  # ... other variables
}
```

### 4. Validate

```bash
make validate-dev
make lint
```

## Updating an Existing Module

### Backward-compatible changes

Adding new optional variables (with defaults) or new outputs is safe. Existing consumers are unaffected.

### Breaking changes

Removing or renaming variables, changing variable types, or restructuring resources requires updating all consumers. Steps:

1. Update the module
2. Update all environments that use it
3. Run `make plan-dev plan-staging plan-prod` to verify
4. Review plans carefully for any destroy/recreate operations
5. Open a single PR with all changes

## Testing

Before merging, verify:

- `terraform fmt -check -recursive` passes
- `terraform validate` passes for all consuming environments
- `tflint` passes
- All OPA policies pass
- Plan output shows expected changes only
