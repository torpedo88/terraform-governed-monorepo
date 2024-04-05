package terraform.s3

import rego.v1

deny contains msg if {
    resource := input.resource_changes[_]
    resource.type == "aws_s3_bucket"
    resource.change.after.acl == "public-read"
    msg := sprintf("S3 bucket '%s' has public-read ACL. All S3 buckets must be private.", [resource.address])
}

deny contains msg if {
    resource := input.resource_changes[_]
    resource.type == "aws_s3_bucket"
    resource.change.after.acl == "public-read-write"
    msg := sprintf("S3 bucket '%s' has public-read-write ACL. All S3 buckets must be private.", [resource.address])
}

deny contains msg if {
    resource := input.resource_changes[_]
    resource.type == "aws_s3_bucket_public_access_block"
    config := resource.change.after
    config.block_public_acls != true
    msg := sprintf("S3 public access block '%s' must have block_public_acls set to true.", [resource.address])
}

deny contains msg if {
    resource := input.resource_changes[_]
    resource.type == "aws_s3_bucket_public_access_block"
    config := resource.change.after
    config.block_public_policy != true
    msg := sprintf("S3 public access block '%s' must have block_public_policy set to true.", [resource.address])
}
