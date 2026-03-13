### Infra Frontend Estático S3 CloudFront

Este README descreve o que foi feito e os passos para deploy da aplicação estática *Momentos* usando **Terraform**, **S3** e **CloudFront (com OAI)** na sua conta AWS.

---

### Estrutura do repositório
```
momentos/
├─ frontend/            # arquivos estáticos: index.html, styles.css, script.js, README.md
└─ infra/               # código Terraform
   ├─ provider.tf
   ├─ variables.tf
   ├─ main.tf
   ├─ outputs.tf
   └─ terraform.tfvars.example
```

---

### Pré requisitos
- **Terraform** instalado (>= 1.3).  
- **AWS CLI v2** instalado.  
- **Usuário IAM** com permissões mínimas para S3, CloudFront e IAM.  
- **AWS credentials** configuradas no host (via `aws configure`, `AWS_PROFILE` ou variáveis de ambiente).

**Verificar credenciais**
```bash
aws sts get-caller-identity
```
Deve retornar `Account` e `Arn` do usuário que fará o deploy.

---

### O que o Terraform cria
- **Bucket S3** privado configurado como website (index/error = index.html).  
- **aws_s3_bucket_website_configuration** para compatibilidade com provider atual.  
- **CloudFront Origin Access Identity (OAI)**.  
- **Bucket policy** que permite apenas o OAI ler objetos do bucket.  
- **CloudFront distribution** apontando para o bucket via OAI.  
- **Outputs**: `bucket_name`, `website_endpoint` (S3 regional domain), `cloudfront_domain`.

> Observação: o bucket **não** é público. O conteúdo é servido via CloudFront por segurança.

---

### Passos para aplicar a infra e publicar o site

1. **Ajuste variáveis**
   - Crie `infra/terraform.tfvars` ou passe `-var` no comando.
   - **Exemplo** `infra/terraform.tfvars`:
     ```hcl
     aws_region  = "us-east-1"
     bucket_name = "momentos-frontend-bucket-<seu-sufixo-unico>"
     ```

2. **Inicializar Terraform**
```bash
cd infra
terraform init
```

3. **Aplicar infraestrutura**
```bash
terraform apply -var="bucket_name=momentos-frontend-bucket-<seu-sufixo-unico>" -auto-approve
```
- Aguarde o `apply` terminar. A distribuição CloudFront pode demorar alguns minutos para ficar `Deployed`.

4. **Publicar arquivos estáticos no bucket**
- No mesmo terminal (mesmas credenciais), rode:
```bash
# Em infra/
aws s3 sync ../frontend s3://momentos-frontend-bucket-<seu-sufixo-unico> --acl private
```
- Usamos `--acl private` porque o CloudFront (OAI) fará o acesso.

5. **Obter endpoints**
```bash
terraform output website_endpoint
terraform output cloudfront_domain
```
- **Acesse** o site via `https://<cloudfront_domain>/`. O endpoint S3 direto retornará `AccessDenied` porque o bucket é privado — isso é esperado.

---

### Troubleshooting
- **AccessDenied ao abrir S3**: esperado — bucket privado. Use o domínio CloudFront. 
- **CloudFront não mostra mudanças**: aguarde a propagação.   
- **Erro de credenciais no Terraform**: confirme `aws sts get-caller-identity` na mesma sessão; se usar SSO faça `aws sso login --profile <perfil>` e exporte `AWS_PROFILE`.  
- **Bucket name conflict**: escolha um nome globalmente único (adicione seu nome ou timestamp no final).

---

### Limpeza
Para remover tudo criado:
```bash
cd infra
terraform destroy -var="bucket_name=momentos-frontend-bucket-<seu-sufixo-unico>" -auto-approve
```
Remova também objetos locais e credenciais temporárias se necessário.

---

### Desenvolvido por Ester Trevisan
