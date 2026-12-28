#!/usr/bin/env bash
# Runs once, when the dev container is created: install the workshop's tools
# at pinned versions. kubectl and helm come from the devcontainer feature;
# everything else is here. Nothing floats -- the same rule the CIRRUS session
# image follows, so a Codespace that worked last month works today.
set -euo pipefail

K3D_VERSION=v5.9.0
STERN_VERSION=1.35.0
YQ_VERSION=v4.55.1

ARCH=$(dpkg --print-architecture)          # amd64 or arm64
BIN=/usr/local/bin

echo "==> k3d ${K3D_VERSION}"
curl -fsSL "https://github.com/k3d-io/k3d/releases/download/${K3D_VERSION}/k3d-linux-${ARCH}" \
  | sudo install -m 0755 /dev/stdin "${BIN}/k3d"

echo "==> stern ${STERN_VERSION}"
curl -fsSL "https://github.com/stern/stern/releases/download/v${STERN_VERSION}/stern_${STERN_VERSION}_linux_${ARCH}.tar.gz" \
  | sudo tar -xz -C "${BIN}" stern

echo "==> yq ${YQ_VERSION}"
curl -fsSL "https://github.com/mikefarah/yq/releases/download/${YQ_VERSION}/yq_linux_${ARCH}" \
  | sudo install -m 0755 /dev/stdin "${BIN}/yq"

echo "==> jq, and the tools the containers lesson pokes at"
sudo apt-get update -qq
sudo apt-get install -y -qq jq procps iproute2 >/dev/null

echo "==> Python packages for the notebooks"
pip install --quiet --no-cache-dir ipykernel kubernetes pyyaml

echo "==> completion, and k as an alias for kubectl"
for rc in ~/.bashrc ~/.zshrc; do
  [ -f "$rc" ] || continue
  grep -q '# cirrus-intro' "$rc" && continue
  shell=$(basename "$rc" | sed 's/^\.//; s/rc$//')
  cat >> "$rc" <<RC
# cirrus-intro
source <(kubectl completion ${shell})
source <(helm completion ${shell})
source <(stern --completion ${shell})
alias k=kubectl
RC
  if [ "$shell" = bash ]; then
    echo 'complete -o default -F __start_kubectl k' >> "$rc"
  else
    echo 'compdef k=kubectl' >> "$rc"
  fi
done

echo "==> /opt/cirrus/versions.txt (the containers lesson reads it)"
sudo mkdir -p /opt/cirrus
{
  echo "# Tools in this Codespace, pinned in .devcontainer/"
  echo "kubectl  $(kubectl version --client -o json | jq -r .clientVersion.gitVersion)"
  echo "helm     $(helm version --short)"
  echo "k3d      ${K3D_VERSION}"
  echo "stern    v${STERN_VERSION}"
  echo "yq       ${YQ_VERSION}"
  echo "jq       $(jq --version)"
  echo "python   $(python3 --version | cut -d' ' -f2)"
} | sudo tee /opt/cirrus/versions.txt >/dev/null

mkdir -p "${CIRRUS_WORKDIR:-$PWD/work}"
echo "==> done; the cluster starts in start-cluster.sh"
