# Find the missing link

Check in this order: instance state, destination IP, subnet route table, security rule.

| Symptom | What to inspect |
|---|---|
| Bastion SSH times out | Bastion current public IP; your current public IP /32 in the SSH rule (it changes!); public subnet association; 0.0.0.0/0 route to the attached IGW |
| App-A SSH fails | App-A private IP; TCP 22 allowed from 10.10.1.10/32; correct key, `ec2-user`, running instance |
| App-B SSH fails | Public subnet needs 10.20.0.0/16 -> pcx-ID; VPC B needs the return route; App-B SSH source is the bastion private IP |
| Ping fails after acceptance | Both private route tables; correct pcx-ID and Active; Echo request rule on the destination; actual host IPs |
| Peering creation fails | Check every CIDR on both VPCs for overlap, including secondary CIDRs |
| Permission denied (publickey) | Correct key pair, local IdentityFile, `ec2-user`. Routing is fine if you reached authentication |
| Failure with custom ACLs | Both directions, ICMP, SSH return ephemeral ports. This lab assumes default allow-all ACLs |

Notes
- Private instances have no internet egress; a failed package update there does not mean peering is broken.
- If your public IP changed, update `my_public_ip` and run `terraform apply`.
- If you let AWS assign private IPs instead, replace every instance IP and /32 rule with the actual values.
