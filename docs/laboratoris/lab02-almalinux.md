# Lab 2 · AlmaLinux 10: SELinux, firewalld i OpenSCAP

| Camp | Valor |
| --- | --- |
| **Objectiu** | Bastionar AlmaLinux 10 amb Ansible i auditar-la amb el perfil **CIS Server Level 1** d'OpenSCAP |
| **Màquines** | `alma01` (AlmaLinux 10, 2 GB de RAM, 2 CPU) |
| **Eines** | Vagrant, Ansible (`ansible_local`), SELinux, firewalld, auditd, OpenSCAP, SCAP Security Guide |
| **Carpeta** | [`exemples/lab02-almalinux`](https://github.com/diegogonzalez48/Vagrant-Segur/tree/main/exemples/lab02-almalinux) |
| **Durada** | 2 h |

## 1. Crear la màquina

```bash
cd exemples/lab02-almalinux
vagrant up
```

La box és l'**oficial d'AlmaLinux** i es descarrega del seu catàleg. En arrencar, Vagrant:

1. Puja la carpeta `ansible/` a `/tmp/ansible` (no hi ha carpeta compartida).
2. Instal·la Ansible dins la màquina (`prepara-ansible.sh`).
3. Aplica el playbook `bastionat.yml`.

```ruby title="exemples/lab02-almalinux/Vagrantfile"
--8<-- "exemples/lab02-almalinux/Vagrantfile"
```

!!! tip "Ordinadors amb CPU antiga"
    AlmaLinux 10 necessita una CPU **x86-64-v3** (AVX2, aproximadament Intel Haswell / AMD Excavator o
    posteriors). Per a CPU més antigues hi ha la variant v2:
    `ALMA_BOX=almalinux/10-x86_64_v2 vagrant up` (a PowerShell: `$env:ALMA_BOX="almalinux/10-x86_64_v2"`).

## 2. El playbook de bastionatge

```yaml title="exemples/lab02-almalinux/ansible/bastionat.yml"
--8<-- "exemples/lab02-almalinux/ansible/bastionat.yml"
```

Torna'l a aplicar i fixa't en el resum final: si tot ja complia, `changed=0`. Això és la
**idempotència**.

```bash
vagrant provision --provision-with bastionat
```

## 3. SELinux a la pràctica

SELinux etiqueta cada fitxer i procés, i la política decideix què pot fer cada procés. Prova-ho:

```bash
vagrant ssh
getenforce                          # Enforcing
sudo dnf -y install nginx && sudo systemctl enable --now nginx
echo "hola" | sudo tee /srv/index.html
ls -Z /srv/index.html               # etiqueta var_t: Nginx no la pot servir
sudo sed -i 's#root\s*/usr/share/nginx/html;#root /srv;#' /etc/nginx/nginx.conf
sudo systemctl restart nginx
curl -s localhost | head -3         # 403 Forbidden
sudo ausearch -m avc -ts recent | tail -5      # la denegació de SELinux
sudo semanage fcontext -a -t httpd_sys_content_t "/srv(/.*)?"
sudo restorecon -Rv /srv
curl -s localhost                   # hola
```

!!! danger "La resposta no és `setenforce 0`"
    Desactivar SELinux "perquè no funciona" elimina una capa de defensa sencera. El que cal és etiquetar
    bé els fitxers (`semanage fcontext` + `restorecon`) o activar el booleà adequat (`setsebool -P`).

## 4. Auditoria CIS amb OpenSCAP

```bash
vagrant provision --provision-with openscap
```

```bash title="exemples/lab02-almalinux/provision/openscap.sh"
--8<-- "exemples/lab02-almalinux/provision/openscap.sh"
```

Copia l'informe a l'amfitrió i obre'l amb el navegador:

=== "Linux"

    ```bash
    vagrant ssh -c "sudo cat /root/informe-cis.html" > informe-cis.html
    ```

=== "Windows (PowerShell)"

    ```powershell
    vagrant ssh -c "sudo cat /root/informe-cis.html" | Out-File -Encoding utf8 informe-cis.html
    ```

L'informe mostra cada regla del perfil CIS amb el resultat (*pass*, *fail*, *notapplicable*), la
justificació i com corregir-la.

## Llista de comprovació

- [ ] `getenforce` retorna `Enforcing` i `firewall-cmd --list-services` només mostra `ssh`.
- [ ] La segona execució del playbook dona `changed=0`.
- [ ] He resolt l'exemple de Nginx amb `semanage`/`restorecon`, sense desactivar SELinux.
- [ ] Tinc l'informe d'OpenSCAP i n'he triat cinc regles fallades per corregir.
- [ ] Les he corregit **al playbook** i el nombre de regles superades ha pujat.

## Reptes

1. Afegeix al playbook les cinc correccions de l'informe i torna a passar OpenSCAP.
2. OpenSCAP pot generar un playbook de correcció:
   `oscap xccdf generate fix --fix-type ansible --profile <perfil> --result-id "" /root/resultats-cis.xml`.
   Revisa'l: aplicaries totes les tasques a cegues? Per què no?
3. Canvia la política criptogràfica a `FUTURE` (`update-crypto-policies --set FUTURE`) en una
   instantània i comprova si `vagrant ssh` continua funcionant. Explica el resultat.

## Autoavaluació

??? question "Per què el Vagrantfile instal·la Ansible amb un guió en lloc de deixar que ho faci `ansible_local`?"
    Per controlar d'on surt: `ansible-core` ve dels repositoris oficials d'AlmaLinux (AppStream) i la
    col·lecció `ansible.posix` és la que porta els mòduls `selinux`, `firewalld` i `sysctl`.

??? question "Què vol dir `changed=0` a la segona execució?"
    Que el sistema ja estava en l'estat descrit i Ansible no ha hagut de canviar res. És la prova que el
    playbook és idempotent.

??? question "OpenSCAP torna el codi 2. Ha fallat el guió?"
    No. `oscap` torna 2 quan alguna regla del perfil no es compleix. És el resultat esperat d'una
    auditoria en un sistema que encara no compleix tot el perfil.

??? question "Quina diferència hi ha entre `chcon` i `semanage fcontext` + `restorecon`?"
    `chcon` canvia l'etiqueta però es perd en un *relabel*. `semanage fcontext` desa la regla a la política
    i `restorecon` l'aplica: el canvi és permanent.
