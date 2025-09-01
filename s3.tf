# 1. Create S3 Bucket
resource "aws_s3_bucket" "portfolio" {
  bucket = var.bucket-name

  tags = {
    Name        = "Portfolio Website"
    Environment = "Dev"
  }
}

# 2. Ownership Controls
resource "aws_s3_bucket_ownership_controls" "controls" {
  bucket = aws_s3_bucket.portfolio.id

  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

# 3. Public Access Block (disabled for website hosting)
resource "aws_s3_bucket_public_access_block" "public_access" {
  bucket = aws_s3_bucket.portfolio.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

# 4. Bucket ACL
resource "aws_s3_bucket_acl" "acl" {
  depends_on = [
    aws_s3_bucket_ownership_controls.controls,
    aws_s3_bucket_public_access_block.public_access,
  ]

  bucket = aws_s3_bucket.portfolio.id
  acl    = "public-read"
}

# 5. Enable Website Hosting
resource "aws_s3_bucket_website_configuration" "website" {
  bucket = aws_s3_bucket.portfolio.id

  index_document {
    suffix = "index.html"
  }

  error_document {
    key = "index.html"
  }
}

# 6. Public Read Policy
resource "aws_s3_bucket_policy" "public_policy" {
  bucket = aws_s3_bucket.portfolio.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "PublicReadGetObject"
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.portfolio.arn}/*"
      }
    ]
  })
}

# Upload index.html from dist/
resource "aws_s3_object" "index" {
  bucket       = aws_s3_bucket.portfolio.bucket
  key          = "index.html"
  source       = "dist/index.html"
  etag         = filemd5("dist/index.html")
  content_type = "text/html"
}

# Upload all static assets from dist/
resource "aws_s3_object" "static_assets" {
  for_each = fileset("dist/assets", "**/*") # <-- check folder name inside dist

  bucket       = aws_s3_bucket.portfolio.bucket
  key          = "assets/${each.value}"     # <-- adjust if your folder is named assets/
  source       = "dist/assets/${each.value}"
  etag         = filemd5("dist/assets/${each.value}")
  content_type = lookup(
    {
      html = "text/html",
      js   = "application/javascript",
      css  = "text/css",
      png  = "image/png",
      jpg  = "image/jpeg",
      jpeg = "image/jpeg",
      svg  = "image/svg+xml"
    },
    regex("[^.]+$", each.value),
    "application/octet-stream"
  )
}
