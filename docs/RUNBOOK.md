# Runbook - do these in order

Run Terraform and AWS CLI commands from `terraform/`. Run SSH commands on your **laptop** (WSL is fine on Windows).

## 0. Prerequisites
- AWS lab account with VPC, EC2 and key pair permissions. One account, one Region (default `ap-south-1`).
- Terraform >= 1.5, AWS CLI configured, OpenSSH client.
- Check instance price and your credits. This lab uses no NAT gateway.

## 1. Key pair (console only, once)
EC2 > Key pairs > Create key pair: name `ewb-lab`, type RSA, `.pem`. Then:
```bash
./scripts/prepare-key.sh ~/Downloads/ewb-lab.pem
```
Never paste or upload this key to an instance.

## 2. Phase 1 - build everything except peering
```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars   # set student_name and my_public_ip
terraform init
terraform apply                                  # enable_peering = false
terraform output inventory                       # save for Checkpoints 01 and 02
terraform output bastion_public_ip
```
**Checkpoint 01** - screenshot the subnet associations and the public default route. The private route table
holds only its local route.
**Checkpoint 02** - record the three instance IDs, private IPs and the bastion public IPv4. Confirm App-A and
App-B have an empty Public IPv4 field (`terraform output app_public_ips_should_be_empty` is null/null).
Wait until all instances pass status checks.

## 3. SSH config and baseline
```bash
./scripts/make-ssh-config.sh <BASTION_PUBLIC_IP> >> ~/.ssh/config
ssh ewb-bastion          # then: exit
ssh ewb-app-a            # works before peering (VPC A local route)
```
Verify the host before accepting a first-time host key prompt.

**Test 01 - Baseline (must FAIL):**
```bash
./scripts/run-tests.sh baseline
```
Expected: 100% packet loss. `ssh ewb-app-b` is also expected to fail for now.

## 4. Phase 2 - peering and routes
Set `enable_peering = true` in `terraform.tfvars`, then:
```bash
terraform apply
terraform output inventory      # note peering_id (pcx-...)
```
This creates `ewb-a-b-peer` (requester VPC A, accepter VPC B), accepts it, and adds:

| Route table | Destination | Target |
|---|---|---|
| ewb-rt-a-private | 10.20.0.0/16 | pcx-ID |
| ewb-rt-b-private | 10.10.0.0/16 | pcx-ID |
| ewb-rt-a-public | 10.20.0.0/16 | pcx-ID |

**Checkpoint 03** - screenshot: connection name, Active status, both VPC IDs, CIDRs.
**Checkpoint 04** - screenshot all three route tables with their subnet associations.

## 5. Verification (Tests 02-05)
```bash
./scripts/run-tests.sh forward     # Test 02: 4 replies, 0% loss
./scripts/run-tests.sh reverse     # Test 03: 4 replies, 0% loss
./scripts/run-tests.sh ssh         # Test 04: shell on App-B via bastion
./scripts/check-isolation.sh       # Test 05: no public IPv4 on App-A / App-B
```
If the first run drops a packet while a host is still becoming ready, wait and repeat.

## 6. Controlled failure
Remove ONLY the App-B ICMP echo rule (source 10.10.2.10/32). Keep SSH.
```bash
# terraform.tfvars: enable_app_b_icmp_rule = false
terraform apply
./scripts/run-tests.sh failure     # expect 100% loss
# terraform.tfvars: enable_app_b_icmp_rule = true   (restores the exact rule)
terraform apply
./scripts/run-tests.sh recovery    # expect 0% loss
```
Write a short explanation: why ping fails with routes intact (the destination security group drops the echo request).

## 7. Report
Fill in `docs/REPORT_TEMPLATE.md`, export a single PDF named `YourName_EWB_VPC_Peering.pdf`.
Label every screenshot with host, test and result. No keys, passwords or tokens.

## 8. Cleanup (after saving evidence)
```bash
cd terraform
terraform destroy       # instances + EBS, peering + routes, SGs, subnets, route tables, IGW, both VPCs
```
Then in the console / CLI:
- Delete key pair `ewb-lab` and the local `~/.ssh/ewb-lab.pem` if no longer needed.
- Delete any leftover lab volumes or snapshots; release any Elastic IP you created.
```bash
./scripts/verify-cleanup.sh ap-south-1     # every section should be empty
```
Check Billing for remaining chargeable resources (usage reporting can lag) and capture the cleanup evidence.
