output "website_url" {
  description = "The public URL of the portfolio website"
  value       = aws_s3_bucket_website_configuration.website.website_endpoint
}
