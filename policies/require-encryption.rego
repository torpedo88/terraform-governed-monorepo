package terraform.encryption

import rego.v1

deny contains msg if {
    resource := input.resource_changes[_]
    resource.type == "aws_db_instance"
    resource.change.after.storage_encrypted != true
    msg := sprintf("RDS instance '%s' must have storage_encrypted set to true.", [resource.address])
}

deny contains msg if {
    resource := input.resource_changes[_]
    resource.type == "aws_ebs_volume"
    resource.change.after.encrypted != true
    msg := sprintf("EBS volume '%s' must have encrypted set to true.", [resource.address])
}

deny contains msg if {
    resource := input.resource_changes[_]
    resource.type == "aws_s3_bucket"
    not has_encryption_config(resource.address)
    msg := sprintf("S3 bucket '%s' must have server-side encryption configured.", [resource.address])
}

has_encryption_config(bucket_address) if {
    resource := input.resource_changes[_]
    resource.type == "aws_s3_bucket_server_side_encryption_configuration"
    contains(resource.address, split(bucket_address, ".")[count(split(bucket_address, ".")) - 1])
}

deny contains msg if {
    resource := input.resource_changes[_]
    resource.type == "aws_rds_cluster"
    resource.change.after.storage_encrypted != true
    msg := sprintf("RDS cluster '%s' must have storage_encrypted set to true.", [resource.address])
}

deny contains msg if {
    resource := input.resource_changes[_]
    resource.type == "aws_efs_file_system"
    resource.change.after.encrypted != true
    msg := sprintf("EFS file system '%s' must have encrypted set to true.", [resource.address])
}
