variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "project" {
  type    = string
  default = "momentos"
}

variable "lambda_name" {
  type    = string
  default = "momentos-daily-uploader"
}

variable "s3_bucket_name" {
  type    = string
  default = "momentos-daily-files"
}
