package terraform.tags

import rego.v1

required_tags := {"CostCenter", "Owner", "Environment", "ManagedBy"}

deny contains msg if {
    resource := input.resource_changes[_]
    resource.change.actions[_] == "create"
    tags := object.get(resource.change.after, "tags", {})
    tags != null
    missing := required_tags - {key | tags[key]}
    count(missing) > 0
    msg := sprintf("Resource '%s' is missing required tags: %v", [resource.address, missing])
}

deny contains msg if {
    resource := input.resource_changes[_]
    resource.change.actions[_] == "create"
    tags := object.get(resource.change.after, "tags", null)
    tags == null
    msg := sprintf("Resource '%s' has no tags. Required tags: %v", [resource.address, required_tags])
}
