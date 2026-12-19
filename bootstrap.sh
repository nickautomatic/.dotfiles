#!/bin/bash

set -e

# Install mise (on first run):
if [[ ! -x $(which mise) ]]; then
  echo "Installing mise-en-place"
  curl https://mise.run | sh

  # Make sure there's a global config file:
  mkdir -p ~/.config/mise
  touch ~/.config/mise/config.toml

  # Symlink mise.toml:
  ln -sf ~/.dotfiles/mise.toml ~/.config/mise/mise.toml
fi

# Install all tools in mise.config.toml:
~/.local/bin/mise bootstrap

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
