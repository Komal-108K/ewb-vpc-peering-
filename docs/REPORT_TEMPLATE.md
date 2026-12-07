# AWS VPC Peering - Project Report

**Name:** ______________  **Batch:** ______________
**Project:** EWB Cloud Labs Project 01 - AWS VPC Peering
**Region:** ______________  **Completion date:** ______________

Submit as one PDF named `YourName_EWB_VPC_Peering.pdf`. Label every screenshot with host, test and result.
Do not include private keys, passwords or access tokens. Replace every blank with YOUR actual values and results.

## 1. Architecture diagram and inventory
(Insert diagram.)

| Resource | Name tag | Actual ID | CIDR / private IP |
|---|---|---|---|
| VPC A | ewb-vpc-a | vpc-... | 10.10.0.0/16 |
| VPC B | ewb-vpc-b | vpc-... | 10.20.0.0/16 |
| Public subnet A | ewb-a-public | subnet-... | 10.10.1.0/24 |
| Private subnet A | ewb-a-private | subnet-... | 10.10.2.0/24 |
| Private subnet B | ewb-b-private | subnet-... | 10.20.1.0/24 |
| Internet gateway | ewb-igw-a | igw-... | - |
| Bastion | ewb-bastion | i-... | 10.10.1.10 / public: ... |
| App-A | ewb-app-a | i-... | 10.10.2.10 |
| App-B | ewb-app-b | i-... | 10.20.1.10 |
| Peering | ewb-a-b-peer | pcx-... | A <-> B |

Why do the CIDRs not overlap? ____________________________________

## 2. Subnets and route tables (Checkpoints 01 and 04)
Screenshot or table for each of `ewb-rt-a-public`, `ewb-rt-a-private`, `ewb-rt-b-private`: routes + subnet associations.

## 3. Peering connection (Checkpoint 03)
Screenshot: name, Active, both VPC IDs.

## 4. Security group inbound rules
Screenshot or table for `ewb-sg-bastion`, `ewb-sg-app-a`, `ewb-sg-app-b`.

## 5. Test evidence (your own output)
| Test | Host / command | Result | Evidence file |
|---|---|---|---|
| 01 Baseline | App-A: ping -c 4 10.20.1.10 | | evidence/01-... |
| 02 Forward | App-A: ping -c 4 10.20.1.10 | | evidence/02-... |
| 03 Reverse | App-B: ping -c 4 10.10.2.10 | | evidence/03-... |
| 04 Private SSH | laptop: ssh ewb-app-b | | evidence/04-... |
| 05 Isolation | App-A / App-B public IPv4 | | evidence/05-... |

## 6. Controlled failure and recovery
Rule removed: App-B inbound ICMP Echo request from 10.10.2.10/32 (SSH kept).
Failure result: ______  Recovery result: ______
Explanation: ____________________________________

## 7. Forward path and return path
Forward (App-A -> App-B): ____________________________________
Return (App-B -> App-A): ____________________________________

## 8. Cleanup evidence and what I learned
Cleanup screenshot / `verify-cleanup.sh` output: ______
What I learned (short note): ____________________________________
