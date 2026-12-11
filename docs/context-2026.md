# Vagrant el 2026: estat i futur

Abans de començar, val la pena saber en quina situació és l'eina, perquè afecta d'on traurem les boxes i
com muntarem el laboratori.

## Tres canvis que cal conèixer

### 1. Ja no és programari lliure (des de l'agost de 2023)

HashiCorp va canviar la llicència de Vagrant de **MIT** a **Business Source License 1.1 (BSL)**. La BSL
permet fer servir Vagrant gratuïtament, també a l'escola i a l'empresa; el que prohibeix és oferir un
producte que competeixi comercialment amb HashiCorp. Per a ús docent **no hi ha cap problema legal**.

Conseqüències pràctiques:

- Debian, Fedora i openSUSE **no empaqueten** les versions noves: cal instal·lar Vagrant des de
  HashiCorp (paquets oficials o el seu repositori).
- Canonical **no publica boxes d'Ubuntu** des de la 24.04 LTS.
- Cada versió BSL passa a MPL 2.0 (lliure) quatre anys després de publicar-se. Vagrant 2.4.0 (novembre
  de 2023) hauria de tornar a ser lliure a finals de 2027.

### 2. El registre públic de boxes tanca el 31 de desembre de 2026

El servei on es publicaven les boxes (Vagrant Cloud, després **HCP Vagrant**) es tanca per fases:

| Data | Què passa |
| --- | --- |
| 1/10/2026 | Ja no es poden publicar boxes ni versions noves |
| 2/11/2026 | Fi del suport |
| **31/12/2026** | **Fi del servei**: `vagrant box add usuari/box` deixa de funcionar si la box només era allà |

El que **no** canvia: el programa `vagrant` continua disponible, les boxes que ja tens descarregades
continuen funcionant i pots descarregar boxes de qualsevol altre lloc (un servidor web, una carpeta
compartida, un USB).

### 3. Cada distribució resol les boxes a la seva manera

| Sistema | On és la box el 2026 | Què fem en aquesta guia |
| --- | --- | --- |
| **AlmaLinux 10** | Catàleg propi: `vagrant.almalinux.org` (totes les versions, també les noves) | Box oficial, amb `box_server_url` |
| **Ubuntu 26.04** | `bento/ubuntu-26.04` (projecte Bento de Chef) era al registre de HashiCorp | Descarregar-la ara o generar-la amb Bento/Packer i allotjar-la al centre |
| **Windows Server 2025 / 11** | No hi ha boxes oficials de Microsoft | Fer-la al centre a partir de la ISO d'avaluació |
| **Kali Linux** | `kalilinux/rolling` era al registre de HashiCorp | Descarregar-la ara i allotjar-la al centre |

Tot això es tracta amb detall a la pàgina [Boxes](boxes.md).

## Llavors, val la pena aprendre Vagrant?

**Sí, amb els ulls oberts.** Vagrant continua sent la manera més senzilla de descriure en un fitxer un
laboratori de diverses màquines sobre VirtualBox, sobretot en ordinadors amb Windows. I el que aprens
és transferible:

| El que aprens amb Vagrant | On ho tornaràs a fer servir |
| --- | --- |
| Descriure màquines en un fitxer de text versionat | Terraform/OpenTofu, Proxmox, núvol |
| Aprovisionar amb guions i Ansible | Qualsevol servidor real |
| Construir imatges base (boxes) | Packer, imatges "daurades" d'empresa |
| Xarxes aïllades per a proves | Laboratoris de pentesting i SOC |
| Desconfiar del codi de tercers | Cadena de subministrament de programari |

!!! tip "La regla d'or d'aquesta guia"
    La lògica de configuració (bastionatge, serveis) viu en **guions Bash/PowerShell i playbooks
    d'Ansible**, no en trucs propis de Vagrant. Si demà canvies Vagrant per una altra eina, no perds res.
    Les alternatives es comparen a l'[annex E](annexos/alternatives.md).

## Autoavaluació

??? question "Puc fer servir Vagrant a classe sense pagar llicències?"
    Sí. La BSL només restringeix oferir un servei que competeixi amb HashiCorp. Fer-lo servir per
    aprendre o per treballar és gratuït.

??? question "Què passa l'1 de gener de 2027 amb un Vagrantfile que diu `config.vm.box = \"bento/ubuntu-26.04\"`?"
    Si la box ja és a l'ordinador (`vagrant box list`), funciona igual. Si no hi és, Vagrant intentarà
    descarregar-la del registre de HashiCorp, que ja no existirà, i fallarà. Per això cal un
    **repositori de boxes propi** o el catàleg del distribuïdor.

??? question "Per què Ubuntu no té box oficial i AlmaLinux sí?"
    Canonical va deixar de publicar boxes arran del canvi de llicència. AlmaLinux les continua generant i,
    davant del tancament del registre, n'ha muntat un catàleg propi.
