#!/usr/bin/env bash
set -euo pipefail
 
# 1. Provision with Terraform
cd terraform
# terraform init -upgrade
# terraform apply -auto-approve
TF_OUTPUT_JSON=$(terraform output -json)          # capture outputs
cd ..
 
# 2. Build a one-shot inventory file
PUBLIC_IPS=$(echo "$TF_OUTPUT_JSON" | jq -r '.public_ips.value[]')
# INV_FILE=$(mktemp)
INV_FILE=$(mktemp /tmp/ansible_inv_XXXXXX.ini)
{
  echo "[freshly_built]"
  for ip in $PUBLIC_IPS; do
    echo "${ip} ansible_user=ubuntu ansible_ssh_private_key_file=~/awsIH/eu-central-1-main-hagen01.pem ansible_ssh_extra_args='-o StrictHostKeyChecking=no'"
  done
} > "$INV_FILE"
 
# 3. Run Ansible against new hosts
# ANSIBLE_CFG=$(mktemp)
ANSIBLE_CFG=$(mktemp /tmp/ansible_cfg_XXXXXX.cfg)
echo -e "[defaults]\ninventory = ${INV_FILE}" > "$ANSIBLE_CFG"
export ANSIBLE_CONFIG="$ANSIBLE_CFG"
 
cd ansible
ansible-playbook site.yml
 
echo "✔ Done — servers ready at: $PUBLIC_IPS"
echo "  Inventory used: $INV_FILE"