#!/usr/bin/env bash
# Installs DevOps tools. Each tool uses its publisher's official release.
# Versions: leave a *_VERSION empty to use the latest at build time, or pin it (recommended once a build works).
# The final versions are written to /etc/devbox-versions.txt so every build records what it contains.
set -euo pipefail
curl() { printf ">> %s\n" "${@: -1}" >&2; command curl --retry 10 --retry-delay 2 --retry-all-errors --connect-timeout 20 --speed-limit 51200 --speed-time 15 --max-time 600 "$@"; }

ARCH="${TARGETARCH:-$(dpkg --print-architecture)}"      # amd64 or arm64
case "$ARCH" in amd64) ALT=x86_64;; arm64) ALT=aarch64;; *) echo "unsupported arch $ARCH"; exit 1;; esac

: "${KUBECTL_VERSION:=v1.37.4}" "${HELM_VERSION:=v4.3.3}" "${KIND_VERSION:=v0.33.0}" "${TERRAFORM_VERSION:=1.17.3}"
: "${TERRAGRUNT_VERSION:=v1.2.4}" "${ARGOCD_VERSION:=v3.6.6}" "${K9S_VERSION:=v0.60.0}" "${TRIVY_VERSION:=v0.77.0}" "${YQ_VERSION:=v4.54.3}"

# newest tag of a GitHub project, without using the rate-limited API
gh_latest() { curl -fsSLI -o /dev/null -w '%{url_effective}' "https://github.com/$1/releases/latest" | sed 's#.*/##'; }
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
VERS=/etc/devbox-versions.txt; : > "$VERS"
note() { echo "$1 $2" >> "$VERS"; }

# kubectl (checksum verified)
KUBECTL_VERSION="${KUBECTL_VERSION:-$(curl -fsSL https://dl.k8s.io/release/stable.txt)}"
curl -fsSL -o "$tmp/kubectl" "https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/${ARCH}/kubectl"
curl -fsSL -o "$tmp/kubectl.sha256" "https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/${ARCH}/kubectl.sha256"
echo "$(cat "$tmp/kubectl.sha256")  $tmp/kubectl" | sha256sum --check
install -m 0755 "$tmp/kubectl" /usr/local/bin/kubectl; note kubectl "$KUBECTL_VERSION"

# helm
HELM_VERSION="${HELM_VERSION:-$(curl -fsSL https://get.helm.sh/helm-latest-version)}"
curl -fsSL -o "$tmp/dl.tgz" "https://get.helm.sh/helm-${HELM_VERSION}-linux-${ARCH}.tar.gz" && tar -xzf "$tmp/dl.tgz" -C "$tmp"
install -m 0755 "$tmp/linux-${ARCH}/helm" /usr/local/bin/helm; note helm "$HELM_VERSION"

# kind
KIND_VERSION="${KIND_VERSION:-$(gh_latest kubernetes-sigs/kind)}"
curl -fsSL -o "$tmp/kind" "https://github.com/kubernetes-sigs/kind/releases/download/${KIND_VERSION}/kind-linux-${ARCH}"
install -m 0755 "$tmp/kind" /usr/local/bin/kind; note kind "$KIND_VERSION"

# terraform
TERRAFORM_VERSION="${TERRAFORM_VERSION:-$(curl -fsSL https://checkpoint-api.hashicorp.com/v1/check/terraform | jq -r .current_version)}"
curl -fsSL -o "$tmp/tf.zip" "https://releases.hashicorp.com/terraform/${TERRAFORM_VERSION}/terraform_${TERRAFORM_VERSION}_linux_${ARCH}.zip"
unzip -q -o "$tmp/tf.zip" -d "$tmp" terraform && install -m 0755 "$tmp/terraform" /usr/local/bin/terraform; note terraform "$TERRAFORM_VERSION"

# terragrunt
TERRAGRUNT_VERSION="${TERRAGRUNT_VERSION:-$(gh_latest gruntwork-io/terragrunt)}"
curl -fsSL -o "$tmp/terragrunt" "https://github.com/gruntwork-io/terragrunt/releases/download/${TERRAGRUNT_VERSION}/terragrunt_linux_${ARCH}"
install -m 0755 "$tmp/terragrunt" /usr/local/bin/terragrunt; note terragrunt "$TERRAGRUNT_VERSION"

# argocd CLI
ARGOCD_VERSION="${ARGOCD_VERSION:-$(gh_latest argoproj/argo-cd)}"
curl -fsSL -o "$tmp/argocd" "https://github.com/argoproj/argo-cd/releases/download/${ARGOCD_VERSION}/argocd-linux-${ARCH}"
install -m 0755 "$tmp/argocd" /usr/local/bin/argocd; note argocd "$ARGOCD_VERSION"

# k9s
K9S_VERSION="${K9S_VERSION:-$(gh_latest derailed/k9s)}"
curl -fsSL -o "$tmp/dl.tgz" "https://github.com/derailed/k9s/releases/download/${K9S_VERSION}/k9s_Linux_${ARCH}.tar.gz" && tar -xzf "$tmp/dl.tgz" -C "$tmp" k9s
install -m 0755 "$tmp/k9s" /usr/local/bin/k9s; note k9s "$K9S_VERSION"

# trivy (its release files name the architectures differently)
TRIVY_VERSION="${TRIVY_VERSION:-$(gh_latest aquasecurity/trivy)}"
case "$ARCH" in amd64) TARCH=64bit;; arm64) TARCH=ARM64;; esac
curl -fsSL -o "$tmp/dl.tgz" "https://github.com/aquasecurity/trivy/releases/download/${TRIVY_VERSION}/trivy_${TRIVY_VERSION#v}_Linux-${TARCH}.tar.gz" && tar -xzf "$tmp/dl.tgz" -C "$tmp" trivy
install -m 0755 "$tmp/trivy" /usr/local/bin/trivy; note trivy "$TRIVY_VERSION"

# yq (mikefarah)
YQ_VERSION="${YQ_VERSION:-$(gh_latest mikefarah/yq)}"
curl -fsSL -o "$tmp/yq" "https://github.com/mikefarah/yq/releases/download/${YQ_VERSION}/yq_linux_${ARCH}"
install -m 0755 "$tmp/yq" /usr/local/bin/yq; note yq "$YQ_VERSION"

# AWS CLI v2
curl -fsSL -o "$tmp/aws.zip" "https://awscli.amazonaws.com/awscli-exe-linux-${ALT}.zip"
unzip -q "$tmp/aws.zip" -d "$tmp" && "$tmp/aws/install" --update; note awscli "$(aws --version 2>&1 | cut -d' ' -f1)"

# Google Cloud CLI (official apt repo)
curl -fsSL https://packages.cloud.google.com/apt/doc/apt-key.gpg | gpg --dearmor -o /usr/share/keyrings/cloud.google.gpg
echo "deb [signed-by=/usr/share/keyrings/cloud.google.gpg] https://packages.cloud.google.com/apt cloud-sdk main" > /etc/apt/sources.list.d/google-cloud-sdk.list
apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends google-cloud-cli
note gcloud "$(dpkg-query -W -f='${Version}' google-cloud-cli)"

# Azure CLI (Microsoft's apt installer script; set INSTALL_AZURE=false to skip)
if [ "${INSTALL_AZURE:-true}" = "true" ]; then
  curl -fsSL https://aka.ms/InstallAzureCLIDeb | bash
  note azure-cli "$(az version -o tsv --query '"azure-cli"' 2>/dev/null || echo unknown)"
fi

# Python tools, each in its own isolated environment
export PIPX_HOME=/opt/pipx PIPX_BIN_DIR=/usr/local/bin
pipx install ansible-core && pipx install pylint
note ansible "$(ansible --version | head -1)"

rm -rf /var/lib/apt/lists/*
echo "--- installed ---"; cat "$VERS"
