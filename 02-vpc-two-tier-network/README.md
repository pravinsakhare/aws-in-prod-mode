# Lab 02: Two-tier VPC Network

A custom VPC for a fictional café app (Musafir Café), with one public and one private subnet. I built each part manually, without the "VPC and more" wizard.

**Region:** `us-east-1` · **Date:** 20 Dec 2026

> **Scope:** this lab covers the network only. No EC2 instances or custom security groups were created.

## Architecture

```mermaid
flowchart LR
    NET([Internet])
    subgraph VPC["VPC 10.0.0.0/16"]
        IGW[Internet gateway]
        subgraph PUB["Public subnet 10.0.1.0/24"]
            NAT[NAT gateway]
        end
        subgraph PRI["Private subnet 10.0.11.0/24"]
            APP[App servers would go here]
        end
    end
    APP -->|private-rt| NAT
    NAT -->|public-rt| IGW
    IGW <--> NET
```

## What I created

| Resource | Name | Value |
|---|---|---|
| VPC | `practice vpc` | `10.0.0.0/16` |
| Public subnet | `public-musafir-cafesubnet-1` | `10.0.1.0/24`, us-east-1a |
| Private subnet | `private-musafir-cafesubnet-1` | `10.0.11.0/24`, us-east-1a |
| Internet gateway | `musafir-cafe-igw` | Attached to the VPC |
| NAT gateway | `musafir-nat` | In the public subnet, with an Elastic IP |
| Route tables | `public-rt`, `private-rt` | One for each subnet |

## Steps

1. **Created the VPC** with the range `10.0.0.0/16`.
2. **Created two subnets**, one public and one private. `10.0.2.0/24` and `10.0.12.0/24` are kept free for a second Availability Zone.
3. **Created an internet gateway** and attached it to the VPC.
4. **Created `public-rt`**, added the route to the internet gateway, and associated it with the public subnet.
5. **Created `private-rt`** and associated it with the private subnet.
6. **Created the NAT gateway** in the public subnet, then added its route to `private-rt`. I did this last because it is charged by the hour.

### Routes

| Route table | Destination | Target |
|---|---|---|
| `public-rt` | `10.0.0.0/16` | local |
| `public-rt` | `0.0.0.0/0` | `musafir-cafe-igw` |
| `private-rt` | `10.0.0.0/16` | local |
| `private-rt` | `0.0.0.0/0` | `musafir-nat` |

## Result

The VPC resource map shows both paths. The third route table (`rtb-...`) is the main one that AWS creates with every VPC.

**Public subnet → `public-rt` → internet gateway**

![Public subnet path](screenshots/01-resource-map-public-path.png)

**Private subnet → `private-rt` → NAT gateway**

![Private subnet path](screenshots/02-resource-map-private-path.png)

## What I learned

- **The route table makes a subnet public, not its name.** A subnet is public when it has a route to an internet gateway.
- **The NAT gateway goes in the public subnet** because it needs the internet gateway to reach the internet.
- **NAT is for outgoing traffic only.** Private servers can download updates, but nobody on the internet can start a connection to them.
- **The most specific route wins.** Traffic to `10.0.11.25` uses the `10.0.0.0/16` local route, not `0.0.0.0/0`.
- **One subnet lives in one Availability Zone.** High availability needs a copy of both subnets in a second one.

## Clean up

1. Delete the NAT gateway and wait until it shows **Deleted**.
2. **Release the Elastic IP.** It keeps charging if you forget.
3. Delete the subnets and route tables.
4. Detach and delete the internet gateway.
5. Delete the VPC.

## Next improvements

- [ ] Web server in the public subnet, app server in the private subnet
- [ ] Security groups: the app accepts traffic only from the web server
- [ ] A second Availability Zone with its own NAT gateway
- [ ] The same network in Terraform
