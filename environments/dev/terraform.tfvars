aws_region  = "us-east-1"
project_name = "governed"
cost_center  = "engineering"
owner        = "platform-team"

vpc_cidr           = "10.0.0.0/16"
availability_zones = ["us-east-1a", "us-east-1b", "us-east-1c"]
private_subnets    = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
public_subnets     = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]

eks_node_instance_type = "t3.medium"
eks_node_desired_count = 2
eks_node_min_count     = 1
eks_node_max_count     = 4

rds_instance_class    = "db.t3.medium"
rds_allocated_storage = 20
rds_engine_version    = "15.4"
database_name         = "appdb"
database_username     = "dbadmin"
