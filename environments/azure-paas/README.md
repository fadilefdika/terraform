# Azure PaaS Lab Environment (`azure-paas` — Modul B)

Provisioning **Azure Storage Account (Static Website)**, **Azure Container Apps (ACA)**, dan **Azure Log Analytics Workspace** via Terraform dengan state terpisah dari `azure-lab`.

## 1. Prasyarat (Sekali Jalan)

Pastikan sudah login Azure CLI dan resource provider untuk ACA & Log Analytics terdaftar di subscription:

```powershell
az login
az provider register --namespace Microsoft.App
az provider register --namespace Microsoft.OperationalInsights
```

## 2. Provision Infrastruktur

```powershell
Copy-Item terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply
```

## 3. Uji Static Website (`$web`)

Ambil nama Storage Account dari output Terraform, lalu upload file `index.html` sederhana:

```powershell
$ST_NAME = terraform output -raw storage_account_name
@"
<!DOCTYPE html>
<html>
<head><title>Modul B Static Web</title></head>
<body><h1>Hello from Azure Storage Static Website!</h1></body>
</html>
"@ | Out-File -Encoding utf8 index.html

az storage blob upload --account-name $ST_NAME --container-name '$web' --name index.html --file index.html --auth-mode login --overwrite
```

Buka URL dari `terraform output -raw static_website_url`.

## 4. Uji ACA & Query KQL di Log Analytics

1. Buka URL dari `terraform output -raw container_app_fqdn` beberapa kali untuk membangunkan container dari `0` replika (*scale-to-zero*) dan menghasilkan log.
2. Masuk ke **Azure Portal → Log Analytics Workspace (`law-porto-paas`) → Logs**, lalu jalankan query KQL:

```kql
ContainerAppConsoleLogs_CL
| where TimeGenerated > ago(1h)
| project TimeGenerated, ContainerAppName_s, RevisionName_s, Log_s
| order by TimeGenerated desc
```

```kql
ContainerAppSystemLogs_CL
| where TimeGenerated > ago(1h)
| project TimeGenerated, ContainerAppName_s, Reason_s, Log_s
| order by TimeGenerated desc
```

## 5. Teardown (Wajib Setelah Lab Selesai)

```powershell
terraform destroy
```
