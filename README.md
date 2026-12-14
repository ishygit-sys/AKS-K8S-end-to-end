# Faved | Azure AKS Platform, GitOps & DevSecOps

[![Azure](https://img.shields.io/badge/Azure-0089D6?style=for-the-badge&logo=microsoftazure&logoColor=white)](#platform-architecture)
[![Terraform](https://img.shields.io/badge/Terraform-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)](#infrastructure)
[![Kubernetes](https://img.shields.io/badge/Kubernetes-326CE5?style=for-the-badge&logo=kubernetes&logoColor=white)](#platform-architecture)
[![ArgoCD](https://img.shields.io/badge/Argo_CD-EF7B4D?style=for-the-badge&logo=argo&logoColor=white)](#gitops)
[![GitHub Actions](https://img.shields.io/badge/GitHub_Actions-2088FF?style=for-the-badge&logo=githubactions&logoColor=white)](#pipeline)
[![Trivy](https://img.shields.io/badge/Trivy-1B7F3B?style=for-the-badge&logo=aquasec&logoColor=white)](#security)

**Faved** is an open-source bookmark manager deployed to a production-grade Azure Kubernetes Service (AKS) cluster. This project demonstrates a complete end-to-end DevOps lifecycle: Infrastructure as Code, automated CI/CD pipelines, strict DevSecOps gates, and GitOps-driven deployments, all secured with Zero-Trust identity and automated TLS/DNS management.

**Live Demo:** [https://nm.ishaaqia.co.uk](https://nm.ishaaqia.co.uk)

---

## Contents
- [Platform Architecture](#platform-architecture)
- [Engineering Highlights](#engineering-highlights)
- [How It Works (The Traffic & Delivery Flow)](#how-it-works)
- [Security & DevSecOps](#security--devsecops)
- [Challenges & Resolutions](#challenges--resolutions)
- [Repository Structure](#repository-structure)
- [Proof of Work](#proof-of-work)
- [Skills Demonstrated](#skills-demonstrated)

---

## Platform Architecture

![Faved Azure Architecture](./images/aks-k8s.png)

**The Stack:**
*   **Cloud Provider:** Microsoft Azure (UK South)
*   **Compute:** Azure Kubernetes Service (AKS) with a private node subnet and NAT Gateway for outbound traffic.
*   **Networking:** Azure VNet, AKS Ingress via Traefik, Cloudflare DNS.
*   **Security & Identity:** Azure Entra ID (OIDC Workload Identity), Azure Key Vault, cert-manager, Let's Encrypt.
*   **CI/CD:** GitHub Actions, Azure Container Registry (ACR).
*   **GitOps:** Argo CD.
*   **Observability:** Prometheus, Grafana.

---

## Engineering Highlights

*   **Strict GitOps:** CI pipelines *never* touch the cluster directly. GitHub Actions builds and promotes images by committing new image digests to Git; Argo CD is the sole reconciler of cluster state.
*   **Zero-Trust Secrets:** No static credentials exist in the pipeline. Azure Key Vault is accessed via Entra ID Workload Identity, and the Cloudflare API token is synced into the cluster using External Secrets Operator (ESO).
*   **Immutable Deployments:** CI/CD workflows capture the exact SHA-256 digest of the scanned image and commit it to `values.yaml`, ensuring the cluster runs precisely what was tested.
*   **Automated PKI & DNS:** Traefik handles ingress, cert-manager automatically provisions and renews TLS certificates via Let's Encrypt (using Cloudflare DNS-01 challenges), and ExternalDNS automatically updates Cloudflare A-records.
*   **Hardened Infrastructure:** IAM roles are scoped to least privilege, the AKS subnet is private, and Terraform state is stored remotely with Azure AD authentication (shared keys disabled).

---

## How It Works

### 1. The Delivery Pipeline (CI)
When code is pushed to `main`:
1.  **Security Gate:** Trivy scans the filesystem for vulnerabilities and secrets.
2.  **Build & Scan:** Docker builds the image. Trivy scans the image for OS/library CVEs.
3.  **Sign:** Cosign signs the image digest using GitHub OIDC (keyless signing).
4.  **Promote:** The pipeline captures the image digest, updates `charts/faved-platform-chart/values.yaml`, and commits it back to the repo.

### 2. The GitOps Flow (CD)
1.  **Reconcile:** Argo CD detects the `values.yaml` commit.
2.  **Sync:** Argo CD applies the state to the AKS cluster (deploying the Faved pod with the new digest).
3.  **Verify:** The workflow waits for Argo CD to report `Synced` and `Healthy`, then runs a post-deployment health check against the live HTTPS endpoint.

### 3. The Traffic Flow
1.  User requests `nm.ishaaqia.co.uk`.
2.  Cloudflare DNS resolves the domain to the Azure Load Balancer's Public IP.
3.  Traefik Ingress receives the HTTPS traffic and routes it to the Faved Service.
4.  The Faved pod serves the application.

---

## Security & DevSecOps

Security is embedded into every layer of this project.

| Layer | Tool | Implementation |
| :--- | :--- | :--- |
| **Identity** | Entra ID (OIDC) | GitHub Actions authenticates to Azure without static secrets. ESO uses Workload Identity to read from Key Vault. |
| **IaC Scanning** | Checkov | Scans Terraform code for misconfigurations (e.g., open network security groups). |
| **Image Scanning** | Trivy | Blocks HIGH/CRITICAL vulnerabilities before the image is pushed to ACR. |
| **Secrets Management** | ESO & Key Vault | The Cloudflare API token is never hardcoded; it is pulled dynamically by the External Secrets Operator. |
| **Supply Chain** | Cosign | Images are signed using keyless OIDC signing, ensuring provenance. |
| **Policy Enforcement** | `.trivyignore` | Strictly audited ignores for unpatchable base OS CVEs. |

---

## Challenges & Resolutions

Building a production-grade cluster from scratch surfaces real-world edge cases. Here are a few that were diagnosed and solved:

*   **The Argo CD / ESO Webhook Race Condition:** On a cold start, Argo CD tried to create the `ClusterSecretStore` before the External Secrets webhook pod was ready, causing a `no endpoints available` error. **Solution:** Implemented an Argo CD `PreSync` hook (a Kubernetes Job) that polls the ESO endpoint until it is healthy before allowing the sync to proceed.
*   **Cross-Namespace Secret Dependencies:** The Grafana `ExternalSecret` was failing because the `monitoring` namespace didn't exist yet. **Solution:** Used the `extraManifests` feature of the Prometheus Helm chart to bundle the `ExternalSecret` directly into the `monitoring` Application, ensuring the namespace and the secret are created together.
*   **Let's Encrypt Rate Limits:** Rebuilding the cluster from scratch repeatedly exhausted the 5-per-week certificate limit for the domain. **Solution:** Temporarily switched the `ClusterIssuer` to the Let's Encrypt Staging environment during development, switching to Production only for the final deployment.
*   **Argo CD CLI Permissions:** A fresh install of Argo CD Helm chart created an empty `argocd-rbac-cm` ConfigMap, causing `PermissionDenied` errors. **Solution:** Patched the `argocd-values.yaml` via Helm to explicitly grant the `admin` user the `role:admin` policy on installation.

---

## Repository Structure

    .
    ├── app/                          # Faved application source code & Dockerfile
    ├── charts/faved-platform-chart/  # Custom Umbrella Helm chart
    │   └── templates/
    │       ├── cert-manager/         # ClusterIssuer for Let's Encrypt
    │       ├── external-dns/         # ExternalDNS Deployment
    │       ├── external-secrets/     # ClusterSecretStore & ExternalSecrets
    │       └── faved-app/            # Deployment, Service, Ingress
    ├── gitops/
    │   ├── applications/             # Argo CD App-of-Apps definitions
    │   └── root-app.yaml             # The root Argo CD Application
    ├── scripts/                      # Helper scripts (e.g., wait-for-argocd.sh)
    ├── terraform/
    │   ├── bootstrap/                # State storage, ACR, CI/CD identities
    │   └── infra/                    # VNet, AKS, Key Vault, Managed Identities
    └── .github/workflows/            # CI/CD pipelines (Apply, Destroy, Build)

---

## Proof of Work

### The GitOps Dashboard
![Argo CD Dashboard](./images/argocd.png)
*All applications (`faved-platform`, `traefik`, `cert-manager`, `external-secrets`, `monitoring`) are Synced and Healthy.*

### The Live Application over HTTPS
![Faved Application](./images/faved-app.png)
*The application served securely via Traefik and Let's Encrypt.*

### Observability
![Grafana Dashboard](./images/grafana.png)
*Prometheus metrics visualized in Grafana, monitoring cluster health and application performance.*

### The CI/CD Pipeline
![GitHub Actions](./images/workflows.png)
*The pipeline passing security scans, building, signing, and promoting the image digest.*

---

## Skills Demonstrated

*   **Cloud & Infrastructure:** Azure (AKS, VNet, ACR, Key Vault, Managed Identities), Terraform, Linux.
*   **Container Orchestration:** Kubernetes (Deployments, Services, Ingress, RBAC, CRDs, Stateful workloads).
*   **CI/CD & GitOps:** GitHub Actions, Argo CD, Helm, Bash scripting.
*   **Security (DevSecOps):** Trivy, Checkov, Cosign (Keyless Signing), OIDC, External Secrets Operator.
*   **Networking & PKI:** Traefik, cert-manager, ExternalDNS, Cloudflare, Let's Encrypt.
*   **Observability:** Prometheus, Grafana.
