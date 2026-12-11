# 6 · Boxes: d'on surten i com fer-les

Una box és la **imatge base** de la màquina. Des de la seguretat és la peça més delicada: és un sistema
operatiu sencer fet per algú altre, i el que porti a dins (usuaris, claus, programari) ho heretes.

## Què hi ha dins d'una box

Una box és un fitxer `.box` (un `tar` comprimit) amb:

```text
metadata.json   → {"provider": "virtualbox", "architecture": "amd64"}
box.ovf         → descripció de la màquina per a VirtualBox
*.vmdk          → el disc
Vagrantfile     → configuració per defecte (codi Ruby!)
```

```bash
tar -tzf ubuntu-26.04.box     # mira'n el contingut abans de fer-la servir
```

Una box per a Vagrant segueix sempre les mateixes convencions: usuari `vagrant` amb contrasenya
`vagrant`, `sudo` sense contrasenya i la clau SSH insegura de Vagrant. **Són valors coneguts per tothom**:
per això una box mai no s'ha d'exposar a una xarxa real sense bastionar-la.

## D'on treure-les el 2026

| Sistema | Box | D'on surt | Fiabilitat |
| --- | --- | --- | --- |
| AlmaLinux 10 | `almalinux/10` (i `almalinux/10-x86_64_v2` per a CPU antigues) | Catàleg oficial `vagrant.almalinux.org` | Oficial (AlmaLinux Cloud SIG) |
| Ubuntu 26.04 | `bento/ubuntu-26.04` | Projecte Bento (Chef), plantilles Packer obertes | Comunitat reconeguda |
| Kali Linux | `kalilinux/rolling` | Equip de Kali | Oficial |
| Windows Server 2025 / 11 | — | **Cal fer-la** a partir de la ISO d'avaluació de Microsoft | La fas tu |

!!! danger "Abans del 31 de desembre de 2026"
    `bento/ubuntu-26.04` i `kalilinux/rolling` eren al registre de HashiCorp, que tanca el 31/12/2026.
    Si les vols fer servir, **descarrega-les ara** i desa-les al repositori del centre:

    ```bash
    vagrant box add bento/ubuntu-26.04 --provider virtualbox
    vagrant box add kalilinux/rolling  --provider virtualbox
    vagrant box list      # apunta'n la versió, p. ex. bento/ubuntu-26.04 (virtualbox, 202606.01.0, (amd64))
    # Torna a fer-ne un fitxer .box a partir de la box instal·lada:
    vagrant box repackage bento/ubuntu-26.04 virtualbox 202606.01.0
    ```

    `vagrant box repackage` deixa un fitxer `package.box` a la carpeta actual.

### AlmaLinux: el catàleg propi

AlmaLinux serveix totes les seves boxes des de `vagrant.almalinux.org`. N'hi ha prou amb dir a Vagrant
on és el catàleg:

```ruby
config.vm.box            = "almalinux/10"
config.vm.box_server_url = "https://vagrant.almalinux.org"
```

O per a tots els projectes, amb una variable d'entorn (`VAGRANT_SERVER_URL`). Comprova a la mateixa web
del catàleg l'adreça exacta i les versions disponibles.

## Verificar una box

| Comprovació | Com | Què demostra |
| --- | --- | --- |
| Resum SHA-256 a les metadades | Automàtic si el catàleg el porta (`checksum` al JSON) | Que la box no s'ha corromput ni canviat pel camí |
| Resum a mà amb `box_url` directe | `config.vm.box_download_checksum` + `_type = "sha256"` | El mateix, quan no hi ha catàleg |
| Origen | HTTPS cap al domini del projecte oficial | Que no te l'ha servida un tercer |
| Contingut | `tar -tzf`, revisar el `Vagrantfile` intern | Que no porta codi inesperat |
| Després d'arrencar | Usuaris, serveis actius, claus a `authorized_keys` | Que no hi ha portes del darrere |

```ruby
config.vm.box_url                 = "https://exemple.org/boxes/ubuntu-26.04.box"
config.vm.box_download_checksum   = "<sha256 publicat pel projecte>"
config.vm.box_download_checksum_type = "sha256"
```

!!! warning "Mai `box_download_insecure = true`"
    Aquesta opció desactiva la comprovació del certificat HTTPS. Qualsevol a la xarxa et podria servir
    una box manipulada.

## Fer una box pròpia

### Opció A · A mà (Linux), un cop l'any

1. A VirtualBox, crea una VM i instal·la **Ubuntu 26.04 Server** (o AlmaLinux 10) mínim, amb OpenSSH.
   Usuari `vagrant`, contrasenya `vagrant`. Disc dinàmic de 40 GB. Primer adaptador en **NAT**.
2. Copia a la VM el guió [`prepara-box-linux.sh`](https://github.com/diegogonzalez48/Vagrant-Segur/blob/main/exemples/boxes/prepara-box-linux.sh)
   i el fitxer `keys/vagrant.pub` del [repositori de Vagrant](https://github.com/hashicorp/vagrant/tree/main/keys), i executa'l:
   `sudo bash prepara-box-linux.sh`.
3. Apaga la VM i empaqueta-la des de l'amfitrió:

    ```bash
    vagrant package --base "NomDeLaVMaVirtualBox" --output ubuntu-26.04.box
    ```

??? example "Guió `prepara-box-linux.sh`"
    ```bash
    --8<-- "exemples/boxes/prepara-box-linux.sh"
    ```

### Opció B · Automàtica amb Bento i Packer (reproduïble)

[Bento](https://github.com/chef/bento) té plantilles de [Packer](https://developer.hashicorp.com/packer)
que instal·len el sistema des de la ISO sense intervenció i generen la box:

```bash
git clone https://github.com/chef/bento.git && cd bento
packer init -upgrade ./packer_templates
ls os_pkrvars/ubuntu/                       # busca el fitxer de la 26.04
packer build -only=virtualbox-iso.vm \
  -var-file=os_pkrvars/ubuntu/ubuntu-26.04-x86_64.pkrvars.hcl ./packer_templates
```

Al cap d'uns 20 minuts tens la box a `builds/`. Com que és desatès, pots regenerar-la cada vegada que surt
una versió puntual. Fer les boxes amb Packer és exactament el que fan les empreses per crear les seves
imatges base: és una bona pràctica de segon curs.

### Opció C · Windows Server 2025 i Windows 11

1. Descarrega la ISO d'avaluació del [Microsoft Evaluation Center](https://www.microsoft.com/en-us/evalcenter/)
   (Windows Server 2025: 180 dies; Windows 11 Enterprise: 90 dies).
2. Instal·la-la a VirtualBox (4 GB de RAM, 2 CPU, disc de 60 GB, adaptador NAT) i les **Guest Additions**.
3. Executa [`prepara-box-windows.ps1`](https://github.com/diegogonzalez48/Vagrant-Segur/blob/main/exemples/boxes/prepara-box-windows.ps1)
   com a administrador. Crea l'usuari `vagrant` i activa WinRM.
4. Apaga i empaqueta: `vagrant package --base "NomDeLaVM" --output windows-server-2025.box`.

Per automatitzar-ho, hi ha plantilles de Packer obertes per a Windows, per exemple
[gusztavvargadr/packer](https://github.com/gusztavvargadr/packer) o [rgl/windows-vagrant](https://github.com/rgl/windows-vagrant).

!!! note "Llicències de Windows"
    Les boxes fetes amb ISO d'avaluació són per al laboratori del centre i caduquen. No les publiquis en
    un repositori públic: el programari de Microsoft no es pot redistribuir lliurement.

??? example "Guió `prepara-box-windows.ps1`"
    ```powershell
    --8<-- "exemples/boxes/prepara-box-windows.ps1"
    ```

## El repositori de boxes del centre

Un servidor web qualsevol (o una carpeta compartida) amb dos fitxers per box:

```text
http://boxes.empresa.lab/
├── ubuntu-26.04.box          ← la box
├── ubuntu-26.04.json         ← catàleg: nom, versions, URL i SHA-256
├── almalinux-10.box
├── almalinux-10.json
├── windows-server-2025.box
└── windows-server-2025.json
```

El catàleg el genera [`genera-metadata.sh`](https://github.com/diegogonzalez48/Vagrant-Segur/blob/main/exemples/boxes/genera-metadata.sh):

```bash
./genera-metadata.sh ubuntu-26.04.box centre/ubuntu-26.04 2026.12.11 http://boxes.empresa.lab
```

Resultat (`ubuntu-26.04.json`):

```json
{
  "name": "centre/ubuntu-26.04",
  "description": "Box centre/ubuntu-26.04 del centre",
  "versions": [
    {
      "version": "2026.12.11",
      "providers": [
        {
          "name": "virtualbox",
          "url": "http://boxes.empresa.lab/ubuntu-26.04.box",
          "checksum_type": "sha256",
          "checksum": "9f2c…",
          "architecture": "amd64",
          "default_architecture": true
        }
      ]
    }
  ]
}
```

I al Vagrantfile (és el que fan tots els exemples quan defineixes `BOX_REPO`):

```ruby
config.vm.box     = "centre/ubuntu-26.04"                     # ha de coincidir amb "name" del JSON
config.vm.box_url = "http://boxes.empresa.lab/ubuntu-26.04.json"
```

Avantatges respecte de posar l'URL de la box directament:

- Vagrant **verifica el SHA-256** en descarregar-la.
- Les boxes tenen **versions**: quan publiques una versió nova al JSON, `vagrant box outdated` avisa
  l'alumnat i `vagrant box update` la descarrega.
- El servidor del centre estalvia que trenta ordinadors descarreguin el mateix d'Internet alhora.

!!! tip "HTTPS al servidor del centre"
    Amb `http://` dins d'una xarxa d'aula controlada, el SHA-256 del catàleg ja detecta una box alterada,
    però el catàleg mateix podria ser substituït. Amb HTTPS (per exemple, amb la CA interna del curs i
    `config.vm.box_download_ca_cert`) també queda protegit el catàleg.

## Autoavaluació

??? question "Per què `config.vm.box` ha de coincidir amb el camp `name` del catàleg?"
    Vagrant comprova que la box que descarrega és la que has demanat. Si els noms no coincideixen, ho
    considera un error (no deixa sobreescriure el nom d'una box amb metadades).

??? question "Quins valors coneguts per tothom porta qualsevol box de Vagrant?"
    L'usuari `vagrant` amb contrasenya `vagrant`, `sudo` sense contrasenya i la clau SSH insegura de
    Vagrant (que Vagrant substitueix al primer `up`).

??? question "Per què el guió de preparació esborra les claus de host SSH i el `machine-id`?"
    Perquè totes les màquines creades amb la box tindrien les mateixes claus i el mateix identificador.
    Amb claus de host iguals, un atacant que n'aconsegueixi una podria suplantar totes les altres.

??? question "Quina diferència hi ha entre l'opció A i la B?"
    L'A és manual: depèn de qui la fa i no queda documentada. La B és infraestructura com a codi: les
    plantilles diuen exactament com s'ha construït la box i qualsevol la pot reproduir.
