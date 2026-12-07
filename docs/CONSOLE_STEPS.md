# Console-only route (same end state as the Terraform route)

Tag every resource with `Project = EWB-VPC-Peering` and `Student = <your name>`. Console wording may vary.

## A. VPC A
1. Your VPCs > Create VPC > **VPC only**: `ewb-vpc-a`, `10.10.0.0/16`, no IPv6, tenancy Default.
2. Subnets > Create subnet in VPC A (same AZ for all subnets): `ewb-a-public` 10.10.1.0/24, `ewb-a-private` 10.10.2.0/24.
3. Internet gateways > create `ewb-igw-a` > Actions > Attach to a VPC > `ewb-vpc-a`.
4. Route tables > create `ewb-rt-a-public` in VPC A. Explicitly associate `ewb-a-public`. Add `0.0.0.0/0` -> `ewb-igw-a`. Keep local.
5. Create `ewb-rt-a-private` in VPC A. Explicitly associate `ewb-a-private`. No internet route. Keep auto-assign public IPv4 off.
   **Checkpoint 01.**

## B. VPC B
Create `ewb-vpc-b` 10.20.0.0/16, subnet `ewb-b-private` 10.20.1.0/24, route table `ewb-rt-b-private`
(explicit association, keep local, auto-assign public IPv4 off). No internet gateway.

## C. Security groups (inbound only; keep default outbound)
| Group (VPC) | Type / port | Source |
|---|---|---|
| ewb-sg-bastion (A) | SSH / TCP 22 | your public IPv4 /32 |
| ewb-sg-app-a (A) | SSH / TCP 22 | 10.10.1.10/32 |
| ewb-sg-app-a (A) | Custom ICMP IPv4, Echo request (type 8, code 0) | 10.20.1.10/32 |
| ewb-sg-app-b (B) | SSH / TCP 22 | 10.10.1.10/32 |
| ewb-sg-app-b (B) | Custom ICMP IPv4, Echo request (type 8, code 0) | 10.10.2.10/32 |

Port and source are different fields. Never open SSH or ICMP to 0.0.0.0/0. Leave default allow-all network ACLs.

## D. Instances (Amazon Linux 2023, t3.micro or instructor-approved, small root disk, delete-on-termination)
Key pair `ewb-lab` for all three. Set the primary private IPv4 under Network settings > advanced.
| Instance | Subnet | Private IP | Public IP | SG |
|---|---|---|---|---|
| ewb-bastion | ewb-a-public | 10.10.1.10 | Enable | ewb-sg-bastion |
| ewb-app-a | ewb-a-private | 10.10.2.10 | Disable | ewb-sg-app-a |
| ewb-app-b | ewb-b-private | 10.20.1.10 | Disable | ewb-sg-app-b |
**Checkpoint 02.**

## E. SSH
Follow RUNBOOK section 3. Capture the baseline ping failure before peering.

## F. Peering
Peering connections > Create: name `ewb-a-b-peer`, requester `ewb-vpc-a`, My account, This Region, accepter `ewb-vpc-b`.
Select it > Actions > **Accept request** (required even in one account). Wait for Active; record the `pcx-` ID. **Checkpoint 03.**

## G. Routes (add only the missing ones)
- `ewb-rt-a-private`: 10.20.0.0/16 -> pcx-ID
- `ewb-rt-b-private`: 10.10.0.0/16 -> pcx-ID
- `ewb-rt-a-public`: 10.20.0.0/16 -> pcx-ID (the bastion needs it for ProxyJump to App-B; the more specific route beats 0.0.0.0/0)

**Checkpoint 04.** Then continue with RUNBOOK sections 5-8 (tests, controlled failure, report, cleanup).
In the console, the controlled failure is: delete the ewb-sg-app-b ICMP rule from 10.10.2.10/32, test, re-add the identical rule, test.
