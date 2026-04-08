# TechCorp AWS Infrastructure - Month 1 Assessment

This Terraform project provisions a highly available, secure web application infrastructure on AWS for TechCorp.

---

## Architecture Overview

```
Internet
   │
   ▼
[Application Load Balancer] ── Public Subnets (AZ-1, AZ-2)
   │
   ▼
[Web Server 1]  [Web Server 2] ── Private Subnets
        │
        ▼
   [DB Server] ── Private Subnet
        
[Bastion Host] ── Public Subnet (Admin SSH access)
```

**Resources Provisioned:**
- 1x VPC (`10.0.0.0/16`)
- 4x Subnets (2 public, 2 private across 2 AZs)
- 1x Internet Gateway
- 2x NAT Gateways (one per AZ)
- 4x Security Groups (ALB, Bastion, Web, DB)
- 1x Bastion Host (t3.micro, public subnet, Elastic IP)
- 2x Web Servers (t3.micro, private subnets, Apache)
- 1x DB Server (t3.small, private subnet, PostgreSQL)
- 1x Application Load Balancer (public, HTTP port 80)

---

## Prerequisites

Before deploying, ensure you have:

1. **AWS CLI** installed and configured
   ```bash
   aws configure
   # Enter: Access Key ID, Secret Access Key, Region, Output format
   ```

2. **Terraform** installed (v1.0+)
   ```bash
   terraform -version
   ```

3. **Your public IP address** — visit https://whatismyip.com

4. **An AWS account** with permissions for: EC2, VPC, ELB, IAM

---

## Deployment Steps

### 1. Clone the repository
```bash
git clone https://github.com/<your-username>/month-one-assessment.git
cd month-one-assessment
```

### 2. Set up variables
```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` and fill in:
- `my_ip` — your current public IP (e.g. `"105.112.45.67/32"`)
- `ami_id` — Amazon Linux 2 AMI for your region (see tip below)
- `key_pair_name` — optional, leave `""` to use password auth

> **Finding your AMI ID:**
> ```bash
> aws ec2 describe-images \
>   --owners amazon \
>   --filters "Name=name,Values=amzn2-ami-hvm-*-x86_64-gp2" \
>              "Name=state,Values=available" \
>   --query 'sort_by(Images, &CreationDate)[-1].ImageId' \
>   --output text
> ```

### 3. Initialise Terraform
```bash
terraform init
```

### 4. Preview the plan
```bash
terraform plan
```
> **Take a screenshot of this output for your evidence folder.**

### 5. Apply the infrastructure
```bash
terraform apply
```
Type `yes` when prompted.
> **Take a screenshot when apply completes showing all resources created.**

### 6. Note the outputs
After apply, Terraform prints:
- `vpc_id` — your VPC
- `load_balancer_dns_name` — ALB URL
- `bastion_public_ip` — Bastion Elastic IP
- `alb_url` — Full HTTP link to test the app

---

## Accessing the Infrastructure

### Access the Web App via ALB
Open in a browser:
```
http://<load_balancer_dns_name>
```
You should see the web server status page showing the Instance ID and AZ. Refresh multiple times to see load balancing between both web servers.

### SSH into Bastion Host
```bash
ssh ec2-user@<bastion_public_ip>
# Password: TechCorp@2024!
```

### SSH into Web Servers from Bastion
From inside the Bastion:
```bash
ssh ec2-user@<web_server_1_private_ip>
# Password: TechCorp@2024!
```

### SSH into DB Server from Bastion
From inside the Bastion:
```bash
ssh ec2-user@<db_server_private_ip>
# Password: TechCorp@2024!
```

### Connect to PostgreSQL on DB Server
Once SSH'd into the DB server:
```bash
psql -h localhost -U techcorp_user -d techcorp_db
# Password: TechCorp@DB2024!
```

---

## Evidence Screenshots Checklist

Place all screenshots in the `evidence/` folder:

- [ ] `01-terraform-plan.png` — `terraform plan` output
- [ ] `02-terraform-apply.png` — `terraform apply` completion
- [ ] `03-aws-vpc.png` — VPC in AWS Console
- [ ] `04-aws-subnets.png` — All 4 subnets
- [ ] `05-aws-ec2-instances.png` — All EC2 instances running
- [ ] `06-aws-alb.png` — Load Balancer in AWS Console
- [ ] `07-alb-web-page.png` — Web page served via ALB URL (URL must be visible)
- [ ] `08-alb-web-page-server2.png` — Web page from second server (refresh to get it)
- [ ] `09-ssh-bastion.png` — SSH session into Bastion
- [ ] `10-ssh-web-server.png` — SSH from Bastion into a Web Server
- [ ] `11-ssh-db-server.png` — SSH from Bastion into DB Server
- [ ] `12-postgres-connect.png` — Connected to PostgreSQL on DB Server

---

## Cleanup / Destroy Infrastructure

To avoid ongoing AWS charges, destroy all resources when done:

```bash
terraform destroy
```
Type `yes` when prompted.

> ⚠️ This permanently deletes all provisioned resources. Ensure you have taken all required screenshots first.

---

## File Structure

```
terraform-assessment/
├── main.tf                        # All AWS resource definitions
├── variables.tf                   # Variable declarations
├── outputs.tf                     # Output values
├── terraform.tfvars.example       # Example variable values (safe to commit)
├── terraform.tfvars               # Your actual values (DO NOT commit)
├── user_data/
│   ├── web_server_setup.sh        # Apache install + HTML page
│   └── db_server_setup.sh         # PostgreSQL install + setup
├── evidence/                      # Deployment screenshots
└── README.md                      # This file
```

---

## Credentials Reference

| Server | Username | Password |
|--------|----------|----------|
| Bastion / Web / DB (SSH) | `ec2-user` | `TechCorp@2024!` |
| PostgreSQL | `techcorp_user` | `TechCorp@DB2024!` |

> ⚠️ These are for assessment purposes only. In production, always use SSH keys and secrets managers.

---

## Troubleshooting

**Web page not loading via ALB?**
- Wait 2–3 minutes after `apply` for instances to finish user data scripts
- Check ALB Target Group health checks in AWS Console (EC2 → Target Groups)

**Can't SSH to Bastion?**
- Confirm your IP in `terraform.tfvars` matches your current IP
- Run `terraform apply` again after updating `my_ip`

**PostgreSQL not responding?**
- SSH into DB server and check: `sudo systemctl status postgresql`
- View logs: `sudo journalctl -u postgresql`
