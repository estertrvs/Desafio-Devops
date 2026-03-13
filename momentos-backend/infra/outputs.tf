output "instance_public_ip" {
  value = aws_instance.app.public_ip
}

output "instance_public_dns" {
  value = aws_instance.app.public_dns
}

output "ecr_repo_url" {
  value = aws_ecr_repository.repo.repository_url
}
