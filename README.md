# 💰 Cloud Infrastructure Cost Estimation with Infracost & Shift-Left FinOps

<div align="center">

[![Status](https://img.shields.io/badge/status-production--ready-brightgreen?style=for-the-badge&logo=git)]()
[![Domain](https://img.shields.io/badge/domain-FinOps--%26--Cloud--Economics-blueviolet?style=for-the-badge)]()
[![Infracost](https://img.shields.io/badge/Infracost-v0.10%2B-0EA5E9?style=for-the-badge&logo=infracost)](https://www.infracost.io)
[![Terraform](https://img.shields.io/badge/Terraform-v1.6%2B-7B42BC?style=for-the-badge&logo=terraform)](https://www.terraform.io)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg?style=for-the-badge)](LICENSE)
[![Security Hardened](https://img.shields.io/badge/security-hardened-red?style=for-the-badge&logo=shield)]()

**Engineered by [Tayyab Masood](https://github.com/tayyabmasood911)**  
*Cloud Solutions Architect & DevOps Platform Engineer*

</div>

---

## 📋 Executive Overview

**cloud-infrastructure-cost-estimation-infracost** establishes a production-grade **Shift-Left FinOps framework** that embeds cloud financial governance directly into the GitOps pull request workflow. By pairing the **Infracost CLI** with automated **GitHub Actions CI/CD gates**, dynamic usage modeling, and custom **Python cost threshold policy scripts**, this architecture prevents unexpected cloud billing surprises before a single Terraform or OpenTofu line is ever merged or applied.

### Key Architectural Tenets
- **Shift-Left Cost Visibility:** Engineers see exact line-item dollar estimates directly in their GitHub pull request comments alongside unit test and security scan results.
- **Automated CI Budget Gating:** Merges are automatically blocked if infrastructure cost increases exceed strict monthly dollar deltas (e.g. `+$100/mo`) or percentage increases (e.g. `+15%`).
- **Multi-Environment Monorepo Architecture:** Central `.infracost.yml` configuration manages isolated cost profiles for production and staging environments simultaneously.
- **Dynamic Usage-Based Modeling:** Captures serverless and variable usage components (EBS IOPS, CloudWatch metrics, S3 requests, and NAT Gateway egress) via `infracost-usage.yml`.

---

## 🏛️ Architecture Blueprint

The diagram below details the 3-stage FinOps lifecycle: Developer Git Pull Request -> Infracost Analysis Engine -> Automated PR Comments & CI Budget Gate:

![Architecture Blueprint](docs/architecture.svg)

---

## 🚀 Key Features

| Capability | Implementation | Architectural Value |
| :--- | :--- | :--- |
| **Automated PR Diff Comments** | `infracost diff --compare-to=base.json` | Displays exact monthly dollar deltas with resource breakdown |
| **Budget Policy Guardrail Gate** | `scripts/cost-threshold-check.py` | Enforces enterprise budget policies (`cost-policy.json`) before merge |
| **Multi-Project Management** | Declarative `.infracost.yml` | Scans production and staging Terraform workspaces in parallel |
| **Serverless Usage Modeling** | `infracost-usage.yml` | Simulates data transfer, API requests, and dynamic throughput spend |
| **Cloud Pricing API (3M+ SKUs)** | Real-time AWS/Azure/GCP rates | Eliminates manual cost spreadsheets and outdated pricing calculations |

---

## 📂 Repository Structure

```tree
cloud-infrastructure-cost-estimation-infracost/
├── .github/
│   └── workflows/
│       ├── ci.yml                 # Code linting and automated test pipeline
│       └── infracost.yml          # Production Infracost FinOps PR workflow
├── config/
│   ├── cost-policy.json           # Declarative budget limits and threshold rules
│   └── production.env.example     # Environment template
├── docs/
│   └── architecture.svg           # High-clarity vector architecture visual (White theme)
├── scripts/
│   ├── cost-threshold-check.py    # Python CLI parsing Infracost JSON against policy
│   └── healthcheck.sh             # Runtime health verification script
├── terraform/
│   └── environments/
│       ├── production/            # Production AWS architecture (EKS, Aurora, ALB, NAT)
│       │   ├── main.tf
│       │   ├── outputs.tf
│       │   ├── variables.tf
│       │   └── versions.tf
│       └── staging/               # Cost-optimized staging architecture
│           ├── main.tf
│           ├── outputs.tf
│           ├── variables.tf
│           └── versions.tf
├── tests/
│   └── test_validation.py         # Automated pytest test validation suite
├── .gitattributes                 # Linguist overrides and line ending standardization
├── .infracost.yml                 # Multi-project Infracost configuration file
├── infracost-usage.yml            # Dynamic usage modeling definition
├── LICENSE                        # MIT License
├── Makefile                       # Developer lifecycle command targets
└── README.md                      # Comprehensive production documentation
```

---

## ⚡ Quick Start Guide

### Prerequisites
- [Terraform CLI](https://developer.hashicorp.com/terraform/downloads) (`>= 1.6.0`)
- [Infracost CLI](https://www.infracost.io/docs/) (`>= 0.10.30`)
- Infracost API Key:
  ```bash
  infracost auth login
  ```

### Step 1: Clone Repository
```bash
git clone https://github.com/tayyabmasood911/cloud-infrastructure-cost-estimation-infracost.git
cd cloud-infrastructure-cost-estimation-infracost
```

### Step 2: Generate Baseline Monthly Breakdown
```bash
infracost breakdown --config-file=.infracost.yml
```

### Step 3: Run Cost Diff Comparison Locally
```bash
# Generate current branch estimate
infracost breakdown --config-file=.infracost.yml --format=json --out-file=/tmp/infracost.json

# Execute the automated budget threshold check
python3 scripts/cost-threshold-check.py /tmp/infracost.json config/cost-policy.json
```

Sample output:
```text
============================================================
 💰 Infracost FinOps Cost Threshold Policy Verification
============================================================
• Total Estimated Monthly Cost : $475.00
• Monthly Cost Delta (Diff)    : $62.50
• Monthly Budget Limit         : $1,500.00
• Max Allowed Cost Delta       : $200.00

✅ All FinOps cost policy guardrails satisfied!
[APPROVED] Infrastructure changes within acceptable cost boundaries.
```

---

## ⚙️ Configuration Reference

### Cost Guardrail Policy (`config/cost-policy.json`)

```json
{
  "currency": "USD",
  "maxMonthlyBudget": 1500.0,
  "maxDiffPercent": 20.0,
  "maxDiffAbsolute": 200.0,
  "environmentThresholds": {
    "aws-production": {
      "maxMonthlyCost": 1200.0,
      "maxDiffAbsolute": 150.0
    },
    "aws-staging": {
      "maxMonthlyCost": 400.0,
      "maxDiffAbsolute": 50.0
    }
  }
}
```

---

## 🧪 Verification & Automated Testing

Run the automated test suite via `make` or `pytest`:

```bash
# Run automated validation test suite
make test

# Or run pytest directly
pytest tests/test_validation.py -v
```

### Healthcheck Script
Run the automated runtime health check:
```bash
bash scripts/healthcheck.sh
```

---

## 🔒 Security & Policy Governance

1. **Read-Only Analysis:** Infracost parses Terraform configuration locally without requiring cloud write credentials or access to live infrastructure.
2. **Secret Masking:** Infracost CLI runs with sanitized API tokens and never emits sensitive variables or output values to pull request comments.
3. **Audit Trail:** Every pull request comment creates an immutable git-linked history of financial decisions made by engineering teams.
4. **Vulnerability Disclosure:** Consult [SECURITY.md](SECURITY.md) to report vulnerabilities.

---

## 👤 Author & Maintainer

**Tayyab Masood**
- GitHub: [@tayyabmasood911](https://github.com/tayyabmasood911)
- LinkedIn: [Tayyab Masood](https://www.linkedin.com/in/tayyabmasood911)
- Portfolio Showcase: [cloud-devops-portfolio](https://github.com/tayyabmasood911/cloud-devops-portfolio)

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
