# Adding a New Environment

## Steps

### 1. Create the environment directory

```bash
cp -r environments/dev environments/<new-env>
```

### 2. Update the backend configuration

Edit `environments/<new-env>/main.tf`:

- Change the S3 bucket name: `terraform-state-<new-env>-governed`
- Change the state key: `<new-env>/terraform.tfstate`
- Change the DynamoDB table: `terraform-locks-<new-env>`

### 3. Update provider tags

In the same `main.tf`, update the `Environment` default tag to match the new environment name.

### 4. Update terraform.tfvars

Edit `environments/<new-env>/terraform.tfvars`:

- Set a unique VPC CIDR (must not overlap with other environments if peered)
- Adjust instance sizes and counts for the new environment
- Update any environment-specific settings

### 5. Create the S3 backend bucket and DynamoDB table

Before running `terraform init`, the backend resources must exist:

```bash
aws s3api create-bucket \
  --bucket terraform-state-<new-env>-governed \
  --region us-east-1

aws s3api put-bucket-versioning \
  --bucket terraform-state-<new-env>-governed \
  --versioning-configuration Status=Enabled

aws s3api put-bucket-encryption \
  --bucket terraform-state-<new-env>-governed \
  --server-side-encryption-configuration '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"aws:kms"}}]}'

aws dynamodb create-table \
  --table-name terraform-locks-<new-env> \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST
```

### 6. Update CI/CD

Add the new environment to:

- `.github/workflows/drift-detection.yml` - Add to the matrix
- Create a GitHub Environment with the new name and configure any required approval rules

### 7. Initialize and plan

```bash
cd environments/<new-env>
terraform init
terraform plan
```

### 8. Open a PR

Commit all changes and open a PR. The CI pipeline will validate, lint, and run policy checks automatically.
