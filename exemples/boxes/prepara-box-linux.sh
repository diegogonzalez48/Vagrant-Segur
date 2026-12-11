#!/usr/bin/env bash
# Prepara una màquina Linux instal·lada a mà perquè es pugui empaquetar com a box de Vagrant.
# Funciona amb Ubuntu 26.04 i AlmaLinux 10. S'executa DINS la màquina, com a root:
#   sudo bash prepara-box-linux.sh
# Després, a l'amfitrió:
#   vagrant package --base "NomDeLaVM" --output ubuntu-26.04.box
set -euo pipefail

[ "$(id -u)" -eq 0 ] || { echo "Executa'l com a root (sudo)."; exit 1; }
. /etc/os-release
echo "Sistema: $PRETTY_NAME"

# 1. Usuari vagrant (si l'instal·lador no l'ha creat).
id vagrant > /dev/null 2>&1 || useradd -m -s /bin/bash vagrant

# 2. sudo sense contrasenya per a vagrant (Vagrant el fa servir per aprovisionar).
case "$ID" in
  ubuntu|debian) apt-get update -q && apt-get -y -q install sudo openssh-server ;;
  almalinux|rhel|rocky) dnf -y -q install sudo openssh-server ;;
esac
echo 'vagrant ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/vagrant
chmod 0440 /etc/sudoers.d/vagrant
visudo -cf /etc/sudoers.d/vagrant

# 3. Clau pública "insegura" de Vagrant. És pública a propòsit: Vagrant la substitueix per una
#    de nova a la primera arrencada (config.ssh.insert_key, activat per defecte).
#    Copia el fitxer keys/vagrant.pub del repositori de Vagrant al costat d'aquest guió.
DIR=$(cd "$(dirname "$0")" && pwd)
[ -f "$DIR/vagrant.pub" ] || { echo "Falta $DIR/vagrant.pub (https://github.com/hashicorp/vagrant/tree/main/keys)"; exit 1; }
install -d -m 0700 -o vagrant -g vagrant /home/vagrant/.ssh
install -m 0600 -o vagrant -g vagrant "$DIR/vagrant.pub" /home/vagrant/.ssh/authorized_keys

# 4. SSH actiu i sense esperar el DNS invers (arrencades més ràpides).
echo "UseDNS no" > /etc/ssh/sshd_config.d/10-vagrant.conf
systemctl enable sshd 2>/dev/null || systemctl enable ssh

# 5. Neteja: res de l'instal·lador, cap clau de host ni historial dins la box.
case "$ID" in
  ubuntu|debian) apt-get -y -q autoremove && apt-get clean ;;
  almalinux|rhel|rocky) dnf clean all ;;
esac
# Cada màquina ha de tenir les seves claus de host SSH. AlmaLinux les regenera sola (sshd-keygen);
# a Ubuntu hi afegim un servei que les crea a la primera arrencada si no n'hi ha.
if [ "$ID" = ubuntu ] || [ "$ID" = debian ]; then
  cat > /etc/systemd/system/genera-claus-ssh.service <<'EOF'
[Unit]
Description=Genera les claus de host SSH si no n'hi ha
Before=ssh.service
ConditionPathExists=!/etc/ssh/ssh_host_ed25519_key

[Service]
Type=oneshot
ExecStart=/usr/bin/ssh-keygen -A

[Install]
WantedBy=multi-user.target
EOF
  systemctl enable genera-claus-ssh.service
fi
rm -f /etc/ssh/ssh_host_*
truncate -s 0 /etc/machine-id       # cada màquina tindrà el seu identificador
rm -rf /tmp/* /var/tmp/* /root/.bash_history /home/vagrant/.bash_history
journalctl --rotate > /dev/null 2>&1 && journalctl --vacuum-time=1s > /dev/null 2>&1 || true

# 6. Omple l'espai lliure de zeros perquè la box comprimida ocupi menys.
dd if=/dev/zero of=/ZERO bs=1M status=none || true
rm -f /ZERO
sync
echo "Llest. Apaga la màquina (poweroff) i empaqueta-la des de l'amfitrió amb 'vagrant package'."
