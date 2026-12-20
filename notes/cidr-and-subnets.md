# CIDR and Subnets, Simplified

CIDR is a short way to write a range of IP addresses. In `10.0.1.0/24`:

- `10.0.1.0` is where the range starts.
- `/24` means the first 24 of the 32 bits are locked. The rest are free for machines.

## The one formula

**Total IPs = 2^(32 − prefix)**

| CIDR | Free bits | Total IPs | What's locked |
|---|---|---|---|
| /16 | 16 | 65,536 | `10.0.x.x` |
| /24 | 8 | 256 | `10.0.1.x` |
| /26 | 6 | 64 | Part of the last number |
| /28 | 4 | 16 | Part of the last number |
| /32 | 0 | 1 | Everything (a single IP) |

**A bigger slash number means a smaller network.** Each +1 halves the size, and each −1 doubles it.

## In AWS

- AWS reserves **5 IPs in every subnet**, so a `/24` has **251** usable IPs, not 256.
- A VPC or subnet can be between `/16` and `/28`.

## Splitting a network

A `/24` split into `/26` blocks gives 4 subnets with 64 addresses each. Devices in different subnets need a router to talk to each other. In a VPC, the local route does this job.

![A /24 network split into four /26 subnets](images/subnet-mask.png)

**Practice tool:** [cidr.xyz](https://cidr.xyz/), a visual calculator to check CIDR ranges.
