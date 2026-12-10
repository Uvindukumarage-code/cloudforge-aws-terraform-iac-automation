#  TerraGridz — Modular AWS Infrastructure as Code (IaC) Automation

![Terraform](https://img.shields.io/badge/Terraform-1.5%2B-7B42BC?logo=terraform&logoColor=white)
![AWS](https://img.shields.io/badge/Cloud-AWS%20(ap--south--1)-FF9900?logo=amazonaws&logoColor=white)
![CI/CD](https://img.shields.io/badge/CI-GitHub%20Actions-2088FF?logo=githubactions&logoColor=white)

A modular, reusable Infrastructure as Code (IaC) system built with **Terraform (HCL)** and **GitHub Actions** to define, validate, and automate a multi-tier **AWS cloud network and compute environment**.

---

## Project Overview

CloudForge provides a structured, version-controlled blueprint for provisioning isolated cloud networking, least-privilege firewall rules, and encrypted compute instances on Amazon Web Services (`ap-south-1` Mumbai).

It eliminates manual console configuration drift by separating infrastructure into reusable modules (`networking`, `security`, `compute`) and automating syntax, formatting, and validation checks on every repository push.

Unlike monolithic single-file Terraform scripts that are difficult to scale across environments, CloudForge enforces clean module boundaries, parameterized variables, and zero-cost offline CI verification.

---

## Key Features

- **Modular Three-Tier Architecture:** Decouples VPC networking, security group firewalls, and EC2 compute definitions into independent, reusable Terraform modules.
- **Multi-AZ Network Isolation:** Provisions a custom `10.0.0.0/16` VPC split across public (`10.0.1.0/24` in `ap-south-1a`) and private (`10.0.2.0/24` in `ap-south-1b`) subnets with Internet Gateway routing.
- **Least-Privilege Security & Chaining:** Restricts administrative SSH (`port 22`) to an explicit `/32` CIDR block and enforces Security Group-to-Security Group trust rules so private workloads only accept traffic from the public web tier.
- **Encrypted Compute Provisioning:** Dynamically queries the latest official Amazon Linux 2023 AMI and provisions instances with `gp3` encrypted root block storage by default.
- **Automated CI Validation Pipeline:** Runs `terraform fmt -check -recursive`, `terraform init -backend=false`, and `terraform validate` automatically via GitHub Actions on every push or pull request.

---

## Architecture & Provisioning Workflow

The system separates root orchestration, input parameterization, reusable resource modules, and automated GitHub Actions verification into clean layers.

```text
               Developer / Git Push
                        |
          +-------------+-------------+
          |                           |
          v                           v
    Local Terraform CLI         GitHub Actions CI
  (fmt / validate / plan)      (terraform-ci.yml)
          |                           |
          +-------------+-------------+
                        |
                        v
            Root Orchestration (main.tf)
           [variables.tf]  [outputs.tf]
                        |
       +----------------+----------------+
       |                |                |
       v                v                v
  Networking        Security          Compute
  (modules/)       (modules/)       (modules/)
  - VPC & Subnets  - Public Web SG  - AL2023 AMI
  - IGW & Routes   - Private SG     - Encrypted EC2
```

### Infrastructure & Automation Stages

**1. Parameterization & Provider Setup**

`providers.tf` and `variables.tf` enforce Terraform `>= 1.5.0` and AWS Provider `~> 5.0` constraints while exposing region (`ap-south-1`), instance sizing (`t3.micro`), and SSH CIDR rules as configurable inputs.

**2. Network Layer Construction (`modules/networking`)**

Provisions the `CloudForge-VPC` (`10.0.0.0/16`), dynamically maps public and private subnets across Availability Zones, attaches an Internet Gateway, and associates public route tables.

**3. Firewall & Compute Wiring (`modules/security` & `modules/compute`)**

`main.tf` passes generated VPC and subnet IDs across module outputs—attaching stateful Security Groups and launching an encrypted Amazon Linux 2023 EC2 instance inside the public tier.

**4. Continuous Integration & State Hygiene**

`.github/workflows/terraform-ci.yml` automatically validates formatting and module wiring on every commit, while `.gitignore` prevents local `.terraform/` binaries, `.tfstate` files, and sensitive `.tfvars` from entering version control.

---

## Technology Stack

| Technology | Purpose |
|---|---|
| Terraform (`>= 1.5.0`) | Declarative Infrastructure as Code (IaC) provisioning and dependency graphing |
| HCL (HashiCorp Configuration Language) | Modular resource, variable, data source, and output definitions |
| Amazon Web Services (AWS) | Target cloud platform (VPC, Subnets, IGW, Security Groups, EC2, EBS) |
| GitHub Actions | Automated CI pipeline for formatting, initialization, and syntax validation |
| Git | Version control and state-safe repository hygiene |

---

## Project Structure

```text
terragridz-aws-terraform/
├── .github/workflows/
│   └── terraform-ci.yml      # Automated formatting, init & validation CI pipeline
├── modules/
│   ├── networking/
│   │   ├── main.tf           # VPC, Public/Private Subnets, IGW, and Route Tables
│   │   ├── variables.tf      # Network CIDR, project name, and region inputs
│   │   └── outputs.tf        # Exported VPC and Subnet IDs
│   ├── security/
│   │   ├── main.tf           # Public Web SG & Private Internal SG chaining
│   │   ├── variables.tf      # VPC ID and authorized SSH CIDR inputs
│   │   └── outputs.tf        # Exported Security Group IDs
│   └── compute/
│       ├── main.tf           # Dynamic Amazon Linux 2023 AMI lookup & encrypted EC2
│       ├── variables.tf      # Instance type, subnet, and SG inputs
│       └── outputs.tf        # Exported EC2 instance ID
├── main.tf                   # Root module orchestration and cross-module wiring
├── providers.tf              # Terraform version and HashiCorp AWS provider constraints
├── variables.tf              # Top-level configurable input variables
├── outputs.tf                # Aggregated infrastructure resource IDs
├── .gitignore                # Excludes .terraform/, *.tfstate, and *.tfvars files
└── README.md                 # Project documentation
```

---

## Installation & Local Setup

### Prerequisites

- [Terraform CLI](https://developer.hashicorp.com/terraform/downloads) `1.5.0` or higher
- Git
- AWS CLI configured with IAM credentials *(required only for live `plan` / `apply`)*

### 1. Clone the Repository

```bash
git clone [https://github.com/UvinduKumarage-code/terragridz-aws-terraform.git](https://github.com/UvinduKumarage-code/terragridz-aws-terraform.git)

cd terragridz-aws-terraform
```

### 2. Initialize Terraform & Local Modules

Downloads the AWS provider plugin and registers the local `networking`, `security`, and `compute` modules:

```bash
terraform init
```

### 3. Verify Code Formatting (Offline & Free)

```bash
terraform fmt -check -recursive
```

### 4. Validate Module Wiring & Syntax (Offline & Free)

```bash
terraform validate
```

### 5. Preview Execution Plan *(Requires AWS Credentials)*

```bash
terraform plan
```

### 6. Provision or Destroy Cloud Infrastructure

```bash
terraform apply
terraform destroy
```

---

## Current Limitations

- Uses local Terraform state (`terraform.tfstate`) by default rather than a remote S3 + DynamoDB state backend with team locking.
- Private subnet instances do not include a NAT Gateway by default to avoid hourly AWS NAT charges during lab testing.
- Uses a placeholder documentation IP (`203.0.113.10/32`) for SSH ingress that must be overridden with your active public IP before live deployment.

---

## Future Improvements

- Configure a remote S3 backend with DynamoDB state locking for collaborative multi-engineer workflows.
- Add multi-environment workspaces or directory overlays (`environments/dev`, `environments/prod`) with environment-specific `.tfvars`.
- Integrate `tfsec` or `Checkov` static security scanning into the GitHub Actions CI pipeline to catch misconfigurations before deployment.
- Add an Application Load Balancer (ALB) and Auto Scaling Group (ASG) across multiple Availability Zones.

---

## Author

**Uvindu Kumarage**

Software Engineering Undergraduate

GitHub: [@UvinduKumarage-code](https://github.com/UvinduKumarage-code)

---

*CloudForge is a cloud infrastructure and DevOps portfolio project focused on modular Terraform architecture, least-privilege AWS networking, and automated CI validation.*
