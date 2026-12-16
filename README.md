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
├── 🌍 environments/
│   ├── 🛠️ dev/
│   │   ├── main.tf               # Module orchestration & dependency wiring
│   │   ├── provider.tf           # Terraform >= 1.0.0 & azurerm 5.16.0
│   │   ├── variables.tf          # Root map(any) input variable definitions
│   │   └── terraform.tfvars      # Dev environment resource definitions
│   ├── 🧪 qa/                    # QA environment configuration
│   └── 🚀 prod/                  # Production environment configuration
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

Each environment has its own `terraform.tfvars`, resource names, and network range. The QA and production configurations use the same modules and provider version as dev, with isolated state when Terraform is run from each environment directory.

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
> Make sure you have **Terraform `>= 1.0.0`**, **Azure CLI**, and an active Azure subscription before running deployments.

```powershell
# Verify Terraform & Azure CLI installations
terraform version
az version

# Authenticate with Azure
az login
```

### 2️⃣ Clone the Repository

```bash
git clone https://github.com/kumarsumanpriya/Infra.git
cd Infra/environments/dev
```

### 3️⃣ Deploy an Environment

Run Terraform from the environment directory you want to manage. For example:

```bash
cd environments/dev

# Initialize providers and local modules
terraform init

# Format and validate Terraform configurations
terraform fmt -recursive
terraform validate

# Preview the execution plan
terraform plan

# Apply the infrastructure changes
terraform apply
```

Terraform prompts for the sensitive `admin_password` variable when it is not supplied. Use the VM's configured `admin_username` and this password to log in. Azure requires a 12–123 character password meeting its complexity requirements.

The VM's NSG currently has Azure's default rules only; inbound internet traffic remains blocked until you add an allow rule for the required port and source.

To deploy QA or production, run the same commands from `environments/qa` or `environments/prod`.

### 4️⃣ Tear Down Resources

> [!WARNING]
> Running `terraform destroy` will permanently remove all Azure resources managed by the selected environment's state.

```bash
terraform destroy
```

---

## 🔒 Security & Best Practices

> [!NOTE]
> `.gitignore` is configured to exclude `.terraform/`, `*.tfstate`, `*.tfstate.*`, crash logs, and `*.tfvars` files so sensitive values and local state artifacts are kept out of version control.

- 🔐 **State Management:** Consider configuring an Azure Storage Account remote backend (`azurerm`) with a separate state key for each environment for team collaboration and state locking.
- 🔑 **Credentials:** Do not commit the VM password in `.tfvars`. Terraform marks it sensitive, but it is stored in Terraform state; protect the state file or use a secure remote backend.
- 🧪 **Environment Parity:** All three environments use the same module orchestration; update each environment's values independently when promoting changes.

---

<div align="center">

<img src="https://capsule-render.vercel.app/api?type=waving&color=0:00C7B7,50:623CE4,100:0078D4&height=100&section=footer" width="100%" alt="Footer Banner" />

**Built with ❤️ using Terraform & Microsoft Azure**

</div>
