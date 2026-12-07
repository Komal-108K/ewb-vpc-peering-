# EWB Cloud Labs - Project 01: AWS VPC Peering

Connect two VPCs. Prove private connectivity.
Based on the *EWB Courses AWS VPC Peering Student Project* workbook (AWS Architect Associate, Oct 2026).

## Architecture

```
Laptop --SSH/22--> Internet gateway (ewb-igw-a)
                          |
 VPC A  ewb-vpc-a 10.10.0.0/16            VPC B  ewb-vpc-b 10.20.0.0/16 (no IGW)
 +-----------------------------+          +-----------------------------+
 | ewb-a-public   10.10.1.0/24 |          |                             |
 |   ewb-bastion  10.10.1.10   |--pcx---->|                             |
 | ewb-a-private  10.10.2.0/24 |<--pcx--->| ewb-b-private  10.20.1.0/24 |
 |   ewb-app-a    10.10.2.10   | ewb-a-b- |   ewb-app-b    10.20.1.10   |
 +-----------------------------+   peer   +-----------------------------+
```

Administration: laptop > bastion > App-A or App-B (SSH ProxyJump).
Project traffic: App-A <> App-B over private IPs and the peering connection.

## Address plan

| Resource | Where | CIDR / IP |
|---|---|---|
| ewb-vpc-a | VPC A | 10.10.0.0/16 |
| ewb-a-public | VPC A | 10.10.1.0/24 |
| ewb-a-private | VPC A | 10.10.2.0/24 |
| ewb-vpc-b | VPC B | 10.20.0.0/16 |
| ewb-b-private | VPC B | 10.20.1.0/24 |
| ewb-bastion | ewb-a-public | 10.10.1.10 + public IPv4 |
| ewb-app-a | ewb-a-private | 10.10.2.10, no public IP |
| ewb-app-b | ewb-b-private | 10.20.1.10, no public IP |

Other names: `ewb-igw-a`; route tables `ewb-rt-a-public`, `ewb-rt-a-private`, `ewb-rt-b-private`;
security groups `ewb-sg-bastion`, `ewb-sg-app-a`, `ewb-sg-app-b`; peering `ewb-a-b-peer`; key pair `ewb-lab`.
Tags on everything: `Project = EWB-VPC-Peering`, `Student = <your name>`.

## Repository layout

```
terraform/   Infrastructure as code for the whole lab (staged with two switches)
scripts/     SSH config, key setup, test runner, isolation check, cleanup check
docs/        RUNBOOK (step order), console steps, REPORT_TEMPLATE, VIVA, TROUBLESHOOTING
evidence/    Your real terminal output lands here (git-ignored)
```

## How to use it (short version)

1. Create the RSA key pair `ewb-lab` in the EC2 console, then `scripts/prepare-key.sh`.
2. `cd terraform && cp terraform.tfvars.example terraform.tfvars` and fill in your name and public IP.
3. `terraform init && terraform apply` (peering OFF) - this builds the baseline.
4. Configure SSH, capture the **baseline failure**, then set `enable_peering = true` and apply.
5. Capture forward/reverse ping, App-B SSH, isolation, then the controlled failure and recovery.
6. Write the report from `docs/REPORT_TEMPLATE.md`, then clean up.

The full ordered procedure with the exact commands is in **docs/RUNBOOK.md**.
If your instructor wants the console-only route, follow **docs/CONSOLE_STEPS.md** instead; the end state is identical.

## Rules from the workbook that this project enforces

- Non-overlapping VPC CIDRs; each /24 sits inside its own VPC range.
- Explicit route table associations; private route tables never get an internet default route.
- Peering needs routes on **both** sides, plus the bastion's public route table (for ProxyJump to App-B).
- Inbound rules are /32 only. Never SSH or ICMP from 0.0.0.0/0.
- App-A and App-B have no public IPv4. VPC B has no internet gateway. No NAT gateway.
- The private key never leaves your laptop. Keep keys and passwords out of the report.
- The report must show **your own** execution results; the expected results in the workbook are only acceptance criteria.

## Cost note

EC2, EBS and public IPv4 usage can incur charges. Check pricing and credits first, and run the cleanup
in the runbook when you are done.
