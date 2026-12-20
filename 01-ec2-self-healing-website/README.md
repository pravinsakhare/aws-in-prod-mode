# Lab 01: Self-healing Website on EC2

A static website running on two EC2 instances behind a load balancer. If an instance is terminated, the Auto Scaling group launches a new one without any manual work.

**Region:** `us-east-1` · **Date:** 17 Dec 2026

## Architecture

```mermaid
flowchart LR
    U([User]) -->|HTTP 80| ALB[Application Load Balancer]
    ALB --> TG[Target group]
    subgraph ASG["Auto Scaling group: min 2, max 4"]
        E1[EC2 in AZ 1c]
        E2[EC2 in AZ 1d]
    end
    TG --> E1
    TG --> E2
    S3[(S3 bucket: website files)] -.->|copied at boot using an IAM role| ASG
    LT[Launch template] -.->|used for every new instance| ASG
```

## What I created

| Resource | Name / value |
|---|---|
| Launch template | `my-static-website`, `t2.micro` |
| Auto Scaling group | `static-auto-scaling-group`: desired 2, min 2, max 4 |
| Target group | `static-auto-scaling-group-1`, HTTP port 80 |
| Load balancer | `static` |
| S3 bucket | Holds the website files |
| IAM role | Lets EC2 read the files from S3 without access keys |

## Steps

### 1. Upload the website to S3
Created a bucket and uploaded the static website files.

### 2. Create an IAM role for EC2
Created a role that EC2 can use, with read access to S3. This way no access keys are stored on the server.

### 3. Create the launch template
Set the AMI, the instance type (`t2.micro`), the security group and the IAM role. A user data script sets up nginx and copies the site from S3 when an instance starts. See [`user-data.sh`](user-data.sh).

### 4. Create the Auto Scaling group
Used the launch template, with desired capacity 2 and limits 2 to 4, across more than one Availability Zone.

![Auto Scaling group at desired capacity](screenshots/01-auto-scaling-group.png)

### 5. Attach the load balancer and target group
The load balancer sends traffic on port 80 only to healthy targets. Both instances passed the health checks.

![Target group with 2 healthy targets](screenshots/02-target-group-healthy.png)

### 6. Open the website
Opened the site using the load balancer's DNS name, not an instance IP.

![Website opened through the load balancer](screenshots/03-website-through-load-balancer.png)

## Testing the self-healing

**1. I terminated an instance** (`i-0ad8aa6b28bca9ea5`) to act like a server failure.

![Instance terminated](screenshots/04-instance-terminated.png)

**2. The group returned to two running instances**, in two different Availability Zones, both with 2/2 status checks passed. The terminated one is gone.

![Back to two running instances](screenshots/05-back-to-two-instances.png)

## What I learned

- **Desired capacity is a promise.** If the number of instances drops below it, Auto Scaling launches a replacement.
- **Servers should be replaceable.** The launch template and S3 hold everything, so any new instance can build itself.
- **Users should only use the load balancer address.** Instance IPs change every time one is replaced.
- **Health checks matter.** By default, Auto Scaling uses EC2 status checks. Turning on ELB health checks also replaces an instance that is running but whose website has stopped responding.

## Clean up

Delete the Auto Scaling group **first**. If you only terminate the instances, it launches new ones.

1. Auto Scaling group
2. Load balancer, then target group
3. Launch template
4. S3 bucket (empty it first)
5. IAM role and security group

## Next improvements

- [ ] HTTPS using ACM and a custom domain
- [ ] Private subnets for the instances, with only the load balancer public
- [ ] A scaling policy based on CPU
- [ ] The same setup in Terraform
