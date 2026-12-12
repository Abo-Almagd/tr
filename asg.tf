# السيرفرات: Launch Template (وصفة السيرفر) + Auto Scaling Group (بيعمل منها نسخ)

# أحدث Amazon Linux
data "aws_ssm_parameter" "ami" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_launch_template" "app" {
  name_prefix            = "${var.project}-"
  image_id               = data.aws_ssm_parameter.ami.value
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.app.id]

  iam_instance_profile {
    name = aws_iam_instance_profile.ec2.name
  }

  # السكريبت ده بيشتغل أول ما السيرفر يقوم: بيثبّت nginx ويعمل صفحة بسيطة
  user_data = base64encode(<<-EOF
    #!/bin/bash
    dnf install -y nginx
    systemctl enable --now nginx
    echo "<h1>Hello from $(hostname)</h1><p>DB: ${aws_db_instance.db.address}</p>" > /usr/share/nginx/html/index.html
  EOF
  )
}

resource "aws_autoscaling_group" "asg" {
  name                = "${var.project}-asg"
  min_size            = 2
  max_size            = 4
  desired_capacity    = 2
  vpc_zone_identifier = aws_subnet.private[*].id
  target_group_arns   = [aws_lb_target_group.tg.arn]
  health_check_type   = "ELB"

  launch_template {
    id      = aws_launch_template.app.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "${var.project}-app"
    propagate_at_launch = true
  }
}

# لو الـ CPU عدّى 50% زوّد سيرفرات، ولو قل نقّص
resource "aws_autoscaling_policy" "cpu" {
  name                   = "${var.project}-cpu-scaling"
  autoscaling_group_name = aws_autoscaling_group.asg.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value = 50
  }
}
