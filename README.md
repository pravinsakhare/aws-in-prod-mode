# AWS Hands-on Labs

My AWS practice labs, built by hand in the AWS Console. Each folder has the architecture, the steps I followed, screenshots, and what I learned.

| # | Lab | AWS services | What it shows |
|---|---|---|---|
| 01 | [Self-healing website](01-ec2-self-healing-website/) | EC2, Launch Template, Auto Scaling, ALB, S3, IAM | Terminate a server and the website recovers on its own |
| 02 | [Two-tier VPC network](02-vpc-two-tier-network/) | VPC, Subnets, Internet Gateway, NAT Gateway, Route Tables | Public and private subnets with separate routes to the internet |

**Notes:** [CIDR and subnets, simplified](notes/cidr-and-subnets.md)

## How I work through each lab

1. Build it manually in the console to understand every part.
2. Test it, and break it on purpose where I can.
3. Take screenshots, then delete everything to avoid charges.

> All resources shown here have been deleted. The AWS account ID is hidden in the screenshots.

## Author

**Pravin Sakhare** · [GitHub](https://github.com/pravinsakhare) · [LinkedIn](https://linkedin.com/in/pravinsakhare) · [Portfolio](https://gzzmonk.space)
