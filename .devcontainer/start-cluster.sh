#!/usr/bin/env bash
# Runs every time the dev container starts: bring up (or wake up) a
# single-node k3s cluster with k3d, and point kubectl at a namespace that
# behaves like a CIRRUS one. Safe to re-run by hand at any time:
#
#   bash .devcontainer/start-cluster.sh
#
# To start from nothing:  k3d cluster delete workshop  and run it again.
set -euo pipefail

CLUSTER=workshop
NAMESPACE=${CIRRUS_NAMESPACE:-workshop}
K3S_IMAGE=rancher/k3s:v1.35.12-k3s1      # match CIRRUS's minor, not "latest"
DEMO_IMG=${IMG:-python:3.12-slim}
HERE=$(cd "$(dirname "$0")" && pwd)

log() { printf '\n==> %s\n' "$*"; }

log "waiting for the Docker daemon"
for _ in $(seq 60); do docker info >/dev/null 2>&1 && break; sleep 2; done
docker info >/dev/null 2>&1 || { echo "Docker did not start; re-run this script."; exit 1; }

if k3d cluster get "$CLUSTER" >/dev/null 2>&1; then
  log "starting existing cluster '$CLUSTER'"
  k3d cluster start "$CLUSTER" --wait
else
  log "creating cluster '$CLUSTER' (k3s ${K3S_IMAGE#*:})"
  # Traefik stays on: it is k3s's ingress controller, and lets the
  # Kubernetes lesson try an Ingress through a port-forward.
  k3d cluster create "$CLUSTER" \
    --image "$K3S_IMAGE" \
    --servers 1 --agents 0 \
    --wait --timeout 300s
fi

k3d kubeconfig merge "$CLUSTER" --kubeconfig-merge-default --kubeconfig-switch-context >/dev/null

log "waiting for the API server"
for _ in $(seq 60); do kubectl get --raw /readyz >/dev/null 2>&1 && break; sleep 2; done

log "namespace '$NAMESPACE', with a quota and a LimitRange"
sed "s/\bworkshop\b/${NAMESPACE}/g" "$HERE/workshop-namespace.yaml" | kubectl apply -f -
kubectl config set-context --current --namespace="$NAMESPACE" >/dev/null

log "preloading $DEMO_IMG into the cluster"
# Best effort: if this fails the first pod simply pulls it instead.
if docker pull -q "$DEMO_IMG" >/dev/null && k3d image import "$DEMO_IMG" -c "$CLUSTER" >/dev/null 2>&1; then
  echo "loaded"
else
  echo "skipped; pods will pull it on first use"
fi

log "ready"
kubectl config get-contexts
kubectl get nodes -o wide
