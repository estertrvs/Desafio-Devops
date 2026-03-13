variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "project" {
  type    = string
  default = "momentos"
}

variable "instance_type" {
  type    = string
  default = "t2.micro"
}

variable "key_name" {
  type    = string
  default = "momentos-key"
}

resource "aws_key_pair" "momentos" {
  key_name   = var.key_name
  public_key = file("~/.ssh/momentos_key.pub")
}

variable "image_tag" {
  type    = string
  default = "latest"
}

variable "repo_name" {
  type    = string
  default = "momentos-backend"
}
