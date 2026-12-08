# INC-001: Azure for Students Provisioning & State Recovery

**Tanggal:** 2026-12-07  
**Environment:** `environments/azure-lab`  
**Subscription:** Azure for Students (`<SUBSCRIPTION_ID>`)  

---

## Ringkasan Insiden

Selama proses provisioning Modul 2 (*Multi-Server & Network Segmentation* di Azure via Terraform), ditemukan **3 kendala nyata** pada tahap *pre-flight check*, *remote backend bootstrap*, dan *provisioning*. Ketiganya berhasil didiagnosis dan diselesaikan tanpa meninggalkan *orphaned resource*.

---

## 1. `NotAvailableForSubscription` untuk VM `Standard_B1s` / B-Series x86 di `southeastasia`

- **Gejala:**  
  `az vm list-skus --location southeastasia --size Standard_B1s` menghasilkan output kosong, dan seluruh seri B x86 (`Standard_B2s_v2`, `Standard_B2ts_v2`, dll.) di `southeastasia` serta `japaneast` berstatus `NotAvailableForSubscription`.
- **Akar Masalah:**  
  Pembatasan kuota/katalog SKU pada subscription *Azure for Students* di region tertentu.
- **Resolusi:**  
  Melakukan *SKU discovery* lintas region dan menemukan bahwa region **`indonesiacentral`** menyediakan seri x86 modern **`Standard_B2ats_v2`** (2 vCPU, 1 GB RAM) tanpa restriksi. Variabel default `location` dan `vm_size` diperbarui ke `indonesiacentral` + `Standard_B2ats_v2`.

---

## 2. `(SubscriptionNotFound)` saat Membuat Storage Account di `rg-tfstate`

- **Gejala:**  
  `az group create --name rg-tfstate` berhasil, namun `az storage account create` langsung gagal dengan error `SubscriptionNotFound`.
- **Akar Masalah:**  
  Pada subscription baru, *Resource Provider* `Microsoft.Storage`, `Microsoft.Network`, dan `Microsoft.Compute` masih berstatus `NotRegistered`.
- **Resolusi:**  
  Mendaftarkan ketiga provider secara eksplisit:
  ```powershell
  az provider register --namespace Microsoft.Storage
  az provider register --namespace Microsoft.Network
  az provider register --namespace Microsoft.Compute
  ```
  Selain itu, pada `backend.tf` ditambahkan `resource_provider_registrations = "none"` di blok `provider "azurerm"` agar Terraform tidak mencoba me-register provider lain yang tidak digunakan (seperti `Microsoft.EventHub`).

---

## 3. `snet-staging` Gagal Mid-Apply (`connection may have been reset`) ➔ State Drift

- **Gejala:**  
  Pada `terraform apply` pertama, 10 dari 14 resource berhasil dibuat, namun `azurerm_subnet.staging` terputus (`HTTP response was nil; connection may have been reset`). Saat `terraform apply` diulang, muncul error `a resource with the ID ... already exists - needs to be imported into the State`.
- **Akar Masalah:**  
  Azure sudah selesai membuat `snet-staging` di sisi server, tetapi respons HTTP-nya terputus sebelum Terraform sempat mencatat ID resource ke `terraform.tfstate`.
- **Resolusi:**  
  Melakukan state recovery dengan `terraform import` untuk menyinkronkan `snet-staging` ke remote state, lalu menjalankan `terraform apply` ulang untuk menyelesaikan 3 resource sisanya:
  ```powershell
  terraform import module.azure_lab.azurerm_subnet.staging /subscriptions/<SUBSCRIPTION_ID>/resourceGroups/rg-porto-azure-lab/providers/Microsoft.Network/virtualNetworks/vnet-porto/subnets/snet-staging
  terraform apply
  ```

---

## Pencegahan ke Depan

1. Selalu jalankan *pre-flight check* `az vm list-skus` sebelum menulis atau menjalankan `apply` di subscription baru.
2. Pastikan Resource Provider inti (`Compute`, `Network`, `Storage`) berstatus `Registered` saat inisiasi subscription baru.
3. Gunakan *Remote Backend + State Locking* (`azurerm` Blob Lease) agar pemulihan state via `terraform import` aman dan konsisten.
