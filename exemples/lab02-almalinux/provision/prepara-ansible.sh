#!/usr/bin/env bash
# Instal·la Ansible dins la màquina (AppStream d'AlmaLinux 10) i la col·lecció ansible.posix
# (mòduls selinux, firewalld i sysctl). Es pot tornar a executar sense problemes.
set -euo pipefail
dnf -y -q install ansible-core
if ! ansible-galaxy collection list ansible.posix 2>/dev/null | grep -q ansible.posix; then
  ansible-galaxy collection install ansible.posix
fi
ansible --version | head -1
