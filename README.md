🌐 Portfolio Website Deployment on AWS S3 using Terraform

This project provisions an AWS S3 static website and deploys a React portfolio website using Terraform (Infrastructure as Code).

It helps me showcase my portfolio, projects, and skills while learning SRE / DevOps practices.

📌 Steps Covered
1. Build the React Project

Navigate to your React project folder.

Run the build command:

npm run build   # or 'npm run build' (React)


This generates a production-ready folder:

Some setups → build/

Vite/others → dist/

👉 In my case, the folder was dist/.

2. Terraform Project Structure

I created a Terraform project inside my React folder for easier paths:

my-portfolio/
│── dist/                # Generated build files
│── src/                 # React source code
│── package.json
│
│── main.tf              # Terraform provider setup
│── variables.tf         # Input variables
│── s3.tf                # All S3 infra resources
│── outputs.tf           # Terraform outputs

3. Terraform Configuration
main.tf

Configures AWS provider (region = us-east-1).

Declares Terraform requirements.

variables.tf

Defines bucket name (vaishu-s3-bucket-2004).

s3.tf

Provisions all AWS S3 resources:

Bucket

Ownership Controls (so bucket owner manages objects)

Public Access Block (disabled for website hosting)

Bucket ACL (public-read)

Website Hosting Configuration (index.html as entry + error document)

Bucket Policy (allows public GET access for everyone)

Uploads index.html

Uploads all static assets from dist/assets/ with correct MIME types

outputs.tf

Prints the website URL after apply:

output "website_url" {
  description = "The public URL of the portfolio website"
  value       = aws_s3_bucket_website_configuration.website.website_endpoint
}

4. Deploy Steps

Build frontend

npm run build


→ Generates dist/.

Terraform init

terraform init


Terraform plan

terraform plan


Terraform apply

terraform apply -auto-approve


Get website URL

terraform output website_url


Example result:

website_url = http://vaishu-s3-bucket-2004.s3-website-us-east-1.amazonaws.com


👉 Open this in a browser to see your portfolio live.

5. Key Concepts Learned

Static Website Hosting on S3: S3 can serve HTML/CSS/JS files like a web server.

Bucket Policy vs ACL:

ACL = unlock door

Bucket Policy = rule saying “everyone can come in and read files”

Terraform IaC: Keeps infra consistent, repeatable, and easy to manage.

File Upload Automation: Terraform aws_s3_object + fileset() loops help upload entire folders.

6. Next Steps (Future Enhancements)

Add CloudFront → CDN + HTTPS.

Use Route53 → Custom domain (e.g., vaishnavi.dev).

Automate build + deploy via GitHub Actions (CI/CD).

🚀 Quick Recap

Created React portfolio → built with npm run build → got dist/.

Wrote Terraform configs → provisioned S3 with static hosting + policy.

Uploaded all files (index.html + assets).

Got a public website URL via Terraform output.

Now my portfolio is live on AWS S3, managed fully by Infrastructure as Code 🎉