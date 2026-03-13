resource "random_id" "bucket_suffix" {
  byte_length = 4
}

resource "aws_s3_bucket" "daily" {
  bucket = var.s3_bucket_name
  acl    = "private"

  versioning {
    enabled = false
  }

  tags = {
    Name = "${var.project}-daily-bucket"
  }
}
