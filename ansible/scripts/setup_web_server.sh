#!/usr/bin/env bash
# Idempotent Apache install for Ubuntu
 
set -euo pipefail
 
sudo apt-get update -y
sudo apt-get install -y apache2
sudo systemctl enable --now apache2
sudo ufw allow in "Apache"
echo "Apache ready on $(hostname)"