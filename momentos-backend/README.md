### Momentos Backend

Este documento descreve **os passos testados e funcionais** para criar a infraestrutura, enviar a imagem Docker ao ECR e rodar a aplicação em uma EC2. Copie e cole os comandos no terminal (Git Bash / macOS / Linux). Substitua valores entre `<>` quando indicado.

---

### Pré requisitos
- **AWS CLI v2** configurada com credenciais e região `us-east-1`.  
- **Docker** instalado e em execução localmente.  
- **Terraform** instalado (>= 1.3).  
- **Chave SSH** local gerada (ex.: `~/.ssh/momentos_key`) se for usar SSH; caso contrário, use SSM (Session Manager).

---

### Estrutura de arquivos
- `provider.tf`, `variables.tf`, `main.tf`, `outputs.tf` no diretório `infra`.  
- `user-data.sh.tpl` no mesmo diretório.  
- Código do backend com `Dockerfile` em `backend-example/`.

---

### 1 Inicializar Terraform
```bash
cd infra-backend-ec2
terraform init
terraform validate
```

---

### 2 Criar apenas o repositório ECR para garantir que o repo exista antes do push
```bash
terraform apply -target=aws_ecr_repository.repo -var="repo_name=momentos-backend" -auto-approve
```

---

### 3 Build, tag e push da imagem para o ECR
```bash
cd ../backend-example

# build
docker build -t momentos-backend:latest .

# obter account id e definir variáveis
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
REGION=us-east-1
REPO_URI=${ACCOUNT_ID}.dkr.ecr.${REGION}.amazonaws.com/momentos-backend

# login, tag e push
aws ecr get-login-password --region $REGION | docker login --username AWS --password-stdin ${ACCOUNT_ID}.dkr.ecr.${REGION}.amazonaws.com
docker tag momentos-backend:latest ${REPO_URI}:latest
docker push ${REPO_URI}:latest
```

**Verificação do push**
```bash
aws ecr describe-images --repository-name momentos-backend --region us-east-1
```

---

### 4 Criar EC2 e demais recursos com Terraform
```bash
cd ../infra-backend-ec2
terraform apply -var="repo_name=momentos-backend" -var="image_tag=latest" -auto-approve
```

**Outputs úteis**
```text
ecr_repo_url
instance_public_ip
instance_public_dns
```

---

### 5 Validar a aplicação em execução
**Testar endpoint HTTP**
```bash
curl -sS http://<INSTANCE_PUBLIC_IP>:8080/health
curl -sS http://<INSTANCE_PUBLIC_IP>:8080/api/moment
```

**Conectar via SSH (caso queira acessar a instância)**
```bash
ssh -i ~/.ssh/momentos_key ec2-user@<INSTANCE_PUBLIC_IP>

# dentro da instância
docker ps -a
docker logs momentos
```

---

### 6 Troubleshooting rápido
- **`curl` não conecta** → verifique **Security Group** (porta 8080 aberta para 0.0.0.0/0). Ou aguarde alguns momentos para a instância inicializar por completo  
- **`docker pull` falha no boot** → confirme que a instância tem **acesso à internet** (subnet pública com IGW ou subnet privada com NAT).  
- **Permissão ECR** → role da instância deve ter `AmazonEC2ContainerRegistryReadOnly`.  
- **Ver logs do user-data**:
```bash
sudo cat /var/log/cloud-init-output.log
```
- **Forçar pull e reiniciar container** (via SSH/SSM):
```bash
docker pull <ECR_REPO_URI>:latest
docker rm -f momentos || true
docker run -d --name momentos -p 8080:8080 --restart unless-stopped <ECR_REPO_URI>:latest
```

---

### 7 Limpeza dos recursos
```bash
cd infra-backend-ec2
terraform destroy -var="repo_name=momentos-backend" -auto-approve

# opcional: remover repositório ECR
aws ecr delete-repository --repository-name momentos-backend --force
```
---
### Desenvolvido por Ester Trevisan
