#!/bin/bash

set -e

# Install mise (on first run):
if [[ ! -x $(which mise) ]]; then
  echo "Installing mise-en-place"
  curl https://mise.run | sh

  # Make sure there's a global config file:
  touch ~/.config/mise/config.toml

  # Symlink mise.toml:
  ln -s ~/.dotfiles/mise.toml ~/.config/mise/mise.toml

  # Install all tools in mise.config.toml:
  mise bootstrap
fi

# Install Ansible (on first run):
if [[ ! -x $(which ansible) ]]; then
  echo "Installing Ansible"
  sudo apt update
  sudo apt install --yes software-properties-common
  sudo apt install --yes python3-apt
  sudo apt install --yes ansible
fi

# (Optionally) allow only tagged tasks to be run:
tags="$1"

if [ -z "$tags" ]; then
  tags="common"
fi

if [[ -x $(which ansible) ]]; then
  echo "Ansible is available"
  (
    cd ~/.dotfiles
    ANSIBLE_CONFIG=ansible/ansible.cfg ansible-playbook -v -K -i ansible/hosts ansible/playbook.yml --tags "$tags"
  )
fi

source ~/.bashrc
