#!/bin/bash
# Ops workstation tool kit (Amazon Linux 2023). Runs once as root on first boot.
# Log: /var/log/cloud-init-output.log   Summary: /var/log/install-tools-summary.log
set -uo pipefail

ARCH=amd64
BIN=/usr/local/bin
TMP=$(mktemp -d)
FAILED=()
cd "$TMP"

# Runs one install step; records the name if it fails but keeps going
step() {
  local name="$1"; shift
  echo "===== Installing $name ====="
  if ( set -e; "$@" ); then echo "OK: $name"; else echo "FAILED: $name"; FAILED+=("$name"); fi
}

# Latest release tag of a GitHub repo, e.g. latest ahmetb/kubectx -> v0.9.5
latest() {
  curl -fsSL "https://api.github.com/repos/$1/releases/latest" | jq -r .tag_name
}

########################################################
# 1. BASE PACKAGES (Amazon Linux repos)
########################################################
step "base packages" dnf install -y \
  git jq unzip tar gzip zip which make gcc vim nano tmux tree htop \
  bash-completion wget curl-minimal openssl \
  bind-utils nmap-ncat tcpdump telnet traceroute mtr iproute net-tools \
  python3 python3-pip nodejs java-21-amazon-corretto-devel maven \
  postgresql15 mariadb105 \
  docker

########################################################
# 2. CONTAINERS
########################################################
install_docker() {
  systemctl enable --now docker
  usermod -aG docker ec2-user
  mkdir -p /usr/libexec/docker/cli-plugins
  curl -fsSLo /usr/libexec/docker/cli-plugins/docker-compose \
    "https://github.com/docker/compose/releases/latest/download/docker-compose-linux-x86_64"
  chmod +x /usr/libexec/docker/cli-plugins/docker-compose
}
step "docker + compose" install_docker

########################################################
# 3. AWS
########################################################
# AWS CLI v2 comes preinstalled on Amazon Linux 2023
step "session-manager-plugin" dnf install -y \
  https://s3.amazonaws.com/session-manager-downloads/plugin/latest/linux_64bit/session-manager-plugin.rpm

step "eksctl" bash -c "curl -fsSL https://github.com/eksctl-io/eksctl/releases/latest/download/eksctl_Linux_${ARCH}.tar.gz | tar xz -C $BIN eksctl"

########################################################
# 4. KUBERNETES
########################################################
install_kubectl() {
  local v; v=$(curl -fsSL https://dl.k8s.io/release/stable.txt)
  curl -fsSLo $BIN/kubectl "https://dl.k8s.io/release/${v}/bin/linux/${ARCH}/kubectl"
  chmod +x $BIN/kubectl
}
step "kubectl" install_kubectl
step "helm" bash -c "curl -fsSL https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash"
step "kustomize" bash -c "curl -fsSL https://raw.githubusercontent.com/kubernetes-sigs/kustomize/master/hack/install_kustomize.sh | bash && mv kustomize $BIN/"
step "k9s" bash -c "curl -fsSL https://github.com/derailed/k9s/releases/latest/download/k9s_Linux_${ARCH}.tar.gz | tar xz -C $BIN k9s"

install_kubectx() {
  local v; v=$(latest ahmetb/kubectx)
  curl -fsSL "https://github.com/ahmetb/kubectx/releases/download/${v}/kubectx_${v}_linux_x86_64.tar.gz" | tar xz -C $BIN kubectx
  curl -fsSL "https://github.com/ahmetb/kubectx/releases/download/${v}/kubens_${v}_linux_x86_64.tar.gz" | tar xz -C $BIN kubens
}
step "kubectx + kubens" install_kubectx

install_stern() {
  local v; v=$(latest stern/stern)
  curl -fsSL "https://github.com/stern/stern/releases/download/${v}/stern_${v#v}_linux_${ARCH}.tar.gz" | tar xz -C $BIN stern
}
step "stern (multi-pod logs)" install_stern

step "kubeconform" bash -c "curl -fsSL https://github.com/yannh/kubeconform/releases/latest/download/kubeconform-linux-${ARCH}.tar.gz | tar xz -C $BIN kubeconform"
step "popeye (cluster linter)" bash -c "curl -fsSL https://github.com/derailed/popeye/releases/latest/download/popeye_linux_${ARCH}.tar.gz | tar xz -C $BIN popeye"

install_velero() {
  local v; v=$(latest vmware-tanzu/velero)
  curl -fsSL "https://github.com/vmware-tanzu/velero/releases/download/${v}/velero-${v}-linux-${ARCH}.tar.gz" | tar xz
  mv "velero-${v}-linux-${ARCH}/velero" $BIN/
}
step "velero (backups)" install_velero

########################################################
# 5. GITOPS + SERVICE MESH
########################################################
step "argocd CLI" bash -c "curl -fsSLo $BIN/argocd https://github.com/argoproj/argo-cd/releases/latest/download/argocd-linux-${ARCH} && chmod +x $BIN/argocd"
step "istioctl" bash -c "curl -fsSL https://istio.io/downloadIstio | sh - && mv istio-*/bin/istioctl $BIN/"

########################################################
# 6. INFRASTRUCTURE AS CODE (HashiCorp repo: terraform, packer, vault)
########################################################
install_hashicorp() {
  dnf config-manager --add-repo https://rpm.releases.hashicorp.com/AmazonLinux/hashicorp.repo
  dnf install -y terraform packer vault
}
step "terraform + packer + vault" install_hashicorp
step "tflint" bash -c "curl -fsSL https://raw.githubusercontent.com/terraform-linters/tflint/master/install_linux.sh | bash"
step "ansible + checkov + yamllint (pip)" pip3 install --no-cache-dir ansible checkov yamllint

########################################################
# 7. GITHUB + YAML/JSON
########################################################
install_gh() {
  dnf config-manager --add-repo https://cli.github.com/packages/rpm/gh-cli.repo
  dnf install -y gh
}
step "GitHub CLI (gh)" install_gh
step "yq" bash -c "curl -fsSLo $BIN/yq https://github.com/mikefarah/yq/releases/latest/download/yq_linux_${ARCH} && chmod +x $BIN/yq"

########################################################
# 8. SECURITY SCANNING
########################################################
step "trivy" bash -c "curl -fsSL https://raw.githubusercontent.com/aquasecurity/trivy/main/contrib/install.sh | sh -s -- -b $BIN"

install_gitleaks() {
  local v; v=$(latest gitleaks/gitleaks)
  curl -fsSL "https://github.com/gitleaks/gitleaks/releases/download/${v}/gitleaks_${v#v}_linux_x64.tar.gz" | tar xz -C $BIN gitleaks
}
step "gitleaks" install_gitleaks

########################################################
# 9. MONITORING + OBSERVABILITY CLIs
########################################################
install_prometheus_tools() {
  local v; v=$(latest prometheus/prometheus)
  curl -fsSL "https://github.com/prometheus/prometheus/releases/download/${v}/prometheus-${v#v}.linux-${ARCH}.tar.gz" | tar xz
  mv "prometheus-${v#v}.linux-${ARCH}/promtool" $BIN/

  v=$(latest prometheus/alertmanager)
  curl -fsSL "https://github.com/prometheus/alertmanager/releases/download/${v}/alertmanager-${v#v}.linux-${ARCH}.tar.gz" | tar xz
  mv "alertmanager-${v#v}.linux-${ARCH}/amtool" $BIN/
}
step "promtool + amtool" install_prometheus_tools

install_logcli() {
  curl -fsSLo logcli.zip "https://github.com/grafana/loki/releases/latest/download/logcli-linux-${ARCH}.zip"
  unzip -o logcli.zip && mv "logcli-linux-${ARCH}" $BIN/logcli && chmod +x $BIN/logcli
}
step "logcli (Loki)" install_logcli

install_k6() {
  local v; v=$(latest grafana/k6)
  curl -fsSL "https://github.com/grafana/k6/releases/download/${v}/k6-${v}-linux-${ARCH}.tar.gz" | tar xz
  mv "k6-${v}-linux-${ARCH}/k6" $BIN/
}
step "k6 (load testing)" install_k6

########################################################
# 10. SHELL QUALITY OF LIFE
########################################################
cat >> /etc/bashrc <<'EOF'
source <(kubectl completion bash)
source <(helm completion bash)
alias k=kubectl
complete -o default -F __start_kubectl k
EOF

########################################################
# SUMMARY
########################################################
rm -rf "$TMP"
{
  echo "Install finished: $(date)"
  if [ ${#FAILED[@]} -eq 0 ]; then echo "All tools installed."
  else echo "Failed: ${FAILED[*]}"; fi
} | tee /var/log/install-tools-summary.log



########################################################
# 1b. PROGRAMMING LANGUAGES + BUILD TOOLS
########################################################

# --- Java: Amazon Corretto 17 and 21 (21 is the default) + Maven ---
install_java() {
  dnf install -y java-17-amazon-corretto-devel java-21-amazon-corretto-devel maven
  alternatives --set java  /usr/lib/jvm/java-21-amazon-corretto.x86_64/bin/java
  alternatives --set javac /usr/lib/jvm/java-21-amazon-corretto.x86_64/bin/javac
  echo 'export JAVA_HOME=/usr/lib/jvm/java-21-amazon-corretto.x86_64' > /etc/profile.d/java.sh
}
step "Java 17 + 21 (Corretto) + Maven" install_java

# --- Gradle (latest release) ---
install_gradle() {
  local v; v=$(curl -fsSL https://services.gradle.org/versions/current | jq -r .version)
  curl -fsSLo gradle.zip "https://services.gradle.org/distributions/gradle-${v}-bin.zip"
  unzip -q gradle.zip -d /opt && ln -sf "/opt/gradle-${v}/bin/gradle" $BIN/gradle
}
step "Gradle" install_gradle

# --- Python: system Python + pip, plus uv for the newest Python versions ---
install_python() {
  dnf install -y python3 python3-pip python3-devel
  curl -fsSL https://astral.sh/uv/install.sh | env UV_INSTALL_DIR=$BIN sh
  $BIN/uv python install 3.13                 # newest Python, run with: uv run --python 3.13 ...
  pip3 install --no-cache-dir \
    boto3 requests pyyaml jinja2 kubernetes \
    pytest black ruff pipx
}
step "Python + uv + DevOps libraries (boto3, kubernetes, pytest...)" install_python

# --- Node.js + npm ---
step "Node.js + npm" dnf install -y nodejs npm

# --- Go ---
install_go() {
  local v; v=$(curl -fsSL 'https://go.dev/VERSION?m=text' | head -1)
  curl -fsSL "https://go.dev/dl/${v}.linux-${ARCH}.tar.gz" | tar xz -C /usr/local
  echo 'export PATH=$PATH:/usr/local/go/bin' > /etc/profile.d/go.sh
}
step "Go" install_go

# --- Rust (for ec2-user) ---
step "Rust" su - ec2-user -c "curl -fsSL https://sh.rustup.rs | sh -s -- -y"