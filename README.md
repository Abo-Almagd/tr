# CloudFront → ALB → EC2 (Auto Scaling) → RDS

```
المستخدم → CloudFront → ALB → [EC2 + EC2] → RDS MySQL
            (CDN)      (public)  (private)     (db)
```

## الـ 6 subnets
| النوع | العدد | فيها إيه | خروج للإنترنت |
|---|---|---|---|
| public | 2 | ALB + NAT | عن طريق Internet Gateway |
| private | 2 | سيرفرات EC2 | عن طريق NAT |
| db | 2 | RDS | لا |

## الملفات
| الملف | بيعمل إيه |
|---|---|
| main.tf | الإعدادات والمتغيرات والنتايج |
| network.tf | VPC و6 subnets و IGW و NAT و route tables |
| security.tf | الفايروول: كل طبقة بتقبل من اللي قبلها بس |
| iam.tf | صلاحيات السيرفرات (SSM + قراءة السيكريت) |
| alb.tf | الـ Load Balancer |
| asg.tf | السيرفرات والـ Auto Scaling |
| rds.tf | الداتابيز (الباسورد في Secrets Manager) |
| cdn.tf | CloudFront |

## التشغيل
```bash
terraform init
terraform apply
```
بعد حوالي 10 دقايق افتح `website_url`. اعمل refresh كذا مرة وهتلاقي اسم السيرفر بيتغير.

- **الدخول على سيرفر:** AWS Console ← EC2 ← اختار السيرفر ← Connect ← Session Manager.
- **باسورد الداتابيز:** AWS Console ← Secrets Manager (الـ ARN في output اسمه `db_secret_arn`).

## مسح كل حاجة (عشان الفلوس)
```bash
terraform destroy
```
