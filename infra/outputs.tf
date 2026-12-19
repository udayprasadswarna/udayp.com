output "godaddy_nameservers" {
  description = "Put these 4 nameservers into GoDaddy (Domain > DNS > Nameservers > Change > 'I'll use my own nameservers')"
  value       = aws_route53_zone.this.name_servers
}

output "bucket_name" {
  value = aws_s3_bucket.site.bucket
}

output "cloudfront_distribution_id" {
  value = aws_cloudfront_distribution.site.id
}

output "deploy_role_arn" {
  description = "Add as GitHub repo secret AWS_DEPLOY_ROLE_ARN"
  value       = aws_iam_role.deploy.arn
}
