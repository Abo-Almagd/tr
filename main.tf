terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}

# ---------- المتغيرات ----------
variable "region" {
  default = "eu-central-1"
}

variable "project" {
  default = "demo"
}

variable "instance_type" {
  default = "t3.micro"
}

# ---------- قيم ثابتة بنستخدمها في كذا مكان ----------
locals {
  azs           = ["${var.region}a", "${var.region}b"]
  public_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
  private_cidrs = ["10.0.11.0/24", "10.0.12.0/24"]
  db_cidrs      = ["10.0.21.0/24", "10.0.22.0/24"]
}

# ---------- النتايج اللي هتطلع بعد التشغيل ----------
output "website_url" {
  value = "https://${aws_cloudfront_distribution.cdn.domain_name}"
}

output "alb_dns" {
  value = aws_lb.alb.dns_name
}

output "db_endpoint" {
  value = aws_db_instance.db.address
}

output "db_secret_arn" {
  description = "الباسورد بتاع الداتابيز موجود في Secrets Manager على الـ ARN ده"
  value       = aws_db_instance.db.master_user_secret[0].secret_arn
}
