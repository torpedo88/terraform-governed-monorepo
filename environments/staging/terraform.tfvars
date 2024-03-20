aws_region  = "us-east-1"
project_name = "governed"
cost_center  = "engineering"
owner        = "platform-team"

vpc_cidr           = "10.1.0.0/16"
availability_zones = ["us-east-1a", "us-east-1b", "us-east-1c"]
private_subnets    = ["10.1.1.0/24", "10.1.2.0/24", "10.1.3.0/24"]
public_subnets     = ["10.1.101.0/24", "10.1.102.0/24", "10.1.103.0/24"]

eks_node_instance_type = "t3.large"
eks_node_desired_count = 3
eks_node_min_count     = 2
eks_node_max_count     = 6

rds_instance_class    = "db.t3.large"
rds_allocated_storage = 50
rds_engine_version    = "15.4"
database_name         = "appdb"
database_username     = "dbadmin"
