package terraform.security_groups

import rego.v1

deny contains msg if {
    resource := input.resource_changes[_]
    resource.type == "aws_security_group"
    ingress := resource.change.after.ingress[_]
    cidr := ingress.cidr_blocks[_]
    cidr == "0.0.0.0/0"
    msg := sprintf("Security group '%s' allows ingress from 0.0.0.0/0. Use specific CIDR ranges.", [resource.address])
}

deny contains msg if {
    resource := input.resource_changes[_]
    resource.type == "aws_security_group_rule"
    resource.change.after.type == "ingress"
    cidr := resource.change.after.cidr_blocks[_]
    cidr == "0.0.0.0/0"
    msg := sprintf("Security group rule '%s' allows ingress from 0.0.0.0/0. Use specific CIDR ranges.", [resource.address])
}

deny contains msg if {
    resource := input.resource_changes[_]
    resource.type == "aws_security_group"
    ingress := resource.change.after.ingress[_]
    cidr := ingress.ipv6_cidr_blocks[_]
    cidr == "::/0"
    msg := sprintf("Security group '%s' allows ingress from ::/0. Use specific CIDR ranges.", [resource.address])
}
