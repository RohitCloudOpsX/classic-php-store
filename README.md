# AWS PHP Store Infrastructure

Terraform provisions AWS infrastructure for the Classic PHP Store application. It creates a VPC across two Availability Zones, public and private subnets, a NAT gateway, an internet-facing Application Load Balancer, an EC2 Auto Scaling group, a private MySQL RDS database, an IAM instance profile for Systems Manager and database-secret access, and a CloudWatch capacity alarm.

EC2 instances are launched from Ubuntu 24.04 and bootstrap Apache, PHP, the application source, and its database schema. The RDS master password is managed by AWS Secrets Manager and fetched by the instance role. Instances are in private subnets and are intended to be accessed using Systems Manager Session Manager, not SSH.

> **Cost and data warning:** Applying this configuration creates billable AWS resources, including a NAT Gateway, load balancer, EC2 instances, and RDS. The RDS configuration currently skips final snapshots and disables deletion protection. Review the plan and make backup/deletion settings suitable before applying to important environments. Do not commit private keys, Terraform state, plan files, or credentials.

## Architecture

```text
Internet
   |
Application Load Balancer (public subnets, HTTP :80)
   |
Auto Scaling Group (private subnets, Apache/PHP :80)
   |
MySQL RDS (private subnets, :3306)

Private instances -- outbound --> NAT Gateway --> Internet Gateway
Private instances -- management --> AWS Systems Manager
```

The current configuration allows HTTP only; configure HTTPS and an ACM certificate before exposing a production service. A single NAT Gateway is used for both private subnets, so it is a cost and availability trade-off.

## Repository layout

- `main.tf`, `variables.tf`, `data.tf`, `outputs.tf`: root Terraform configuration.
- `modules/vpc`: VPC, subnets, routes, NAT Gateway, and security groups.
- `modules/alb`: public Application Load Balancer and target group.
- `modules/asg`: launch template, EC2 key pair, Auto Scaling group, and bootstrap script.
- `modules/rds`: private MySQL database and database security group.
- `modules/ssm`: EC2 IAM role, Session Manager permissions, and Secrets Manager read access.
- `modules/cloudwatch`: Auto Scaling in-service capacity alarm.
- `connect-ec2.ps1`: PowerShell helper to start an SSM session.

## Requirements

- Terraform CLI installed and available as `terraform`.
- AWS CLI installed and configured with credentials for the target AWS account.
- AWS permissions to manage the VPC, EC2, Auto Scaling, ELB, RDS, IAM, Secrets Manager, and CloudWatch resources in this configuration. Creating IAM roles and attaching policies typically requires IAM permissions.
- A valid EC2 public key at `terra-key.pub`, matching `key_name` in Terraform variables. Keep the corresponding private key secure and out of version control.
- Network access from the Terraform machine to AWS APIs. EC2 bootstrap also needs internet access through the NAT Gateway.

The defaults target `us-east-1`. The Terraform AWS provider uses the selected region, and the Ubuntu AMI is selected dynamically for that region.

## Configure

Run commands from the repository root. Set AWS credentials using your normal AWS CLI profile/environment or an AWS IAM role; do not put AWS access keys in `.tf` files or commit them. For a named profile, set it in PowerShell before Terraform commands:

```powershell
$env:AWS_PROFILE = "your-profile"
$env:AWS_REGION = "us-east-1"
aws sts get-caller-identity
```

Create a local `terraform.tfvars` to override root variables. The file is ignored by Git:

```hcl
aws_region         = "us-east-1"
name_prefix        = "web"
instance_type      = "t3.micro"
desired_capacity   = 2
min_size           = 1
max_size           = 4
scaling_adjustment = 1
key_name           = "terra-key"
```

Set `key_name` to the AWS EC2 key-pair name Terraform should create from `terra-key.pub`. The private key is not needed for SSM access; do not share or commit it. The application currently uses fixed network CIDRs and fixed AWS resource identifiers in module code; review them before deploying a second copy in the same account/region or into a network with overlapping CIDRs.

## Initialize, review, and deploy

```powershell
terraform init
terraform fmt -recursive
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

Inspect the plan carefully before applying. Applying provisions real resources and may incur charges. Terraform state contains infrastructure details and must be stored securely; for team use, configure a protected remote backend with locking before deployment.

After apply, retrieve outputs:

```powershell
terraform output
terraform output -raw application_url
```

Open the `application_url` in a browser. The load balancer serves HTTP on port 80. Initial instance bootstrap can take several minutes; wait for EC2 targets to pass the load balancer health check before troubleshooting application access.

## Access an instance with Session Manager

The EC2 instances have no public IP and the application security group does not expose SSH. Your AWS identity needs permission to start an SSM session, and the instance must appear online in Systems Manager.

Use the helper script to select a healthy, online instance from the configured Auto Scaling group:

```powershell
.\connect-ec2.ps1 -Region us-east-1 -AutoScalingGroupName (terraform output -raw autoscaling_group_name)
```

Or specify an instance ID directly:

```powershell
.\connect-ec2.ps1 -InstanceId i-0123456789abcdef0 -Region us-east-1
```

The AWS CLI Session Manager plugin must be installed for `aws ssm start-session` to work. You can also connect from the AWS Systems Manager console.

## Configure the application and create an admin

The EC2 bootstrap script reads the RDS-managed master password from Secrets Manager, writes the app's `.env` file with the keys expected by `config/db_connection.php`, and imports `config/schema.sql`. Create an application administrator after an instance is healthy by connecting with Session Manager and running:

```bash
cd /var/www/html/classic-php-store
php createsuperuser.php -n "Administrator" -e "admin@example.com" -p "REPLACE_WITH_A_STRONG_UNIQUE_PASSWORD"
```

Use a unique application password; do not reuse the RDS password. Bootstrap currently clones the public application repository URL in `modules/asg/user_data.sh`; change that URL if deploying a different application source. Application changes made directly on an instance are not durable across Auto Scaling replacement, so deploy changes through a maintained image or bootstrap/release process.

## Important configuration notes

- `aws_region`, `name_prefix`, `instance_type`, capacity settings, and `key_name` are root input variables in `variables.tf`.
- Subnet CIDRs, Availability Zones, and the VPC CIDR are currently set in `main.tf`.
- Database engine, instance class, storage, backup retention, and deletion behavior are configured in `modules/rds/main.tf`.
- The CloudWatch alarm currently has no SNS topic configured, so it will alarm but will not send email notifications. Set a valid SNS topic ARN in the CloudWatch module call to notify subscribers.
- The Auto Scaling group uses built-in target tracking to keep average CPU utilization near 60%. A CloudWatch alarm triggers when the group reports fewer than one in-service instance. It does not send SNS notifications unless a topic ARN is configured.
- The `connect-ec2.ps1` defaults may not match a newly created Auto Scaling group. Pass the group name from `terraform output -raw autoscaling_group_name` as shown above.
- `modules/cloudwatch/alarm_output.txt` is a generated local file and should not be treated as a Terraform state backup.

## Tear down

To remove the resources managed by the current Terraform state:

```powershell
terraform destroy
```

Review the destroy plan carefully. With the current RDS settings, destroying the database can permanently delete its data without a final snapshot.
