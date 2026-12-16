<div align="center">

<!-- Header Banner -->
<img src="https://capsule-render.vercel.app/api?type=waving&color=0:0078D4,50:623CE4,100:00C7B7&height=200&section=header&text=Azure%20Terraform%20Infra&fontSize=46&fontColor=ffffff&fontAlignY=38&desc=Modular%20Infrastructure%20as%20Code%20for%20Microsoft%20Azure&descAlignY=58&descSize=18" width="100%" alt="Azure Terraform Infra Banner" />

<br />

<!-- Colorful Tech Stack Badges -->
[![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.0.0-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)](https://www.terraform.io/)
[![Microsoft Azure](https://img.shields.io/badge/Microsoft%20Azure-Cloud-0078D4?style=for-the-badge&logo=microsoftazure&logoColor=white)](https://azure.microsoft.com/)
[![AzureRM Provider](https://img.shields.io/badge/AzureRM-v5.16.0-0089D6?style=for-the-badge&logo=azuredevops&logoColor=white)](https://registry.terraform.io/providers/hashicorp/azurerm/5.16.0)
[![Ubuntu](https://img.shields.io/badge/Ubuntu-22.04%20LTS-E95420?style=for-the-badge&logo=ubuntu&logoColor=white)](https://ubuntu.com/)
[![Region](https://img.shields.io/badge/Region-Central%20India-00B294?style=for-the-badge&logo=icloud&logoColor=white)](#)

<br />

**A clean, modular Terraform repository for provisioning core Microsoft Azure networking and Linux compute infrastructure using reusable `for_each`-driven modules.**

[Architecture](#-architecture) • [Project Structure](#-project-structure) • [Modules](#-modules-overview) • [Quick Start](#-quick-start) • [Configuration](#-environment-configuration)

</div>

---

## ✨ Highlights

> [!TIP]
> **Modular & Reusable Design:** Every Azure resource type is encapsulated in its own module under `modules/` using `for_each` maps, allowing you to scale from one to many resources simply by updating `.tfvars`.

- 🧱 **Composable Modules** — Dedicated modules for Resource Groups, Virtual Networks, Subnets, Public IPs, and Linux Virtual Machines.
- 🔁 **Map-Driven Scaling** — Provision multiple environments or resource instances cleanly via `map(any)` input variables.
- 🔗 **Explicit Dependency Graph** — Deterministic provisioning order across networking and compute layers.
- 🌍 **Environment Isolation** — Separate `environments/dev`, `environments/qa`, and `environments/prod` configurations for clean lifecycle management.

---

## 🏗️ Architecture

The `dev` environment orchestrates the Azure infrastructure in a clear dependency sequence:

```mermaid
flowchart LR
    RG["🗂️ Resource Group<br/>rg-dev (centralindia)"]
    VNET["🌐 Virtual Network<br/>vnet-dev (10.0.0.0/16)"]
    SNET["🔀 Subnet<br/>frontend-subnet-prod (10.0.1.0/24)"]
    PIP["📡 Public IP<br/>azurerm_public_ip"]
    NSG["🛡️ Network Security Group<br/>azurerm_network_security_group"]
    NIC["🔌 Network Interface<br/>dev-vm-nic-1-prod"]
    VM["🖥️ Linux Virtual Machine<br/>frontend-vm-1-prod (Standard_B1s)"]

    RG --> VNET
    RG --> PIP
    RG --> NSG
    VNET --> SNET
    SNET --> NIC
    NSG --> NIC
    NIC --> VM

    style RG fill:#0078D4,stroke:#004578,color:#ffffff,stroke-width:2px
    style VNET fill:#623CE4,stroke:#3B1E9E,color:#ffffff,stroke-width:2px
    style SNET fill:#00B294,stroke:#006B59,color:#ffffff,stroke-width:2px
    style PIP fill:#F25022,stroke:#A62B09,color:#ffffff,stroke-width:2px
    style NSG fill:#F25022,stroke:#A62B09,color:#ffffff,stroke-width:2px
    style NIC fill:#FFB900,stroke:#B38200,color:#000000,stroke-width:2px
    style VM fill:#E95420,stroke:#9E2F0A,color:#ffffff,stroke-width:2px
```

---

## 📁 Project Structure

```text
Infra/
├── 📄 .gitignore
├── 📖 README.md
├── 🔒 .tool-versions             # Terraform version used by the workflow wrappers
├── ⚙️ .github/workflows/
│   └── terraform-deploy.yml      # Manual scan → plan → apply pipeline
├── 🛡️ policies/terraform/
│   └── public_ssh.rego           # Conftest plan policy
├── 🌍 environments/
│   ├── 🛠️ dev/
│   │   ├── main.tf               # Module orchestration & dependency wiring
│   │   ├── provider.tf           # Terraform >= 1.0.0 & azurerm 5.16.0
│   │   ├── variables.tf          # Root map(any) input variable definitions
│   │   └── terraform.tfvars.example
│   ├── 🧪 qa/                    # QA config and terraform.tfvars.example
│   └── 🚀 prod/                  # Production config and terraform.tfvars.example
└── 🧩 modules/
    ├── 🗂️ azurerm_resource_group/
    │   ├── main.tf
    │   └── variables.tf
    ├── 🌐 azurerm_virtual_network/
    │   ├── main.tf
    │   └── variables.tf
    ├── 🔀 azurerm_subnet/
    │   ├── main.tf
    │   └── variables.tf
    └── 🖥️ azurerm_virtual_machine/
        ├── main.tf
        ├── outputs.tf
        └── variables.tf
```

---

## 🧩 Modules Overview

| Module | Azure Resource(s) | Input Variable | Key Attributes / Outputs |
| :--- | :--- | :--- | :--- |
| 🗂️ **`azurerm_resource_group`** | `azurerm_resource_group` | `rgs` (`map(any)`) | `name`, `location` |
| 🌐 **`azurerm_virtual_network`** | `azurerm_virtual_network` | `vnets` (`map(any)`) | `name`, `location`, `resource_group_name`, `address_space` |
| 🔀 **`azurerm_subnet`** | `azurerm_subnet` | `subnets` (`map(any)`) | `name`, `resource_group_name`, `virtual_network_name`, `address_prefixes` |
| 🖥️ **`azurerm_virtual_machine`** | `azurerm_public_ip`<br/>`azurerm_network_security_group`<br/>`azurerm_network_interface`<br/>`azurerm_linux_virtual_machine` | `vms` (`map(any)`), `admin_password` (sensitive) | Creates a Standard static Public IP, NSG associated with the NIC, and Ubuntu VM with username/password login<br/>Outputs: `nic_ids`, `nic_ip_configurations`, `public_ip_addresses`, `network_security_group_ids` |

---

## ⚙️ Environment Configuration

Each environment has its own non-secret `terraform.tfvars.example`, resource names, network range, and Azure Storage state key. The QA and production configurations use the same modules and provider version as dev.

| Environment | Resource Group | Virtual Network | Address Space | Subnet |
| :--- | :--- | :--- | :--- | :--- |
| 🛠️ **dev** | `rg-dev` | `vnet-dev` | `10.0.0.0/16` | `10.0.1.0/24` |
| 🧪 **qa** | `rg-qa` | `vnet-qa` | `10.1.0.0/16` | `10.1.1.0/24` |
| 🚀 **prod** | `rg-prod` | `vnet-prod` | `10.2.0.0/16` | `10.2.1.0/24` |

The dev VM configuration is:

| Resource | Name | Details | Region |
| :--- | :--- | :--- | :--- |
| 🗂️ **Resource Group** | `rg-dev` | Base container for dev resources | `centralindia` |
| 🌐 **Virtual Network** | `vnet-dev` | CIDR: `10.0.0.0/16` | `centralindia` |
| 🔀 **Subnet** | `frontend-subnet-prod` | Prefix: `10.0.1.0/24` | `centralindia` |
| 🔌 **Network Interface** | `dev-vm-nic-1-prod` | Private IP Allocation: `Dynamic` | `centralindia` |
| 🖥️ **Linux VM** | `frontend-vm-1-prod` | Size: `Standard_B1s` · Ubuntu `22_04-lts` (`Standard_LRS` OS Disk) | `centralindia` |

---

## 🚀 Quick Start

### 1️⃣ Prerequisites

> [!IMPORTANT]
> For GitHub Actions deployments, configure the GitHub Environments and Azure service-principal secret below. Terraform and Azure CLI are only needed for local development.

```powershell
terraform version
az version
```

### 2️⃣ Clone the Repository

```bash
git clone https://github.com/kumarsumanpriya/Infra.git
cd Infra/environments/dev
```

### 3️⃣ Deploy with GitHub Actions

Open **Actions → Terraform deployment → Run workflow**, select `dev`, `qa`, or `prod`, and run it. Separate jobs run formatting, TFLint, Checkov, KICS, and Trivy; create and policy-check a Terraform plan; then apply that same plan. Terraform wrapper actions handle initialization and execution without direct Terraform CLI commands in the workflow.

Before the first run:

1. Create GitHub Environments named `dev`, `qa`, and `prod`.
2. Add repository secrets `AZURE_CREDENTIALS` (Azure service-principal JSON), `VM_ADMIN_PASSWORD`, and `TF_PLAN_ENCRYPTION_PASSPHRASE` (generate a unique value with `openssl rand -base64 32`).
3. Add repository variables `TF_STATE_STORAGE_ACCOUNT` and `TF_STATE_CONTAINER`. Create the Azure Storage account and container before running the workflow.
4. Give the service principal permission to deploy the selected environment and `Storage Blob Data Contributor` on the state container. Protect `prod` with required reviewers in its GitHub Environment settings.

`terraform.tfvars.example` files contain non-secret environment configuration. The VM password is passed separately as a GitHub secret. The Conftest policy blocks plan changes that allow SSH (TCP 22) from all public sources.
The workflow uses Checkov, KICS, Trivy (including tfsec's IaC checks), and Conftest, with TFLint as its Terraform linter. Kubescape is not included because this repository has no Kubernetes manifests; the commercial scanners in the OWASP guide are outside the selected open-source tool set.
The plan artifact is encrypted with `TF_PLAN_ENCRYPTION_PASSPHRASE` and expires after one day.

The workflow supplies the sensitive `admin_password` variable from the selected GitHub Environment's `VM_ADMIN_PASSWORD` secret. Use the VM's configured `admin_username` and this password to log in. Azure requires a 12–123 character password meeting its complexity requirements.

### 4️⃣ Tear Down Resources

> [!WARNING]
> Running `terraform destroy` will permanently remove all Azure resources managed by the selected environment's state.

The manual deployment workflow intentionally has no destroy option. Destruction requires a separate, explicitly reviewed operation using the same environment-specific Azure Storage state.

---

## 🔒 Security & Best Practices

> [!NOTE]
> `.gitignore` is configured to exclude `.terraform/`, `*.tfstate`, `*.tfstate.*`, crash logs, and secret-bearing `*.tfvars` files. The checked-in `terraform.tfvars.example` files contain no passwords.

- 🔐 **State Management:** The workflow uses an Azure Storage Account remote backend with a separate state key for each environment.
- 🔑 **Credentials:** Do not commit the VM password in `.tfvars`. Terraform marks it sensitive, but it is stored in Terraform state; protect the state file or use a secure remote backend.
- 🧪 **Environment Parity:** All three environments use the same module orchestration; update each environment's values independently when promoting changes.

---

<div align="center">

<img src="https://capsule-render.vercel.app/api?type=waving&color=0:00C7B7,50:623CE4,100:0078D4&height=100&section=footer" width="100%" alt="Footer Banner" />

**Built with ❤️ using Terraform & Microsoft Azure**

</div>
