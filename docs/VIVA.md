# Be ready to explain (viva)

Write your own answer first, then compare. These are reference points, not a script.

1. **Why is the return route needed?**
   A packet is only half a conversation. App-B's reply is addressed to 10.10.2.10, and subnet B's route table has no
   idea how to reach VPC A unless `10.10.0.0/16 -> pcx-ID` exists. Security groups are stateful and allow the reply,
   but they do not create a route.

2. **Why is the App-B SSH source the bastion private IP?**
   With ProxyJump the bastion opens a *separate* SSH connection to App-B. App-B sees that connection coming from
   10.10.1.10, not from your laptop.

3. **Why does Active peering not guarantee a successful ping?**
   Peering is only the link. Traffic also needs routes on both sides and security group rules that allow it
   (and network ACLs, if customised).

4. **Can VPC B use VPC A's internet gateway over peering?**
   No. Peering does not provide edge-to-edge routing, so VPC B gets no internet through VPC A's IGW.

Core concept: peering is one-to-one and non-transitive. A-B plus A-C does not give B-C connectivity.
