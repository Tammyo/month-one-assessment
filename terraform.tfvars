# terraform.tfvars
# Copy this file to terraform.tfvars and fill in your values.
# DO NOT commit terraform.tfvars to version control.

region = "us-east-1"

availability_zone_1 = "us-east-1a"
availability_zone_2 = "us-east-1b"

vpc_cidr              = "10.0.0.0/16"
public_subnet_1_cidr  = "10.0.1.0/24"
public_subnet_2_cidr  = "10.0.2.0/24"
private_subnet_1_cidr = "10.0.3.0/24"
private_subnet_2_cidr = "10.0.4.0/24"

bastion_instance_type = "t3.micro"
web_instance_type     = "t3.micro"
db_instance_type      = "t3.small"

# Amazon Linux 2 AMI - update this for your region
# Find yours: aws ec2 describe-images --owners amazon --filters "Name=name,Values=amzn2-ami-hvm-*-x86_64-gp2" --query 'Images[0].ImageId'
ami_id = "ami-0622c21dd3d2b1075"

# Your key pair name in AWS (optional - leave empty string "" to use password auth only)
key_pair_name = ""

# Your current public IP in CIDR format - visit https://whatismyip.com
# Example: "105.112.45.67/32"
my_ip = "102.88.110.160/32"
