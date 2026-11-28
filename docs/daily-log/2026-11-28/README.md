<div align="center">

<img src="assets/hero-banner.svg" width="100%" alt="FinTech Dev Platform Day, 28 November 2026: eight Terraform stacks deployed in order, from IAM to Platform-Addons"/>

<br/>

![Date](https://img.shields.io/badge/📅_Date-28_Nov_2026-22d3ee?style=for-the-badge&labelColor=0d1117)
![Env](https://img.shields.io/badge/🌱_Env-Dev-34d399?style=for-the-badge&labelColor=0d1117)
![EKS](https://img.shields.io/badge/☸️_EKS-1.36-a78bfa?style=for-the-badge&labelColor=0d1117)
![Terraform](https://img.shields.io/badge/🧱_Terraform-1.17.2-f472b6?style=for-the-badge&labelColor=0d1117)
![Runs](https://img.shields.io/badge/🚀_Deploy_runs-4_green-facc15?style=for-the-badge&labelColor=0d1117)
![Destroy](https://img.shields.io/badge/💣_Destroy-clean-f87171?style=for-the-badge&labelColor=0d1117)

**A full day on the FinTech Dev platform: build it with Terraform, fix it, explore every tool, then tear it down.**
<br/>
<sub>🌙 Best viewed in GitHub <b>dark mode</b>. The three banner images are animated SVGs. Every other diagram is Mermaid, rendered by GitHub.</sub>

</div>

---

> [!IMPORTANT]
> **How the platform tools were deployed today, and how they will be deployed next time**
>
> 🟠 **Today:** all 11 platform tools (Prometheus/Grafana, Loki, Alloy, Fluent Bit, Argo CD, Argo Rollouts, Falco, Kyverno, Velero, Vault Secrets Operator, KEDA) were installed by **Terraform through the Helm provider** (`helm_release` resources in the `Platform-Addons` stack).
>
> 🟢 **Next time:** the platform tools will **not** be installed by Terraform. They move to a **separate Helm charts repository** and are **deployed by Argo CD (GitOps)**. Terraform keeps only the AWS foundations: VPCs, EKS, IRSA roles, S3, KMS and the one-time Argo CD bootstrap.

> [!NOTE]
> This file is a **daily log**. It does not replace the main [`README.md`](../../../README.md) of this repository, which stays as it is.

---

## 🧭 Contents

| # | Section | Diagrams |
|:-:|---|:-:|
| 1 | [⚡ The day in 30 seconds](#-the-day-in-30-seconds) | – |
| 2 | [🗓️ Timeline of the day](#️-timeline-of-the-day) | 1 |
| 3 | [🏗️ The big picture](#️-the-big-picture) | 2 |
| 4 | [🧱 Eight stacks, one order](#-eight-stacks-one-order) | 3 |
| 5 | [🚀 The deploy pipeline](#-the-deploy-pipeline) | SVG · 4 |
| 6 | [🐞 Bug 1: `s3_kms_key_arn` has no value](#-bug-1-s3_kms_key_arn-has-no-value) | 5 |
| 7 | [🧭 "Where is platform-tools?" (the kubectl context)](#-where-is-platform-tools-the-kubectl-context) | 6 |
| 8 | [🧰 What runs in `platform-tools`](#-what-runs-in-platform-tools) | 7 · 8 |
| 9 | [🔌 Opening the dashboards](#-opening-the-dashboards) | 9 |
| 10 | [🔐 Vault on EC2, reached with SSM](#-vault-on-ec2-reached-with-ssm) | 10 |
| 11 | [👥 Who can log in to EKS](#-who-can-log-in-to-eks) | 11 |
| 12 | [📈 Scaling layers: metrics-server, Cluster Autoscaler, Karpenter](#-scaling-layers-metrics-server-cluster-autoscaler-karpenter) | 12 |
| 13 | [🛡️ Kyverno vs Falco](#️-kyverno-vs-falco) | 13 |
| 14 | [🟣 Kyverno: Dev only](#-kyverno-dev-only) | 14 |
| 15 | [📊 Grafana, data sources and ServiceMonitors](#-grafana-data-sources-and-servicemonitors) | 15 · 16 |
| 16 | [💣 Destroying everything cleanly](#-destroying-everything-cleanly) | 17 · 18 |
| 17 | [🌳 Commits and pipeline runs](#-commits-and-pipeline-runs) | 19 |
| 18 | [🔮 Next time: Helm repo + Argo CD](#-next-time-helm-repo--argo-cd) | SVG · 20 · 21 |
| 19 | [🎓 Lessons, interview lines, cheat sheet](#-lessons-interview-lines-cheat-sheet) | – |

---

## ⚡ The day in 30 seconds

| | What happened | Result |
|:-:|---|---|
| 🚀 | Deployed **8 Terraform stacks** to Dev with GitHub Actions + OIDC | ✅ 4 green deploy runs |
| 🐞 | Fixed a leftover root variable (`s3_kms_key_arn`) that broke `terraform plan` | ✅ Dev + Prod cleaned |
| 🧭 | Found the "missing" namespace: `kubectl` was pointing at a local **kind** cluster | ✅ switched to `FinTech-Cluster-Dev` |
| 🔌 | Opened Argo CD, Grafana, Prometheus, Alertmanager, Argo Rollouts with **port-forward** | ✅ all reachable |
| 🔐 | Located **Vault** on EC2 (not in Kubernetes), reached it through **SSM**, installed the arm64 plugin | ⏸️ init postponed |
| 👥 | Audited **EKS access entries**; `Hassan-Dev-iam-role` maps to a group with no RBAC binding | ⚠️ to fix later |
| 🪣 | Added a **`force_destroy`** switch to the S3 module (on for Dev) | ✅ destroy-safe buckets |
| 🟣 | Added **Kyverno 3.10.0**, then limited it to **Dev only** with `enable_kyverno` + a `moved` block | ✅ 6/6 pods running |
| 📊 | Imported Grafana dashboards **6417, 14623, 15760**; learned how data sources and ServiceMonitors are provisioned | ✅ |
| 💣 | Ran **workflow 5 – Destroy**: everything removed | ✅ clean |
| 🔮 | Decided: next time the platform tools go to a **Helm repo + Argo CD** | 📝 planned |

---

## 🗓️ Timeline of the day

<sub>Times are UTC. "~" means approximate (from the conversation, not from a pipeline log).</sub>

```mermaid
%%{init: {'theme':'dark','themeVariables':{'fontFamily':'Segoe UI, Helvetica, Arial','cScale0':'#22d3ee','cScale1':'#a78bfa','cScale2':'#f472b6','cScale3':'#fb923c','cScale4':'#34d399','cScale5':'#facc15','cScale6':'#60a5fa','cScale7':'#f87171','cScaleLabel0':'#05070f','cScaleLabel1':'#05070f','cScaleLabel2':'#05070f','cScaleLabel3':'#05070f','cScaleLabel4':'#05070f','cScaleLabel5':'#05070f','cScaleLabel6':'#05070f','cScaleLabel7':'#05070f'}}}%%
timeline
    title 28 November 2026 · Dev platform day
    section Build
      13.06 : Workflow 4 tweak pushed to dev
      ~13.20 : Plan fails · s3_kms_key_arn has no value
      13.39 : Fix pushed · Deploy run 1 green · all 8 stacks up
    section Explore
      ~14.00 : kubectl pointed at kind · switched to EKS · port-forward dashboards
      ~14.20 : Vault found on EC2 · SSM plugin arm64
      ~14.45 : EKS access entries audit · Karpenter and Kyverno talks
    section Harden
      15.17 : S3 force_destroy · Deploy run 2 green
      15.29 : Kyverno added · Deploy run 3 green
      15.34 : Kyverno Dev only · Deploy run 4 green
    section Observe
      ~16.00 : Grafana dashboards 6417 14623 15760 · data sources · ServiceMonitors
    section Tear down
      16.48 : Destroy workflow · everything removed cleanly
      Next : Platform tools move to a Helm repo deployed by Argo CD
```

---

## 🏗️ The big picture

Four VPCs joined by a Transit Gateway. EKS lives in the App VPC, Vault in the Ops VPC, and every bucket is encrypted with the Dev KMS key.

```mermaid
%%{init: {'theme':'dark','themeVariables':{'fontFamily':'Segoe UI, Helvetica, Arial','lineColor':'#58a6ff','clusterBkg':'#0d1117','clusterBorder':'#30363d'}}}%%
flowchart LR
    GH["🐙 GitHub Actions<br/>OIDC role"]:::purple
    subgraph AWS["☁️ AWS us-east-1 · account 503676493911"]
        direction LR
        subgraph EDGE["🌐 Edge VPC · 10.130.0.0/16"]
            E1["Public entry<br/>NAT · ALB later"]:::orange
        end
        subgraph APP["☸️ App VPC · 10.140.0.0/16"]
            EKS["EKS FinTech-Cluster-Dev<br/>3 core nodes m6a.2xlarge"]:::green
            MSK["Kafka · MSK Serverless<br/>IAM auth 9098"]:::blue
        end
        subgraph DB["🗄️ Database VPC · 10.150.0.0/16"]
            D1["Data subnets"]:::cyan
        end
        subgraph OPS["🛠️ Ops VPC · 10.160.0.0/16"]
            V["Vault EC2<br/>10.160.11.202:8200"]:::yellow
        end
        TGW(("🔀 Transit<br/>Gateway")):::pink
        S3[("🪣 S3<br/>Loki · Velero · data")]:::pink
        KMS["🔑 KMS dev key"]:::purple
    end
    GH -- "terraform apply" --> AWS
    E1 --- TGW
    EKS --- TGW
    D1 --- TGW
    V --- TGW
    EKS -- "IRSA" --> S3
    KMS -. "encrypts" .-> S3
    classDef cyan fill:#082f3a,stroke:#22d3ee,stroke-width:2px,color:#e6edf3
    classDef purple fill:#2a1145,stroke:#a78bfa,stroke-width:2px,color:#e6edf3
    classDef pink fill:#3b1030,stroke:#f472b6,stroke-width:2px,color:#e6edf3
    classDef orange fill:#3a2508,stroke:#fb923c,stroke-width:2px,color:#e6edf3
    classDef green fill:#0d3326,stroke:#34d399,stroke-width:2px,color:#e6edf3
    classDef yellow fill:#3a3208,stroke:#facc15,stroke-width:2px,color:#e6edf3
    classDef blue fill:#0b2545,stroke:#60a5fa,stroke-width:2px,color:#e6edf3
```

---

## 🧱 Eight stacks, one order

Each stack has its **own state file** in `fintech-remote-backed-statefiles`. Later stacks read earlier ones with `terraform_remote_state`, so the order matters.

```mermaid
%%{init: {'theme':'dark','themeVariables':{'fontFamily':'Segoe UI, Helvetica, Arial','lineColor':'#58a6ff'}}}%%
flowchart TB
    IAM["1 · IAM<br/>global"]:::cyan
    KMS["2 · KMS/dev"]:::purple
    S3["3 · S3<br/>global"]:::pink
    NET["4 · Networking/Dev<br/>4 VPCs + TGW"]:::orange
    EKS["5 · EKS/Dev"]:::green
    VAULT["6 · Vault/Dev"]:::yellow
    KAFKA["7 · Kafka/Dev"]:::blue
    ADD["8 · Platform-Addons/Dev<br/>11 Helm releases"]:::red
    IAM ==> KMS ==> S3 ==> NET ==> EKS ==> VAULT ==> KAFKA ==> ADD
    KMS -. "key_arn" .-> S3
    IAM -. "roles" .-> EKS
    NET -. "subnets, VPC ids" .-> EKS
    NET -. "Ops VPC" .-> VAULT
    NET -. "App subnets" .-> KAFKA
    EKS -. "cluster, OIDC" .-> ADD
    VAULT -. "vault_address" .-> ADD
    KMS -. "key_arn" .-> ADD
    classDef cyan fill:#082f3a,stroke:#22d3ee,stroke-width:2px,color:#e6edf3
    classDef purple fill:#2a1145,stroke:#a78bfa,stroke-width:2px,color:#e6edf3
    classDef pink fill:#3b1030,stroke:#f472b6,stroke-width:2px,color:#e6edf3
    classDef orange fill:#3a2508,stroke:#fb923c,stroke-width:2px,color:#e6edf3
    classDef green fill:#0d3326,stroke:#34d399,stroke-width:2px,color:#e6edf3
    classDef yellow fill:#3a3208,stroke:#facc15,stroke-width:2px,color:#e6edf3
    classDef blue fill:#0b2545,stroke:#60a5fa,stroke-width:2px,color:#e6edf3
    classDef red fill:#3d0f14,stroke:#f87171,stroke-width:2px,color:#e6edf3
```

> **Solid arrows** = run order in workflow 4. **Dotted arrows** = "reads outputs from" (remote state).
> `Root-Backend` (the state bucket) and `ECR` are never run by the pipeline.

---

## 🚀 The deploy pipeline

<img src="assets/deploy-pipeline.svg" width="100%" alt="Workflow 4: push to dev, OIDC login, fmt and Checkov gates, then eight stacks in order and a health check"/>

```mermaid
%%{init: {'theme':'dark','themeVariables':{'fontFamily':'Segoe UI, Helvetica, Arial','actorBkg':'#2a1145','actorBorder':'#a78bfa','actorTextColor':'#e6edf3','signalColor':'#22d3ee','signalTextColor':'#e6edf3','noteBkgColor':'#3a3208','noteBorderColor':'#facc15','noteTextColor':'#fff7cc','activationBkgColor':'#0d3326','activationBorderColor':'#34d399','sequenceNumberColor':'#05070f'}}}%%
sequenceDiagram
    autonumber
    actor Dev as 👩‍💻 Engineer
    participant GH as 🐙 GitHub Actions
    participant STS as 🔐 AWS STS
    participant TF as 🧱 Terraform
    participant AWS as ☁️ AWS APIs
    participant K8S as ☸️ EKS
    Dev->>GH: git push dev (Terraform paths)
    GH->>STS: AssumeRoleWithWebIdentity (OIDC token)
    STS-->>GH: short-lived credentials
    GH->>GH: terraform fmt -check, Checkov scan
    loop 8 stacks, one after another
        GH->>TF: init, validate, plan -out plan1
        TF->>AWS: apply plan1
        AWS-->>TF: resources + state saved to S3
    end
    TF->>K8S: helm_release x 11 (Platform-Addons)
    GH->>K8S: kubectl get nodes, get pods -A
    Note over GH,K8S: A failing step stops every later step
```

---

## 🐞 Bug 1: `s3_kms_key_arn` has no value

```text
Error: No value for required variable
  on variables.tf line 56:  variable "s3_kms_key_arn" {
```

**What it means:** the Platform-Addons root module **declared** a variable with no default, and nothing gave it a value. But `main.tf` never used it, because it already reads the key from the KMS stack's state. A leftover declaration still has to get a value, so the plan stopped.

```mermaid
%%{init: {'theme':'dark','themeVariables':{'fontFamily':'Segoe UI, Helvetica, Arial','lineColor':'#58a6ff','clusterBkg':'#0d1117'}}}%%
flowchart LR
    subgraph BEFORE["❌ Before"]
        direction TB
        V1["root variables.tf<br/>variable s3_kms_key_arn<br/>no default"]:::red
        T1["terraform.tfvars<br/>no value"]:::red
        M1["main.tf<br/>uses remote_state key_arn"]:::orange
        X["💥 plan fails"]:::red
        V1 --> X
        T1 --> X
    end
    subgraph AFTER["✅ After"]
        direction TB
        V2["root variables.tf<br/>block deleted"]:::green
        M2["main.tf<br/>s3_kms_key_arn =<br/>remote_state.kms.key_arn"]:::green
        MOD["module platform_addons<br/>variable s3_kms_key_arn kept"]:::cyan
        OK["✅ plan passes"]:::green
        M2 --> MOD --> OK
    end
    BEFORE ==> AFTER
    classDef cyan fill:#082f3a,stroke:#22d3ee,stroke-width:2px,color:#e6edf3
    classDef orange fill:#3a2508,stroke:#fb923c,stroke-width:2px,color:#e6edf3
    classDef green fill:#0d3326,stroke:#34d399,stroke-width:2px,color:#e6edf3
    classDef red fill:#3d0f14,stroke:#f87171,stroke-width:2px,color:#e6edf3
```

**Fix:** deleted the unused block from `Platform-Addons/Dev/variables.tf` **and** `Platform-Addons/Prod/variables.tf` (the same trap). We didn't hard-code the ARN in tfvars.

---

## 🧭 "Where is platform-tools?" (the kubectl context)

`kubectl get ns` showed `calico-*`, `local-path-storage` and an age of 5 days. That's a **local kind cluster**, not EKS. The EKS cluster simply had no kubeconfig entry yet.

```mermaid
%%{init: {'theme':'dark','themeVariables':{'fontFamily':'Segoe UI, Helvetica, Arial','lineColor':'#58a6ff'}}}%%
flowchart LR
    K["💻 kubectl"]:::purple
    CFG{"~/.kube/config<br/>current-context"}:::yellow
    KIND["🐳 kind-wezvatech-cluster<br/>calico · local-path-storage"]:::red
    OLD["🗑️ old FinTech-Cluster<br/>retired account 747240980649"]:::orange
    EKS["☸️ FinTech-Cluster-Dev<br/>platform-tools ✅"]:::green
    K --> CFG
    CFG -- "was" --> KIND
    CFG -. "stale" .-> OLD
    CFG == "aws eks update-kubeconfig" ==> EKS
    classDef purple fill:#2a1145,stroke:#a78bfa,stroke-width:2px,color:#e6edf3
    classDef orange fill:#3a2508,stroke:#fb923c,stroke-width:2px,color:#e6edf3
    classDef green fill:#0d3326,stroke:#34d399,stroke-width:2px,color:#e6edf3
    classDef yellow fill:#3a3208,stroke:#facc15,stroke-width:2px,color:#e6edf3
    classDef red fill:#3d0f14,stroke:#f87171,stroke-width:2px,color:#e6edf3
```

```bash
aws eks update-kubeconfig --name FinTech-Cluster-Dev --region us-east-1
kubectl config get-contexts                  # the * row is the active one
kind delete cluster --name wezvatech-cluster # remove the local kind cluster
```

---

## 🧰 What runs in `platform-tools`

```mermaid
%%{init: {'theme':'dark','themeVariables':{'fontFamily':'Segoe UI, Helvetica, Arial'}}}%%
mindmap
  root((☸️ platform-tools))
    📊 Observability
      kube-prometheus-stack
        Prometheus
        Grafana
        Alertmanager
      Loki
      Alloy
      Fluent Bit
    🔁 GitOps and Delivery
      Argo CD
      Argo Rollouts
    🛡️ Security
      Falco
      Kyverno
      Vault Secrets Operator
    ⚖️ Scaling
      KEDA
    💾 Backup
      Velero
```

```mermaid
%%{init: {'theme':'dark','themeVariables':{'fontFamily':'Segoe UI, Helvetica, Arial','pie1':'#22d3ee','pie2':'#f472b6','pie3':'#a78bfa','pie4':'#facc15','pie5':'#34d399','pieStrokeColor':'#0d1117','pieTitleTextColor':'#e6edf3','pieSectionTextColor':'#05070f','pieLegendTextColor':'#e6edf3'}}}%%
pie showData title Helm charts by category (11 total)
    "Observability" : 4
    "Security" : 3
    "GitOps and Delivery" : 2
    "Scaling" : 1
    "Backup" : 1
```

| Tool | Chart version | What it does |
|---|:-:|---|
| 📊 kube-prometheus-stack | `94.2.0` | Prometheus, Grafana, Alertmanager, node-exporter, kube-state-metrics |
| 📜 Loki | `7.7.0` | Log storage (S3 bucket `fintech-dev-loki-bucket-…`) |
| 🧲 Alloy | `1.16.0` | Telemetry collector, pushes metrics to Prometheus |
| 🐦 Fluent Bit | `0.58.3` | Ships container logs |
| 🐙 Argo CD | `10.20.0` | GitOps deployments |
| 🎯 Argo Rollouts | `2.43.12` | Canary and blue/green releases |
| 🦅 Falco | `9.2.2` | Runtime threat detection (eBPF) |
| 🟣 Kyverno | `3.10.0` | Admission policies (**Dev only**) |
| 💾 Velero | `12.2.5` | Backups to S3 (plugin `v1.14.4`) |
| 🔐 Vault Secrets Operator | `2.0.0` | Syncs Vault secrets into Kubernetes |
| ⚖️ KEDA | `2.21.1` | Event-driven pod autoscaling |

<sub>Also in `kube-system`: EKS add-ons **metrics-server**, **EBS CSI**, CoreDNS, kube-proxy, VPC CNI, plus the **Cluster Autoscaler** Helm release.</sub>

---

## 🔌 Opening the dashboards

Every service is `ClusterIP`, so it's only reachable inside the cluster, and no ingress controller is installed yet. **`kubectl port-forward`** opens a private tunnel from the laptop instead.

```mermaid
%%{init: {'theme':'dark','themeVariables':{'fontFamily':'Segoe UI, Helvetica, Arial','actorBkg':'#082f3a','actorBorder':'#22d3ee','actorTextColor':'#e6edf3','signalColor':'#f472b6','signalTextColor':'#e6edf3','noteBkgColor':'#2a1145','noteBorderColor':'#a78bfa','noteTextColor':'#e6edf3'}}}%%
sequenceDiagram
    participant B as 🌐 Browser
    participant L as 💻 localhost:3000
    participant API as ☸️ EKS API server
    participant S as 🔵 svc grafana:80
    participant P as 📦 Grafana pod
    B->>L: http://localhost:3000
    L->>API: port-forward tunnel (your IAM identity)
    API->>S: forward
    S->>P: ClusterIP to pod
    P-->>B: Grafana login page
    Note over B,P: Nothing is exposed to the internet
```

| Dashboard | Command | URL |
|---|---|---|
| 🐙 Argo CD | `kubectl port-forward svc/argocd-server -n platform-tools 8080:443` | https://localhost:8080 |
| 📊 Grafana | `kubectl port-forward svc/kube-prometheus-stack-grafana -n platform-tools 3000:80` | http://localhost:3000 |
| 🔥 Prometheus | `kubectl port-forward svc/kube-prometheus-stack-prometheus -n platform-tools 9090:9090` | http://localhost:9090 |
| 🚨 Alertmanager | `kubectl port-forward svc/kube-prometheus-stack-alertmanager -n platform-tools 9093:9093` | http://localhost:9093 |
| 🎯 Argo Rollouts | `kubectl port-forward svc/argo-rollouts-dashboard -n platform-tools 3100:3100` | http://localhost:3100 |

> [!TIP]
> Copy the commands from code blocks, not from table borders. A copied `│` character caused
> `error: Service ... does not have a named port '│'`.

---

## 🔐 Vault on EC2, reached with SSM

Vault is **not** in Kubernetes. It's a private EC2 server in the Ops VPC with KMS auto-unseal. Only the **Vault Secrets Operator** runs inside the cluster.

**Why SSM?** No SSH keys, no port 22, no public IP, access controlled by IAM, and every session logged in CloudTrail.

```mermaid
%%{init: {'theme':'dark','themeVariables':{'fontFamily':'Segoe UI, Helvetica, Arial','actorBkg':'#3a3208','actorBorder':'#facc15','actorTextColor':'#fff7cc','signalColor':'#34d399','signalTextColor':'#e6edf3','noteBkgColor':'#3d0f14','noteBorderColor':'#f87171','noteTextColor':'#ffe4e6'}}}%%
sequenceDiagram
    participant Me as 💻 Laptop (aws cli + SSM plugin arm64)
    participant SSM as 🛰️ AWS Systems Manager
    participant Ag as 🤖 SSM agent on Vault EC2
    participant V as 🔐 Vault :8200
    Me->>SSM: start-session AWS-StartPortForwardingSession
    Note over Me,SSM: IAM checks ssm:StartSession
    Ag->>SSM: outbound HTTPS only (no inbound ports)
    SSM-->>Me: tunnel ready, localhost:8200
    Me->>V: http://localhost:8200 through the tunnel
    Note over V: tls_disable = 1 is fine for Dev, needs TLS before Prod
```

```bash
# one-time: Session Manager plugin for Ubuntu arm64
curl "https://s3.amazonaws.com/session-manager-downloads/plugin/latest/ubuntu_arm64/session-manager-plugin.deb" -o session-manager-plugin.deb
sudo dpkg -i session-manager-plugin.deb
```

<sub>⏸️ Vault initialisation (`vault operator init`) and the VSO wiring were postponed to a later session.</sub>

---

## 👥 Who can log in to EKS

```mermaid
%%{init: {'theme':'dark','themeVariables':{'fontFamily':'Segoe UI, Helvetica, Arial','lineColor':'#58a6ff'}}}%%
flowchart LR
    EKS(("☸️ FinTech-<br/>Cluster-Dev")):::green
    PA["FinTech-Platform-Admin"]:::cyan --> |ClusterAdmin| EKS
    OIDC["GithubActions_OIDC_Role"]:::cyan --> |ClusterAdmin| EKS
    ROOT["account root<br/>cluster creator"]:::orange --> |admin| EKS
    APPT["AppTeam-dev-Role"]:::purple --> |Edit · whole cluster ⚠️| EKS
    CICD["FinTech-CI-CD-Deployer-dev"]:::purple --> |Edit| EKS
    WORK["Cluster-Dev-Worker-Role"]:::blue --> |node join| EKS
    HAS["Hassan-Dev-iam-role"]:::red --> |group hassan-devops · no RBAC binding ❌| EKS
    IRSA["IRSA roles<br/>Loki · Velero · EBS-CSI · Autoscaler"]:::yellow -. "pods use OIDC, no access entry needed" .-> EKS
    classDef cyan fill:#082f3a,stroke:#22d3ee,stroke-width:2px,color:#e6edf3
    classDef purple fill:#2a1145,stroke:#a78bfa,stroke-width:2px,color:#e6edf3
    classDef orange fill:#3a2508,stroke:#fb923c,stroke-width:2px,color:#e6edf3
    classDef green fill:#0d3326,stroke:#34d399,stroke-width:2px,color:#e6edf3
    classDef yellow fill:#3a3208,stroke:#facc15,stroke-width:2px,color:#e6edf3
    classDef blue fill:#0b2545,stroke:#60a5fa,stroke-width:2px,color:#e6edf3
    classDef red fill:#3d0f14,stroke:#f87171,stroke-width:2px,color:#e6edf3
```

| Finding | Action |
|---|---|
| ❌ `Hassan-Dev-iam-role` can log in but every call is `Forbidden` | Add an access policy (View/Edit) **or** a RoleBinding for group `hassan-devops` |
| ⚠️ `AppTeam-dev-Role` has Edit on **every** namespace (incl. `kube-system`) | Scope it to app namespaces |
| ✅ qa/stage/prod roles have no entry on the Dev cluster | Expected: they belong to other clusters |

---

## 📈 Scaling layers: metrics-server, Cluster Autoscaler, Karpenter

**metrics-server does not compete with Karpenter.** They work at different layers: pods first, then nodes.

```mermaid
%%{init: {'theme':'dark','themeVariables':{'fontFamily':'Segoe UI, Helvetica, Arial','lineColor':'#58a6ff','clusterBkg':'#0d1117'}}}%%
flowchart TB
    T["📈 Traffic goes up"]:::yellow
    subgraph POD["Layer 1 · Pods"]
        MS["metrics-server<br/>CPU and memory"]:::cyan
        HPA["HPA / KEDA<br/>3 → 10 replicas"]:::cyan
    end
    PEND["⏳ 7 pods Pending<br/>nodes are full"]:::red
    subgraph NODE["Layer 2 · Nodes (pick one)"]
        CA["Cluster Autoscaler<br/>grows a fixed node group<br/>~3-5 min · one instance type"]:::orange
        KAR["Karpenter<br/>calls EC2 directly<br/>under 1 min · cheapest fit · Spot<br/>consolidates idle nodes"]:::green
    end
    RUN["✅ Pods Running"]:::green
    T --> MS --> HPA --> PEND
    PEND --> CA --> RUN
    PEND --> KAR --> RUN
    classDef cyan fill:#082f3a,stroke:#22d3ee,stroke-width:2px,color:#e6edf3
    classDef orange fill:#3a2508,stroke:#fb923c,stroke-width:2px,color:#e6edf3
    classDef green fill:#0d3326,stroke:#34d399,stroke-width:2px,color:#e6edf3
    classDef yellow fill:#3a3208,stroke:#facc15,stroke-width:2px,color:#e6edf3
    classDef red fill:#3d0f14,stroke:#f87171,stroke-width:2px,color:#e6edf3
```

> 🎤 *"Cluster Autoscaler adds nodes from fixed node groups. Karpenter launches the right-sized, cheapest node and repacks nodes to save money. metrics-server is a separate layer that feeds HPA and KEDA."*

---

## 🛡️ Kyverno vs Falco

**Kyverno stops bad YAML from getting in. Falco catches bad behaviour once something is running.** You need both.

```mermaid
%%{init: {'theme':'dark','themeVariables':{'fontFamily':'Segoe UI, Helvetica, Arial','lineColor':'#58a6ff'}}}%%
flowchart LR
    CODE["👩‍💻 Code + YAML"]:::purple
    BUILD["🏗️ BUILD<br/>Checkov · Trivy · image signing"]:::cyan
    ADMIT["🟣 ADMIT · Kyverno<br/>no privileged · no :latest<br/>own ECR only · limits required"]:::pink
    RUNTIME["🦅 RUNTIME · Falco<br/>shell in container · read /etc/shadow<br/>unexpected binary"]:::orange
    NET["🧱 NETWORK<br/>NetworkPolicies"]:::blue
    ALERT["🚨 Falcosidekick<br/>Slack · SIEM"]:::red
    BLOCK["⛔ request rejected"]:::red
    CODE --> BUILD --> ADMIT --> RUNTIME --> NET
    ADMIT -- "bad YAML" --> BLOCK
    RUNTIME -- "suspicious syscall" --> ALERT
    classDef cyan fill:#082f3a,stroke:#22d3ee,stroke-width:2px,color:#e6edf3
    classDef purple fill:#2a1145,stroke:#a78bfa,stroke-width:2px,color:#e6edf3
    classDef pink fill:#3b1030,stroke:#f472b6,stroke-width:2px,color:#e6edf3
    classDef orange fill:#3a2508,stroke:#fb923c,stroke-width:2px,color:#e6edf3
    classDef blue fill:#0b2545,stroke:#60a5fa,stroke-width:2px,color:#e6edf3
    classDef red fill:#3d0f14,stroke:#f87171,stroke-width:2px,color:#e6edf3
```

| | 🟣 Kyverno | 🦅 Falco |
|---|---|---|
| **When** | At admission, before the object exists | While the container runs |
| **Looks at** | The YAML sent to the API server | Linux syscalls (eBPF) |
| **Blocks?** | ✅ Yes, rejects | ❌ No, detects and alerts |

---

## 🟣 Kyverno: Dev only

Kyverno was first added to Dev **and** Prod, then limited to **Dev only**. A `moved` block kept the running Dev release, so it wasn't reinstalled (plan: `0 add, 0 change, 0 destroy`).

```mermaid
%%{init: {'theme':'dark','themeVariables':{'fontFamily':'Segoe UI, Helvetica, Arial','lineColor':'#58a6ff','clusterBkg':'#0d1117'}}}%%
flowchart TB
    subgraph MOD["📦 modules/platform_addons"]
        VAR["variable enable_kyverno<br/>default = false"]:::purple
        OPT["chart_versions.kyverno<br/>optional(string)"]:::purple
        MV["moved {<br/>helm_release.kyverno →<br/>helm_release.kyverno[0] }"]:::yellow
        HR["helm_release kyverno<br/>count = enable_kyverno ? 1 : 0"]:::pink
        VAR --> HR
        OPT --> HR
        MV -.-> HR
    end
    DEV["🌱 Dev tfvars<br/>enable_kyverno = true<br/>kyverno = 3.10.0"]:::green
    PROD["🏦 Prod tfvars<br/>(nothing set)"]:::orange
    DEV --> MOD --> D1["✅ Dev: 6 Kyverno pods<br/>3 × admission controller"]:::green
    PROD --> MOD --> P1["⛔ Prod: count = 0<br/>not installed"]:::red
    classDef purple fill:#2a1145,stroke:#a78bfa,stroke-width:2px,color:#e6edf3
    classDef pink fill:#3b1030,stroke:#f472b6,stroke-width:2px,color:#e6edf3
    classDef orange fill:#3a2508,stroke:#fb923c,stroke-width:2px,color:#e6edf3
    classDef green fill:#0d3326,stroke:#34d399,stroke-width:2px,color:#e6edf3
    classDef yellow fill:#3a3208,stroke:#facc15,stroke-width:2px,color:#e6edf3
    classDef red fill:#3d0f14,stroke:#f87171,stroke-width:2px,color:#e6edf3
```

<sub>Also found on the way: the module's own `chart_versions` type had no `kyverno` field (validate would have failed), and `policyReportsCleanup` isn't a key in chart 3.10.0.</sub>

---

## 📊 Grafana, data sources and ServiceMonitors

**Why does Grafana already "know" Prometheus?** The chart sets it up by default. Only Loki was added by our Terraform (`additionalDataSources`). A sidecar container loads both.

```mermaid
%%{init: {'theme':'dark','themeVariables':{'fontFamily':'Segoe UI, Helvetica, Arial','lineColor':'#58a6ff'}}}%%
flowchart LR
    DEF["📦 chart default values<br/>Prometheus + Alertmanager"]:::cyan
    OUR["🧱 our Terraform values<br/>additionalDataSources: Loki"]:::pink
    CM["🗂️ ConfigMap<br/>label grafana_datasource=1"]:::yellow
    SC["🔎 Grafana sidecar<br/>watches labelled ConfigMaps"]:::purple
    G["📊 Grafana<br/>data sources ready"]:::green
    DASH["📈 ConfigMaps<br/>grafana_dashboard=1"]:::orange
    DEF --> CM
    OUR --> CM
    CM --> SC --> G
    DASH --> SC
    classDef cyan fill:#082f3a,stroke:#22d3ee,stroke-width:2px,color:#e6edf3
    classDef purple fill:#2a1145,stroke:#a78bfa,stroke-width:2px,color:#e6edf3
    classDef pink fill:#3b1030,stroke:#f472b6,stroke-width:2px,color:#e6edf3
    classDef orange fill:#3a2508,stroke:#fb923c,stroke-width:2px,color:#e6edf3
    classDef green fill:#0d3326,stroke:#34d399,stroke-width:2px,color:#e6edf3
    classDef yellow fill:#3a3208,stroke:#facc15,stroke-width:2px,color:#e6edf3
```

> 💡 Use the **DNS name** in a data source (`http://kube-prometheus-stack-prometheus.platform-tools.svc.cluster.local:9090`), never the ClusterIP. The IP changes after every redeploy.

**How does Prometheus find a tool's metrics?** Through the **Prometheus Operator `ServiceMonitor` CRD**:

```mermaid
%%{init: {'theme':'dark','themeVariables':{'fontFamily':'Segoe UI, Helvetica, Arial','actorBkg':'#0d3326','actorBorder':'#34d399','actorTextColor':'#e6edf3','signalColor':'#facc15','signalTextColor':'#e6edf3','noteBkgColor':'#0b2545','noteBorderColor':'#60a5fa','noteTextColor':'#e6edf3'}}}%%
sequenceDiagram
    participant H as ⎈ Helm chart (serviceMonitor.enabled true)
    participant SM as 📄 ServiceMonitor CRD
    participant OP as 🤖 Prometheus Operator
    participant PR as 🔥 Prometheus
    participant T as 🧰 Tool /metrics
    participant GR as 📊 Grafana
    H->>SM: create ServiceMonitor
    OP->>SM: discover (serviceMonitorSelectorNilUsesHelmValues false)
    OP->>PR: update scrape config
    loop every 30s
        PR->>T: GET /metrics
    end
    GR->>PR: PromQL query
    PR-->>GR: time series, drawn as panels
```

| Tool (chart version) | Value to switch on |
|---|---|
| 🐦 Fluent Bit `0.58.3` | `serviceMonitor.enabled: true` |
| 💾 Velero `12.2.5` | `metrics.serviceMonitor.enabled: true` |
| 🟣 Kyverno `3.10.0` | `admissionController / backgroundController / cleanupController / reportsController .serviceMonitor.enabled: true` |
| 🦅 Falco `9.2.2` | `metrics.enabled: true` + `serviceMonitor.create: true` |
| 🐙 Argo CD `10.20.0` | `controller / server / repoServer .metrics.enabled` + `.metrics.serviceMonitor.enabled: true` |
| ⚖️ KEDA `2.21.1` | `prometheus.operator.enabled` + `prometheus.operator.serviceMonitor.enabled: true` |

**Dashboards imported today** (Grafana → Dashboards → New → Import → ID → pick *Prometheus*): `6417`, `14623`, `15760` (*Kubernetes / Views / Pods*: per-pod info, CPU/RAM against requests and limits, OOM kills, restarts, network).

> [!WARNING]
> UI-imported dashboards live inside the Grafana pod (no persistent disk), so they **disappear on restart or redeploy**. Keep them as code in the Helm values instead.

> [!NOTE]
> **Error rate and p95 latency** need app metrics. Ledger already ships Spring Boot Actuator + Micrometer (`http_server_requests_seconds`), but Ledger was **not deployed** today: there are no pods and the ECR repo is empty. It needs CI → ECR → Argo CD first, then a ServiceMonitor and `percentiles-histogram`.

---

## 💣 Destroying everything cleanly

```mermaid
%%{init: {'theme':'dark','themeVariables':{'fontFamily':'Segoe UI, Helvetica, Arial','lineColor':'#f87171'}}}%%
flowchart TB
    PRE["🧹 Before destroy<br/>delete Argo CD Applications<br/>no LoadBalancer services · no Ingress"]:::yellow
    A["1 · Platform-Addons<br/>uninstall Helm · delete namespace → PVCs → EBS"]:::red
    B["2 · Kafka"]:::red
    C["3 · Vault EC2"]:::red
    D["4 · EKS"]:::red
    E["5 · Networking<br/>fails if an ELB or ENI is left ⚠️"]:::orange
    F["6 · S3<br/>force_destroy empties buckets ✅"]:::pink
    G["7 · KMS<br/>30-day deletion window"]:::purple
    H["8 · IAM"]:::cyan
    CHK["🔍 After: no ELBs · no available volumes · no snapshots"]:::green
    PRE --> A --> B --> C --> D --> E --> F --> G --> H --> CHK
    classDef cyan fill:#082f3a,stroke:#22d3ee,stroke-width:2px,color:#e6edf3
    classDef purple fill:#2a1145,stroke:#a78bfa,stroke-width:2px,color:#e6edf3
    classDef pink fill:#3b1030,stroke:#f472b6,stroke-width:2px,color:#e6edf3
    classDef orange fill:#3a2508,stroke:#fb923c,stroke-width:2px,color:#e6edf3
    classDef green fill:#0d3326,stroke:#34d399,stroke-width:2px,color:#e6edf3
    classDef yellow fill:#3a3208,stroke:#facc15,stroke-width:2px,color:#e6edf3
    classDef red fill:#3d0f14,stroke:#f87171,stroke-width:2px,color:#e6edf3
```

**The S3 `force_destroy` switch** (module default `false`, set to `true` by `force_destroy_buckets` in Dev tfvars):

```mermaid
%%{init: {'theme':'dark','themeVariables':{'fontFamily':'Segoe UI, Helvetica, Arial','lineColor':'#58a6ff','primaryColor':'#0b2545','primaryBorderColor':'#60a5fa','primaryTextColor':'#e6edf3'}}}%%
stateDiagram-v2
    direction LR
    [*] --> Empty: bucket created
    Empty --> HasData: Loki and Velero write objects
    HasData --> Blocked: destroy with force_destroy false
    Blocked --> HasData: BucketNotEmpty error
    HasData --> Deleted: destroy with force_destroy true
    Empty --> Deleted: destroy (any setting)
    Deleted --> [*]
    note right of Blocked
        Keep false for Stage, Prod
        and compliance data
    end note
```

```bash
# leftover check after a destroy, all three should print []
aws elbv2 describe-load-balancers --region us-east-1 --query 'LoadBalancers[].LoadBalancerName'
aws ec2 describe-volumes --region us-east-1 --filters Name=status,Values=available --query 'Volumes[].VolumeId'
aws ec2 describe-snapshots --owner-ids self --region us-east-1 --query 'Snapshots[].SnapshotId'
```

---

## 🌳 Commits and pipeline runs

```mermaid
%%{init: {'theme':'dark','themeVariables':{'fontFamily':'Segoe UI, Helvetica, Arial','git0':'#a78bfa','git1':'#22d3ee','gitBranchLabel0':'#05070f','gitBranchLabel1':'#05070f','commitLabelColor':'#e6edf3','commitLabelBackground':'#161b22','tagLabelColor':'#05070f','tagLabelBackground':'#facc15'}, 'gitGraph': {'mainBranchName':'main','showCommitLabel':true}}}%%
gitGraph
    commit id: "b66920d PR 23"
    branch dev
    checkout dev
    commit id: "11f8669 workflow tweak"
    commit id: "47c0aa1 drop s3_kms_key_arn" tag: "run 1 green"
    commit id: "a40c6fe S3 force_destroy" tag: "run 2 green"
    commit id: "36d8130 add Kyverno" tag: "run 3 green"
    commit id: "d59ffef Kyverno Dev only" tag: "run 4 green"
    commit id: "docs daily log" type: HIGHLIGHT
    checkout main
    merge dev id: "merge to main" tag: "skip ci"
```

| Run | Workflow | Started (UTC) | Result |
|:-:|---|:-:|:-:|
| `46150670885` | 4 · Deploy (s3_kms fix) | 13:39 | ✅ |
| `46159062011` | 4 · Deploy (S3 force_destroy) | 15:17 | ✅ |
| `46160094319` | 4 · Deploy (Kyverno added) | 15:29 | ✅ |
| `46160604231` | 4 · Deploy (Kyverno Dev only) | 15:34 | ✅ |
| `46167146317` | 5 · Destroy | 16:48 | ✅ |

<sub>This README was pushed with `[skip ci]`, and only touches `docs/`, which is outside workflow 4's path filter. No pipeline ran and nothing was provisioned for it.</sub>

---

## 🔮 Next time: Helm repo + Argo CD

<img src="assets/today-vs-next.svg" width="100%" alt="Left: today Terraform Helm provider installs the tools through workflow 4. Right: next time a Helm charts repo is synced by Argo CD into EKS."/>

**App of Apps:** one root Application points to a folder that holds one Application per tool. Sync waves install CRDs first.

```mermaid
%%{init: {'theme':'dark','themeVariables':{'fontFamily':'Segoe UI, Helvetica, Arial','lineColor':'#58a6ff','clusterBkg':'#0d1117'}}}%%
flowchart LR
    REPO[("🐙 platform-gitops repo<br/>charts + values")]:::blue
    ROOT["🌳 root-app.yaml<br/>applied once"]:::yellow
    ARGO(("🔁 Argo CD<br/>auto-sync<br/>self-heal")):::pink
    subgraph W0["wave 0 · CRDs first"]
        P1["kube-prometheus-stack"]:::cyan
        P2["Kyverno"]:::purple
    end
    subgraph W1["wave 1 · core tools"]
        P3["Loki · Alloy · Fluent Bit"]:::cyan
        P4["Falco · VSO · KEDA"]:::purple
        P5["Velero · Argo Rollouts"]:::orange
    end
    subgraph W2["wave 2 · apps"]
        P6["Ledger · Payment · Fraud<br/>Notification · BFF"]:::green
    end
    REPO --> ROOT --> ARGO
    ARGO --> W0 --> W1 --> W2
    classDef cyan fill:#082f3a,stroke:#22d3ee,stroke-width:2px,color:#e6edf3
    classDef purple fill:#2a1145,stroke:#a78bfa,stroke-width:2px,color:#e6edf3
    classDef pink fill:#3b1030,stroke:#f472b6,stroke-width:2px,color:#e6edf3
    classDef orange fill:#3a2508,stroke:#fb923c,stroke-width:2px,color:#e6edf3
    classDef green fill:#0d3326,stroke:#34d399,stroke-width:2px,color:#e6edf3
    classDef yellow fill:#3a3208,stroke:#facc15,stroke-width:2px,color:#e6edf3
    classDef blue fill:#0b2545,stroke:#60a5fa,stroke-width:2px,color:#e6edf3
```

**Who owns what next time:**

```mermaid
%%{init: {'theme':'dark','themeVariables':{'fontFamily':'Segoe UI, Helvetica, Arial','lineColor':'#58a6ff','clusterBkg':'#0d1117'}}}%%
flowchart TB
    subgraph TF["🧱 Terraform (AWS resources)"]
        direction LR
        T1["VPCs + TGW"]:::orange
        T2["EKS + node groups"]:::orange
        T3["IRSA roles<br/>Loki · Velero · EBS"]:::orange
        T4["S3 buckets + KMS"]:::orange
        T5["Argo CD bootstrap<br/>one helm install"]:::yellow
    end
    subgraph GO["🔁 Argo CD (Kubernetes objects)"]
        direction LR
        G1["all platform tools<br/>Helm charts + values"]:::green
        G2["ServiceMonitors<br/>Kyverno policies"]:::green
        G3["microservices"]:::green
    end
    T3 -. "role ARN in SA annotation" .-> G1
    T4 -. "bucket names in values" .-> G1
    T5 ==> GO
    classDef orange fill:#3a2508,stroke:#fb923c,stroke-width:2px,color:#e6edf3
    classDef green fill:#0d3326,stroke:#34d399,stroke-width:2px,color:#e6edf3
    classDef yellow fill:#3a3208,stroke:#facc15,stroke-width:2px,color:#e6edf3
```

| Checklist for the GitOps run | |
|---|:-:|
| Remove the tool `helm_release`s from Platform-Addons (keep IRSA, buckets, Argo CD bootstrap) | ☐ |
| Create the platform Helm repo with App of Apps + sync waves | ☐ |
| Turn on `serviceMonitor` in every tool's values | ☐ |
| Keep Kyverno Dev-only through an ApplicationSet per environment | ☐ |
| Add a "delete Argo CD Applications" step at the start of workflow 5 | ☐ |
| Fix `Hassan-Dev-iam-role` RBAC, scope `AppTeam-dev-Role` | ☐ |
| Vault: `operator init`, auth for VSO, TLS before Prod | ☐ |

---

## 🎓 Lessons, interview lines, cheat sheet

<table>
<tr><td>

### 💡 Lessons
1. A **declared but unused** root variable still needs a value.
2. Check `kubectl config current-context` **before** debugging "missing" things.
3. `ClusterIP` = internal only. Use port-forward now, ingress + TLS + SSO later.
4. Use a **`moved`** block when adding `count` to an existing resource.
5. `terraform destroy` only knows its **state**. Helm and Argo CD extras leave AWS leftovers.
6. Use DNS names, not ClusterIPs, in configs.

</td><td>

### 🎤 Interview lines
- *"Infra is split into 8 Terraform stacks with remote state, deployed in order by GitHub Actions using OIDC, so no AWS keys are stored."*
- *"Prometheus discovers targets through Prometheus Operator **ServiceMonitor** CRDs."*
- *"Kyverno is admission control, Falco is runtime detection: defence in depth."*
- *"Karpenter right-sizes and consolidates nodes. metrics-server feeds HPA."*
- *"Vault runs on private EC2 with KMS auto-unseal, reached only through SSM."*

</td></tr>
</table>

### 🧾 Cheat sheet

```bash
# cluster access
aws eks update-kubeconfig --name FinTech-Cluster-Dev --region us-east-1
kubectl config get-contexts

# usage (metrics-server)
kubectl top nodes
kubectl top pods -A --sort-by=memory
kubectl top pods -A --no-headers | awk '{cpu[$1]+=$3; mem[$1]+=$4} END {for (n in cpu) printf "%-20s %6dm %8dMi\n", n, cpu[n], mem[n]}'

# passwords (user admin)
kubectl -n platform-tools get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d; echo
kubectl -n platform-tools get secret kube-prometheus-stack-grafana -o jsonpath='{.data.admin-password}' | base64 -d; echo

# Vault over SSM
aws ssm start-session --region us-east-1 --target <vault-instance-id> \
  --document-name AWS-StartPortForwardingSession --parameters '{"portNumber":["8200"],"localPortNumber":["8200"]}'

# find the ServiceMonitor key of any chart
helm show values <repo>/<chart> --version <v> | grep -n -i -A3 servicemonitor
```

<div align="center">
<br/>

![Made with](https://img.shields.io/badge/built_with-Terraform_·_EKS_·_Helm_·_GitHub_Actions-a78bfa?style=flat-square&labelColor=0d1117)
![Next](https://img.shields.io/badge/next-Helm_repo_+_Argo_CD-34d399?style=flat-square&labelColor=0d1117)

<sub>Daily log · 28 November 2026 · Dev environment</sub>
</div>
