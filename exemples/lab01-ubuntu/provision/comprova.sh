#!/usr/bin/env bash
# Laboratori 1 · Comprovació de les mesures i nova auditoria amb Lynis.
set -uo pipefail

ok=0; ko=0
comprova() {
  local descripcio="$1"; shift
  if "$@" > /dev/null 2>&1; then
    echo "[OK] $descripcio"; ok=$((ok + 1))
  else
    echo "[KO] $descripcio"; ko=$((ko + 1))
  fi
}

# sshd -T mostra la configuració EFECTIVA (després de llegir tots els fitxers).
comprova "SSH: PermitRootLogin no"          bash -c "sshd -T | grep -qx 'permitrootlogin no'"
comprova "SSH: PasswordAuthentication no"   bash -c "sshd -T | grep -qx 'passwordauthentication no'"
comprova "SSH: MaxAuthTries 3"              bash -c "sshd -T | grep -qx 'maxauthtries 3'"
comprova "Usuari vagrant amb contrasenya bloquejada" bash -c "passwd -S vagrant | awk '{print \$2}' | grep -qx L"
comprova "UFW actiu"                        bash -c "ufw status | grep -q 'Status: active'"
comprova "fail2ban vigila sshd"             bash -c "fail2ban-client status sshd"
comprova "auditd actiu"                     systemctl is-active auditd
comprova "Regles d'auditoria carregades"    bash -c "auditctl -l | grep -q identitat"
comprova "No s'accepten redireccions ICMP"  bash -c "[ \"\$(sysctl -n net.ipv4.conf.all.accept_redirects)\" = 0 ]"
comprova "Actualitzacions automàtiques"     bash -c "grep -q 'Unattended-Upgrade \"1\"' /etc/apt/apt.conf.d/20auto-upgrades"
comprova "AppArmor actiu"                   bash -c "aa-status --enabled"

echo
echo "Resultat: $ok correctes, $ko incorrectes"

lynis audit system --quick --no-colors > /root/lynis-despres.txt 2>&1 || true
echo
echo "Índex de bastionatge de Lynis (abans → després):"
grep -i "hardening index" /root/lynis-abans.txt  2>/dev/null || echo "  (no hi ha auditoria inicial)"
grep -i "hardening index" /root/lynis-despres.txt 2>/dev/null || true
