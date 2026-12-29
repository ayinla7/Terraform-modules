# AWS Terraform Modules Infrastructure

This Terraform project provisions a small AWS environment using reusable modules: a VPC, web security group, EC2 instance, and S3 bucket.

## Architecture

- A VPC with DNS support and public/private subnets in two availability zones
- An internet gateway and public route table
- A web security group allowing HTTP and HTTPS from the internet
- An optional SSH ingress rule for explicitly approved CIDR ranges
- An encrypted, GP3-rooted Amazon Linux 2023 EC2 instance with IMDSv2 required
- A versioned, encrypted S3 bucket with all public access blocked

## Modules

| Module | Purpose |
|---|---|
| `modules/vpc` | Creates the VPC, subnets, internet gateway, and public routing |
| `modules/security-group` | Creates security group ingress and unrestricted outbound rules |
| `modules/ec2` | Creates the EC2 instance and encrypted root volume |
| `modules/s3` | Creates a private, versioned, AES256-encrypted S3 bucket |

## Prerequisites

- Terraform >= 1.5
- AWS provider >= 5.0
- AWS CLI configured with credentials for the target account
- Permission to create VPC, EC2, security group, and S3 resources

## Usage

Initialize the working directory:

```bash
terraform init
```

Review the planned changes:

```bash
terraform plan
```

Create the infrastructure:

```bash
terraform apply
```

Destroy the infrastructure:

```bash
terraform destroy
```

Example with SSH access enabled:

```bash
terraform apply \
  -var="allowed_ssh_cidrs=[\"203.0.113.10/32\"]" \
  -var="key_name=my-key-pair"
```

## Input Variables

| Name | Type | Default | Description |
|---|---|---|---|
| `region` | `string` | `eu-west-2` | AWS region in which resources are created |
| `project` | `string` | `demo` | Project name used in resource names and default tags |
| `environment` | `string` | `dev` | Environment name used in resource names and default tags |
| `instance_type` | `string` | `t3.micro` | EC2 instance type |
| `allowed_ssh_cidrs` | `list(string)` | `[]` | CIDRs permitted to use SSH; keep empty to disable SSH |
| `key_name` | `string` | `null` | Optional existing EC2 key pair name |

## Outputs

| Name | Description |
|---|---|
| `vpc_id` | ID of the created VPC |
| `instance_public_ip` | Public IP address of the EC2 instance |
| `bucket_name` | Name of the created S3 bucket |

## Resource Details

### VPC

- CIDR: `10.0.0.0/16`
- Public subnets: `10.0.1.0/24` and `10.0.2.0/24`
- Private subnets: `10.0.11.0/24` and `10.0.12.0/24`
- Availability zones: the selected region's `a` and `b` zones

### EC2

- Uses the latest Amazon Linux 2023 AMI obtained through SSM Parameter Store
- Launches in the first public subnet
- Uses GP3 storage, 8 GB by default, with encryption enabled
- Requires IMDSv2 metadata sessions
- AMI changes are ignored to prevent automatic replacement

### S3

- Bucket versioning is enabled
- Server-side encryption uses AES256
- Public ACLs and policies are blocked

## Security Notes

- HTTP and HTTPS are public by design.
- Add only trusted CIDRs to `allowed_ssh_cidrs`.
- An EC2 key pair must already exist in the selected AWS region.
- S3 public access is blocked; the bucket name is made unique with the AWS account ID and region.
