#!/bin/bash
set -e

# Atualiza e instala docker, jq e unzip
yum update -y
amazon-linux-extras install docker -y
service docker start
usermod -a -G docker ec2-user

yum install -y jq unzip

# Instala AWS CLI v2
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "/tmp/awscliv2.zip"
unzip -o /tmp/awscliv2.zip -d /tmp
/tmp/aws/install -i /usr/local/aws-cli -b /usr/local/bin

# Variáveis injetadas pelo templatefile (repo_uri, region, registry_host)
REPO_URI="${REPO_URI}"
REGION="${REGION}"
REGISTRY_HOST="${REGISTRY_HOST}"

# Aguarda rede
sleep 5

# Login no ECR
/usr/local/bin/aws ecr get-login-password --region "${REGION}" | docker login --username AWS --password-stdin "${REGISTRY_HOST}"

# Pull e run do container (com restart policy)
docker pull "${REPO_URI}" || true
docker rm -f momentos || true
docker run -d --name momentos -p 8080:8080 --restart unless-stopped "${REPO_URI}"
