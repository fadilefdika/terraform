# Azure Lab Environment (`azure-lab`)

Provisioning multi-server (Staging + Production) dengan segmentasi jaringan di Microsoft Azure via Terraform.

## Prasyarat & Setup Awal

1. **Login Azure CLI & cek kuota SKU:**
   ```powershell
   az login
   az account show --output table
   az vm list-skus --location southeastasia --size Standard_B1s --output table
   ```

2. **Bootstrap Remote Backend (`rg-tfstate`) — sekali jalan:**
   ```powershell
   $STORAGE_NAME = "sttfstateporto$(Get-Random -Minimum 1000 -Maximum 9999)"
   az group create --name rg-tfstate --location southeastasia
   az storage account create --name $STORAGE_NAME --resource-group rg-tfstate --location southeastasia --sku Standard_LRS --allow-blob-public-access false
   az storage container create --name tfstate --account-name $STORAGE_NAME --auth-mode login
   ```
   Setelah itu, masukkan nilai `$STORAGE_NAME` ke `storage_account_name` di `backend.tf`.

3. **Siapkan `terraform.tfvars`:**
   Salin `terraform.tfvars.example` menjadi `terraform.tfvars` lalu isi `ssh_public_key` dan `allowed_ssh_cidr` (`YOUR_IP/32`).

4. **Jalankan Terraform:**
   ```powershell
   terraform init
   terraform plan
   terraform apply
   ```

5. **Teardown (Wajib setelah sesi lab selesai):**
   ```powershell
   terraform destroy
   ```

## Design Trade-Offs (Lab vs Production Scale)

- **NSG per Subnet (vs per NIC):** Dipilih di level subnet (`snet-staging`, `snet-prod`) agar seluruh workload dalam satu zona memiliki baseline aturan firewall yang seragam dan mudah diaudit.
- **VM SKU `Standard_B1s`:** Dipilih untuk efisiensi kredit *Azure for Students* (\$20). Untuk beban produksi/monitoring penuh, dapat dinaikkan ke `Standard_B2s` atau VM terpisah.
- **Perubahan di Skala Produksi Enterprise:**
  - **VNet Terpisah:** Memisahkan VNet Staging dan Production (bukan hanya subnet) dengan arsitektur *Hub-and-Spoke*.
  - **Tanpa Public IP Langsung di VM:** Akses SSH menggunakan **Azure Bastion / VPN**, sedangkan trafik HTTP/HTTPS publik masuk melalui **Azure Application Gateway + WAF**.
  - **Secrets Management:** Menggunakan **Azure Key Vault** untuk menyimpan credential dan sertifikat.
