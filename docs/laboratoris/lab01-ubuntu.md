# Lab 1 · Bastionatge d'Ubuntu 26.04 LTS

| Camp | Valor |
| --- | --- |
| **Objectiu** | Mesurar la seguretat d'una Ubuntu 26.04 recent instal·lada, aplicar-hi mesures de bastionatge amb un guió i demostrar la millora |
| **Màquines** | `ubu01` (Ubuntu 26.04, 1 GB de RAM) |
| **Eines** | Vagrant, Bash, OpenSSH, UFW, fail2ban, auditd, sysctl, Lynis |
| **Carpeta** | [`exemples/lab01-ubuntu`](https://github.com/diegogonzalez48/Vagrant-Segur/tree/main/exemples/lab01-ubuntu) |
| **Durada** | 2 h |

## Fases

```text
 vagrant up ──► línia de base (Lynis) ──► bastionat.sh ──► comprova.sh ──► informe abans/després
```

## 1. Crear la màquina i fer la línia de base

```bash
cd exemples/lab01-ubuntu
vagrant up
```

En acabar, veuràs l'índex de bastionatge inicial de Lynis (*Hardening index*). Apunta'l.

```ruby title="exemples/lab01-ubuntu/Vagrantfile"
--8<-- "exemples/lab01-ubuntu/Vagrantfile"
```

Fes una instantània abans de tocar res:

```bash
vagrant snapshot save net
```

## 2. Aplicar el bastionatge

```bash
vagrant provision --provision-with bastionat
```

```bash title="exemples/lab01-ubuntu/provision/bastionat.sh"
--8<-- "exemples/lab01-ubuntu/provision/bastionat.sh"
```

!!! note "Per què el fitxer de SSH es diu `01-bastionat.conf`"
    A `sshd_config`, **el primer valor que es llegeix és el que val**, i els fitxers de
    `sshd_config.d/` es llegeixen per ordre alfabètic. Si el nostre es digués `99-bastionat.conf`, un
    `50-cloud-init.conf` amb `PasswordAuthentication yes` el guanyaria. Ho comproves amb `sshd -T`, que
    mostra la configuració **efectiva**.

## 3. Comprovar i tornar a auditar

```bash
vagrant provision --provision-with comprova
```

```bash title="exemples/lab01-ubuntu/provision/comprova.sh"
--8<-- "exemples/lab01-ubuntu/provision/comprova.sh"
```

Copia l'informe de Lynis a l'amfitrió per adjuntar-lo a la documentació:

=== "Linux"

    ```bash
    vagrant ssh -c "sudo cat /root/lynis-despres.txt" > lynis-despres.txt
    ```

=== "Windows (PowerShell)"

    ```powershell
    vagrant ssh -c "sudo cat /root/lynis-despres.txt" | Out-File -Encoding utf8 lynis-despres.txt
    ```

## 4. Prova que les mesures funcionen

Des de l'amfitrió, intenta entrar amb contrasenya (la xarxa host-only és 192.168.56.0/24):

```bash
ssh -o PubkeyAuthentication=no vagrant@192.168.56.22
# vagrant@192.168.56.22: Permission denied (publickey).   ← correcte
```

Dins la màquina (`vagrant ssh`), mira què registra auditd quan algú toca un fitxer vigilat:

```bash
sudo touch /etc/passwd
sudo ausearch -k identitat -ts recent
```

## Registre de bastionatge

Documenta cada mesura amb aquest format (és el mateix que es fa servir a C037):

| Mesura | Amenaça | Referència | Canvi | Comprovació | Reversió |
| --- | --- | --- | --- | --- | --- |
| SSH només amb clau | Força bruta i robatori de contrasenyes | CIS Ubuntu 5.1.x | `01-bastionat.conf` | `sshd -T | grep passwordauthentication` | Esborrar el fitxer i reiniciar ssh |
| UFW entrada denegada | Serveis exposats per error | CIS Ubuntu 4.x | `ufw default deny incoming` | `ufw status verbose` | `ufw disable` |
| … | | | | | |

## Llista de comprovació

- [ ] He apuntat l'índex de Lynis abans i després.
- [ ] `comprova.sh` dona totes les comprovacions en `[OK]`.
- [ ] Des de l'amfitrió, l'accés per contrasenya és rebutjat.
- [ ] `ausearch -k identitat` mostra el meu `touch /etc/passwd`.
- [ ] He omplert el registre de bastionatge amb totes les mesures.
- [ ] He restaurat la instantània `net` i he tornat a aplicar el bastionatge: el resultat és idèntic.

## Reptes

1. Llegeix les recomanacions de Lynis (`/root/lynis-despres.txt`, apartat *Suggestions*) i afegeix-ne
   tres al guió. Torna a mesurar.
2. Converteix `bastionat.sh` en un playbook d'Ansible (pots partir del [Lab 2](lab02-almalinux.md)).
3. Afegeix una regla d'auditd per vigilar l'execució de `sudo` (`-w /usr/bin/sudo -p x -k ordres_sudo`).
4. Comprova què passa si poses `ufw limit 22/tcp` i després fas `vagrant provision` diverses vegades
   seguides. Explica-ho.

## Autoavaluació

??? question "Per què el guió fa `sshd -t` abans de reiniciar el servei?"
    Perquè si la configuració té un error, el servei no arrencaria i perdries l'accés a la màquina
    (també Vagrant). `sshd -t` valida la sintaxi; amb `set -e`, el guió s'atura abans de fer mal.

??? question "Si bloquejo la contrasenya de `vagrant`, com hi entra Vagrant?"
    Amb la clau privada que va generar al primer `up` (`.vagrant/machines/default/virtualbox/private_key`).
    Bloquejar la contrasenya no afecta l'autenticació per clau.

??? question "Què passaria amb `ufw limit 22/tcp`?"
    UFW bloqueja una IP que obre més de 6 connexions en 30 segons. Vagrant obre diverses connexions SSH
    seguides en aprovisionar i es pot quedar fora. És un bon exemple de mesura que cal provar abans de
    desplegar-la.

??? question "Lynis diu que l'índex ha pujat de 62 a 78. Vol dir que la màquina és segura?"
    No. Vol dir que compleix més controls d'una llista concreta. La seguretat depèn del context (quins
    serveis ofereix, a qui, amb quines dades). L'índex és una mesura de progrés, no un certificat.
