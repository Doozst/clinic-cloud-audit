
resource "aws_s3_bucket" "patient_documents" {
  bucket = "fictional-clinic-patient-docs"
}

resource "aws_s3_bucket_public_access_block" "patient_documents" {
  bucket                  = aws_s3_bucket.patient_documents.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "patient_documents" {
  bucket = aws_s3_bucket.patient_documents.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "patient_documents" {
  bucket = aws_s3_bucket.patient_documents.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.clinic.arn
    }
  }
}

resource "aws_security_group" "web" {
  name        = "clinic-web"
  description = "Clinic web tier"
  ingress {
    description = "SSH from clinic admin VPN only"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/24"]
  }
}

resource "aws_db_instance" "bookings" {
  allocated_storage                   = 20
  engine                              = "mysql"
  instance_class                      = "db.t3.micro"
  publicly_accessible                 = false
  storage_encrypted                   = true
  copy_tags_to_snapshot = true
  kms_key_id                          = aws_kms_key.clinic.arn
  deletion_protection                 = true
  auto_minor_version_upgrade          = true
  iam_database_authentication_enabled = true
  backup_retention_period             = 7
  enabled_cloudwatch_logs_exports     = ["error", "general", "slowquery"]
  skip_final_snapshot                 = true
}
