# udayp.com

Personal portfolio site, hosted on AWS and fully automated.

**Architecture:** GoDaddy (registrar) → Route 53 (DNS) → CloudFront (CDN, HTTPS via ACM, security headers, www→apex redirect) → private S3 bucket (Origin Access Control). Deploys run from GitHub Actions using OIDC, so no AWS keys are stored anywhere.

```
infra/                 Terraform: Route53, ACM, S3, CloudFront, IAM deploy role
site/                  The static website
.github/workflows/     deploy.yml (site → S3 + invalidation), terraform.yml (fmt/validate/tfsec)
```

Estimated cost: ~$0.50/month for the Route 53 zone, plus a few cents for traffic.

## One-time setup (~30 min)

### 1. Prerequisites
- An AWS account, with the AWS CLI configured (`aws configure`) as an admin user
- Terraform ≥ 1.6, installed on your own machine
- A GitHub account

### 2. Create the GitHub repo
```bash
git init && git add . && git commit -m "Initial site + infra"
gh repo create udayp.com --public --source=. --push   # or create it on github.com
```

### 3. Provision AWS
```bash
cd infra
cp terraform.tfvars.example terraform.tfvars   # set github_repo = "<you>/udayp.com"
terraform init
terraform apply -target=aws_route53_zone.this   # creates the DNS zone first
terraform output godaddy_nameservers
```

### 4. Point GoDaddy at Route 53
GoDaddy → My Products → udayp.com → **DNS** → **Nameservers** → **Change Nameservers** → *I'll use my own nameservers*. Paste the 4 values from the output (without the trailing dots) and save.
Propagation usually takes 15 minutes to a few hours. Check it with `dig NS udayp.com +short`.

### 5. Finish provisioning
```bash
terraform apply     # waits for ACM to validate the cert via DNS, then builds CloudFront (~10–20 min)
terraform output
```

### 6. Connect GitHub Actions
In your repo → Settings → Secrets and variables → Actions:
- **Secret** `AWS_DEPLOY_ROLE_ARN` = `deploy_role_arn` output
- **Variable** `SITE_BUCKET` = `bucket_name` output
- **Variable** `CF_DISTRIBUTION_ID` = `cloudfront_distribution_id` output

Push to `main` (or run the "Deploy site" workflow manually). The site is then live at https://udayp.com.

## Day-to-day
Edit files in `site/`, then commit and push. The site deploys automatically in about a minute.

## Notes
- If you use GoDaddy email, recreate its MX/TXT records in Route 53 **before** switching nameservers.
- Optional hardening: move Terraform state to an S3 backend (commented out in `main.tf`).
