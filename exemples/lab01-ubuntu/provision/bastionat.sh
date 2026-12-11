#!/usr/bin/env bash
# Laboratori 1 · Mesures de bastionatge per a Ubuntu 26.04 LTS.
# Cada bloc correspon a una fila del registre de bastionatge (mesura, amenaça, comprovació).
# S'executa com a root (Vagrant fa servir sudo) i es pot tornar a executar sense trencar res.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

echo "== 1. Actualitzacions de seguretat automàtiques =="
apt-get update -q
apt-get -y -q install unattended-upgrades apt-listchanges
cat > /etc/apt/apt.conf.d/20auto-upgrades <<'EOF'
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
EOF

echo "== 2. SSH: només claus, sense root i amb menys superfície =="
# sshd fa servir el PRIMER valor que troba: per això el fitxer comença per 01-
# (passa davant de fitxers com 50-cloud-init.conf, que poden activar les contrasenyes).
cat > /etc/ssh/sshd_config.d/01-bastionat.conf <<'EOF'
PermitRootLogin no
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitEmptyPasswords no
MaxAuthTries 3
LoginGraceTime 30
X11Forwarding no
AllowAgentForwarding no
ClientAliveInterval 300
ClientAliveCountMax 2
EOF
sshd -t   # valida la configuració ABANS de reiniciar: si falla, el guió s'atura aquí
systemctl restart ssh

echo "== 3. Contrasenya de l'usuari vagrant bloquejada (s'entra amb clau) =="
passwd -l vagrant

echo "== 4. Tallafocs amb UFW: tot tancat d'entrada menys SSH =="
apt-get -y -q install ufw
ufw default deny incoming
ufw default allow outgoing
ufw allow 22/tcp comment 'SSH (Vagrant i administració)'
ufw logging on
ufw --force enable

echo "== 5. fail2ban contra força bruta a SSH =="
apt-get -y -q install fail2ban
cat > /etc/fail2ban/jail.d/sshd.local <<'EOF'
[sshd]
enabled  = true
backend  = systemd
maxretry = 5
findtime = 10m
bantime  = 30m
EOF
systemctl enable --now fail2ban
systemctl restart fail2ban

echo "== 6. auditd: registre de canvis en fitxers crítics =="
apt-get -y -q install auditd
cat > /etc/audit/rules.d/50-lab.rules <<'EOF'
-w /etc/passwd -p wa -k identitat
-w /etc/shadow -p wa -k identitat
-w /etc/group -p wa -k identitat
-w /etc/sudoers -p wa -k sudo
-w /etc/sudoers.d/ -p wa -k sudo
-w /etc/ssh/sshd_config -p wa -k ssh
-w /etc/ssh/sshd_config.d/ -p wa -k ssh
EOF
systemctl enable --now auditd
augenrules --load

echo "== 7. Paràmetres del nucli (sysctl) =="
cat > /etc/sysctl.d/60-bastionat.conf <<'EOF'
net.ipv4.conf.all.accept_redirects = 0
net.ipv4.conf.default.accept_redirects = 0
net.ipv4.conf.all.send_redirects = 0
net.ipv4.conf.all.accept_source_route = 0
net.ipv4.conf.all.log_martians = 1
net.ipv4.tcp_syncookies = 1
net.ipv6.conf.all.accept_redirects = 0
kernel.kptr_restrict = 2
kernel.dmesg_restrict = 1
fs.suid_dumpable = 0
EOF
sysctl --system > /dev/null

echo "== 8. Serveis que no calen =="
for servei in avahi-daemon.service cups.service; do
  if systemctl list-unit-files "$servei" > /dev/null 2>&1; then
    systemctl disable --now "$servei" || true
  fi
done

echo "Bastionatge aplicat. Ara: vagrant provision --provision-with comprova"
