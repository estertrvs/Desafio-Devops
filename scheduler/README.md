### Momentos Daily Uploader
Este repositório contém a infraestrutura criada para gravar um arquivo diário com timestamp às **10:00 BRT**. O README abaixo resume o que foi feito, a estrutura de arquivos, os comandos para testar e validar e a lógica dos arquivos gravados no S3.

---

### Estrutura do repositório
**Diretórios principais**  
- `infra-lambda-s3` — infraestrutura dos serviços (Lambda, S3, IAM, EventBridge) e código da Lambda.

**Arquivos importantes**  
- `infra-lambda-s3/provider.tf variables.tf s3.tf iam.tf lambda.tf events.tf outputs.tf`  
- `infra-lambda-s3/lambda/handler.py` — código da Lambda que grava o arquivo no S3  
- `infra-lambda-s3/build_and_deploy.sh` — script para empacotar e aplicar o módulo Lambda

---

### Arquivos e propósito

- **`lambda/handler.py`**  
  Função Lambda que:
  - gera um timestamp UTC com precisão de segundos;
  - cria um arquivo cujo **nome** é esse timestamp com sufixo `.txt`;
  - grava o arquivo no bucket S3 definido por `BUCKET_NAME` (variables.tf).

- **`events.tf`**  
  Regra EventBridge com `schedule_expression = "cron(0 13 * * ? *)"` para disparar a Lambda diariamente às **10:00 BRT** (13:00 UTC).

- **`iam.tf` (Lambda)**  
  Role com permissão `s3:PutObject` apenas para o bucket criado e permissões de logs CloudWatch.

- **`build_and_deploy.sh`**  
  Empacota `lambda/` em `lambda_package/<name>.zip` e executa `terraform init` + `terraform apply` no módulo `infra-lambda-s3`.

---

### Passos de deploy 
Siga exatamente nesta ordem. Substitua valores quando indicado.

#### Lambda EventBridge S3
```bash
# 1 Prepare o zip da lambda (Windows Git Bash exemplo usando PowerShell)
cd infra-lambda-s3
mkdir -p lambda_package
powershell.exe -Command "Compress-Archive -Path 'lambda/*' -DestinationPath 'lambda_package/momentos-daily-uploader.zip' -Force"

# 2 Inicie e aplique o terraform
terraform init
terraform apply -var="lambda_name=momentos-daily-uploader" -auto-approve

# 3 Outputs (exemplo)
terraform output s3_bucket_name
terraform output lambda_name
terraform output event_rule_name

# 4 Teste invocando lambda manualmente
aws lambda invoke --function-name $(terraform output -raw lambda_name) --payload '{}' /tmp/lambda_test_output.json
cat /tmp/lambda_test_output.json

# 5 Verificando objeto no s3
BUCKET=$(terraform output -raw s3_bucket_name)
aws s3 ls s3://$BUCKET --recursive | tail -n 10
```

---

### Validação e lógica dos arquivos gravados no S3
**Quando a rotina executa**
- A **regra EventBridge** dispara a Lambda diariamente às **10:00 BRT**. A expressão usada é `cron(0 13 * * ? *)` porque EventBridge interpreta cron em UTC; 13:00 UTC = 10:00 BRT.

**Nome do arquivo**
- A Lambda gera o nome usando `datetime.now(timezone.utc).isoformat(timespec='seconds')`.  
- **Exemplo de nome**: `2026-03-13T13:00:00+00:00.txt`  

**Conteúdo do arquivo**
- Conteúdo simples com a linha `Executed at <timestamp>` seguida do payload do evento:
```
Executed at 2026-03-13T13:00:00+00:00
Event: {...}
```

**Fuso horário**
- O nome do arquivo e o conteúdo usam **UTC** por padrão. 

**Observabilidade**
- Logs da Lambda vão para **CloudWatch Logs**. A role da Lambda tem permissões para criar logs.
- Para detectar falhas, verifique CloudWatch.

---

### Cleanup e troubleshooting rápido
**Destruir recursos**
```bash
cd ../infra-lambda-s3
terraform destroy -auto-approve
```
---
### Desenvolvido por Ester Trevisan