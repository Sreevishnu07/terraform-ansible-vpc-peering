# Terraform VPC Peering for Ansible

**Two networks. One private path between them. A control node that can reach only what it needs.**

This project uses Terraform to provision two separate AWS VPCs and connect them through VPC Peering. An EC2 instance in the control VPC is prepared to act as an Ansible control node, while a second EC2 instance lives in an independent managed-node VPC.

The point of the exercise is not just to create two instances. It is to make their private network relationship explicit: distinct address spaces, routes in both directions, and security rules that allow management traffic across the peering connection without opening SSH on the managed node to the internet.

## The layout

```text
                         Administrator
                         (admin CIDR)
                               |
                         SSH to control
                               |
                 +-------------v-------------+
                 |       Control VPC         |
                 |       10.40.0.0/16         |
                 |                           |
                 |  Public subnet             |
                 |  10.40.1.0/24              |
                 |       |                   |
                 |  Ansible control EC2       |
                 |  10.40.1.10                |
                 +-------------+-------------+
                               |
                       VPC Peering
                    routes in both VPCs
                               |
                 +-------------v-------------+
                 |       Managed VPC         |
                 |       10.50.0.0/16         |
                 |                           |
                 |  Public subnet             |
                 |  10.50.1.0/24              |
                 |       |                   |
                 |  Managed EC2               |
                 |  10.50.1.10                |
                 +---------------------------+
```

Both VPCs also have their own Internet Gateway and default route for internet access. The Ansible management path is separate: the inventory output points to the managed instance's **private IP**, so control-to-managed traffic can travel over the peering connection.

## The decisions that matter

**Separate, non-overlapping address spaces.** The control VPC uses `10.40.0.0/16`; the managed VPC uses `10.50.0.0/16`. Peering depends on non-overlapping CIDRs, so each side can route to the other without ambiguity.

**Peering is a connection, not a route.** Terraform creates the same-Region peering connection and explicitly adds a route to the peer VPC CIDR in each VPC's route table. The control side knows how to reach `10.50.0.0/16`, and the managed side knows how to return to `10.40.0.0/16`. The existing `0.0.0.0/0` routes still point to each VPC's own Internet Gateway.

**Private IP for management.** The managed instance has a public IP because it is deployed in a public subnet, but the Ansible inventory output deliberately uses its private address. This keeps the intended control-to-managed connection on the peered VPC path rather than relying on public addressing.

**Security groups express trust.** The control node accepts SSH from the administrator's configured CIDR. The managed node accepts SSH and ICMP from the control node's security group, with the peering connection established as a dependency. HTTP on the managed node is separately allowed from the configured administrator CIDR for direct health checks. These are distinct access paths, not one broad inbound rule.

**Small hardening choices are included.** Both instances require IMDSv2 tokens, use encrypted `gp3` root volumes, and use an imported EC2 key pair based on a local public key. The volume size is constrained to 8–30 GiB, and common tags identify the project and resource roles.

## What Terraform creates

- Two VPCs, each with DNS support and DNS hostnames enabled.
- One public subnet, route table, route-table association, and Internet Gateway per VPC.
- A same-Region VPC peering connection with explicit routes in both directions.
- Separate security groups and scoped ingress rules for the control and managed nodes.
- Two Ubuntu 22.04 EC2 instances with fixed private IPs, public IP association, IMDSv2 enforcement, and encrypted `gp3` root volumes.
- A key pair and outputs for instance addresses, VPC and peering IDs, route tables, security groups, AMI ID, and an Ansible inventory line.

## Project structure

```text
terraform-ansible-vpc-peering/
├── compute.tf       # Control and managed EC2 instances
├── data.tf          # Ubuntu 22.04 AMI lookup
├── key.tf           # EC2 key pair
├── locals.tf        # Shared project name and tags
├── main.tf          # Terraform and provider requirements
├── network.tf       # VPCs, subnets, gateways, routes and peering
├── outputs.tf       # Network details and Ansible inventory entry
├── providers.tf     # AWS provider configuration
├── security.tf      # Control and managed security-group rules
├── variables.tf     # Configurable network and instance inputs
└── .terraform.lock.hcl
```

## Run it

### Prerequisites

- Terraform `>= 1.6.0`
- AWS CLI credentials configured for an identity with permission to create the listed VPC, EC2, key-pair, route, and security-group resources
- An SSH key pair; provide the **public key** file path to Terraform
- An administrator public IPv4 CIDR, preferably a single address using `/32`

Create `terraform.tfvars` in the project directory:

```hcl
admin_cidr       = "YOUR_PUBLIC_IP/32"
key_name         = "ansible-peering-lab-key"
public_key_path  = "C:/path/to/id_ed25519.pub"
```

The remaining variables have defaults in `variables.tf`, including region `ap-south-1`, Availability Zone `ap-south-1a`, the two VPC CIDRs, private IPs, instance type, and volume size. Adjust them there or override them in `terraform.tfvars` as needed.

### Provision

```bash
terraform init
terraform fmt -recursive
terraform validate
terraform plan
terraform apply
```

Print the Ansible inventory entry and connection details:

```bash
terraform output ansible_inventory_entry
terraform output control_public_ip
terraform output managed_private_ip
```

The inventory output is a starting point for configuring Ansible on the control node; Ansible installation and playbooks are outside this Terraform repository.

### Tear down

```bash
terraform destroy
```

## Scope and trade-offs

This is a focused VPC-peering lab, not a highly available production network. Both instances and both public subnets are currently placed in `ap-south-1a`; each VPC has internet access through its own Internet Gateway; there are no private subnets or NAT Gateways. VPC Peering is non-transitive, so this design does not provide transit routing between additional VPCs.

The managed-node HTTP rule is intentionally sourced from `admin_cidr` for direct administrator health checks, while SSH and ICMP from the control node use its security-group reference. The control and managed instances also retain public IPs for this lab's bootstrap and administration workflow; the Ansible inventory output nevertheless targets the managed node's private IP.

Terraform state, local variable files, provider downloads, and private keys should remain local and must not be committed. The provider lock file is committed to keep provider selection reproducible.

---

**This was close to heart-Maintained by [Vishnu](https://github.com/Sreevishnu07)**
