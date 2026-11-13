resource "aws_s3_bucket" "patient_documents" {
  bucket = "fictional-clinic-patient-docs"
  acl    = "public-read"
}

resource "aws_security_group" "web" {
  name = "clinic-web"
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_db_instance" "bookings" {
  allocated_storage    = 20
  engine               = "mysql"
  instance_class       = "db.t3.micro"
  publicly_accessible  = true
  storage_encrypted    = false
  skip_final_snapshot  = true
}
