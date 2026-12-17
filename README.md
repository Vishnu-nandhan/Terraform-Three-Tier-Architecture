# Three-Tier AWS Architecture with Terraform

This repository provisions a secure, scalable **three-tier web application architecture** on AWS using modular **Terraform**. It hosts a PHP-based **Blood Group Donor Registry** application backed by **Amazon RDS (MySQL)**, with credentials managed dynamically via **AWS Secrets Manager** and zero-SSH administration through **AWS Systems Manager (SSM) Session Manager**.
---

## Architecture Overview

Traffic flows strictly from the public-facing load balancer down to isolated backend layers:

- **Tier 1 — Public / Presentation Layer:** An Application Load Balancer (ALB) deployed across public subnets receives HTTP/HTTPS traffic, mapped via an **Amazon Route 53 Alias record**. A NAT Gateway with an Elastic IP resides here to provide outbound internet access for private compute nodes.
- **Tier 2 — Application Layer:** Four **Ubuntu EC2 (`t3.micro`)** instances in private subnets running **Nginx + PHP-FPM**. On boot, a `user_data` template dynamically retrieves RDS credentials from Secrets Manager, initializes the `blood_donors` table, and exposes a `/health` endpoint for ALB health checks.
- **Tier 3 — Database Layer:** An **Amazon RDS MySQL** instance (`db.t3.small`) deployed in isolated subnets with no internet route. Inbound traffic is restricted exclusively to port `3306` from the application security group.

### Key Components & Services

| Layer | AWS Services | Purpose |
| :--- | :--- | :--- |
| **Networking** | VPC, Public/Private/Isolated Subnets, IGW, NAT Gateway, Route Tables | Network isolation and controlled outbound routing |
| **DNS & Load Balancing** | Route 53 (Alias `A` Record), Application Load Balancer, Target Group | Custom domain routing and automated health checks (`/health`) |
| **Compute** | EC2 (Ubuntu, `t3.micro` × 4), Nginx, PHP-FPM | Application hosting with IMDSv2-enabled instance metadata |
| **Database** | Amazon RDS (MySQL), AWS Secrets Manager | Managed relational storage with auto-managed master credentials |
| **Security & Access** | Security Groups, IAM Role & Instance Profile, SSM Session Manager | Least-privilege networking and bastion-free shell access |
