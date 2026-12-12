# CloudFront (CDN): بيقف قدام الـ ALB ويدّي الموقع HTTPS جاهز

resource "aws_cloudfront_distribution" "cdn" {
  enabled = true

  origin {
    origin_id   = "alb"
    domain_name = aws_lb.alb.dns_name

    custom_origin_config {
      http_port              = 80
      https_port             = 443
      origin_protocol_policy = "http-only" # CloudFront بيكلم الـ ALB على HTTP
      origin_ssl_protocols   = ["TLSv1.2"]
    }
  }

  default_cache_behavior {
    target_origin_id       = "alb"
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["GET", "HEAD", "OPTIONS", "PUT", "POST", "PATCH", "DELETE"]
    cached_methods         = ["GET", "HEAD"]

    forwarded_values {
      query_string = true
      cookies {
        forward = "all"
      }
    }

    # من غير كاش (عشان تشوف تغيير السيرفرات مع كل refresh). زوّد القيم لو عايز كاش.
    min_ttl     = 0
    default_ttl = 0
    max_ttl     = 0
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  # شهادة CloudFront الجاهزة (xxxx.cloudfront.net)
  viewer_certificate {
    cloudfront_default_certificate = true
  }
}
