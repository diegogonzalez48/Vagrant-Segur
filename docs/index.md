# Vagrant segur

Guia pràctica per aprendre **Vagrant** de zero, amb **VirtualBox**, pensant sempre en la **ciberseguretat**.
Tots els exemples fan servir sistemes amb suport llarg: **Ubuntu 26.04 LTS**, **AlmaLinux 10** i
**Windows Server 2025 / Windows 11**. CFGS ASIX, perfil professional en ciberseguretat. Curs 2026-27.

!!! info "Què és Vagrant, en una frase"
    Vagrant llegeix un fitxer de text, el **Vagrantfile**, i amb una sola ordre (`vagrant up`) crea les
    màquines virtuals que s'hi descriuen, les connecta en xarxa i les configura. Si l'esborres i el tornes
    a executar, obtens exactament el mateix laboratori. És **infraestructura com a codi** al teu ordinador.

```text
 Vagrantfile ─► vagrant up ─► VM a partir d'una box ─► xarxa ─► aprovisionament ─► laboratori
 (text a Git)                 (VirtualBox)                      (shell, Ansible…)
```

## Per què aprendre'l des de la seguretat

- **Laboratoris reproduïbles**: pots trencar una màquina, esborrar-la i tornar-la a tenir neta en minuts.
- **Bastionatge documentat**: cada mesura de seguretat queda escrita en un guió que es pot revisar i tornar a aplicar.
- **Xarxes aïllades**: atacant, víctima i tallafocs en xarxes internes que no arriben a l'aula.
- **Cadena de subministrament**: les boxes, els connectors i el mateix Vagrantfile són codi de tercers.
  Aprendre a desconfiar-ne és part de l'ofici.

## Ruta d'aprenentatge

| Pas | Pàgina | Què aprens | Temps |
| --- | --- | --- | --- |
| 0 | [Vagrant el 2026](context-2026.md) | Llicència, tancament del registre públic i què continua funcionant | 15 min |
| 1 | [Instal·lació segura](installacio.md) | VirtualBox 7.2 i Vagrant 2.4 verificant-ne la integritat | 30 min |
| 2 | [El primer Vagrantfile](primer-vagrantfile.md) | `init`, `up`, `ssh`, `halt`, `destroy` i l'anatomia del fitxer | 45 min |
| 3 | [Conceptes clau](conceptes.md) | Box, proveïdor, aprovisionador, comunicador, multimàquina | 30 min |
| 4 | [Xarxes i aïllament](xarxes.md) | NAT, ports, host-only, xarxa interna i pont: quan sí i quan no | 45 min |
| 5 | [Aprovisionament](aprovisionament.md) | Shell, fitxers, Ansible, PowerShell i secrets | 45 min |
| 6 | [Boxes](boxes.md) | D'on treure-les el 2026, verificar-les i fer-ne de pròpies | 1 h |
| 7 | [Seguretat de Vagrant](seguretat.md) | Model d'amenaces i llista de comprovació | 30 min |
| Lab 1 | [Bastionatge d'Ubuntu 26.04](laboratoris/lab01-ubuntu.md) | SSH, UFW, fail2ban, auditd, Lynis | 2 h |
| Lab 2 | [AlmaLinux 10](laboratoris/lab02-almalinux.md) | SELinux, firewalld, Ansible, OpenSCAP (CIS) | 2 h |
| Lab 3 | [Windows](laboratoris/lab03-windows.md) | WinRM, tallafocs, Defender, auditoria, LLMNR | 2 h |
| Lab 4 | [Xarxa segmentada](laboratoris/lab04-xarxa.md) | WAN/LAN/DMZ, nftables i proves amb Nmap | 3 h |

!!! tip "Com fer servir aquest web"
    - Cada pàgina acaba amb una **autoavaluació** (preguntes desplegables) i els laboratoris amb una
      **llista de comprovació**.
    - Tot el codi que veus és a la carpeta [`exemples/`](https://github.com/diegogonzalez48/Vagrant-Segur/tree/main/exemples)
      del repositori i és **el mateix fitxer**: el web l'inclou directament. Descarrega el repositori
      (botó *Code → Download ZIP* a GitHub o `git clone`) i treballa des de cada carpeta.
    - Els blocs amb pestanyes separen **Windows** i **Linux** quan les ordres canvien.

## Requisits de l'ordinador

| Recurs | Mínim | Recomanat | Per què |
| --- | --- | --- | --- |
| CPU | x86-64 amb VT-x/AMD-V activat a la UEFI | 4 nuclis | Sense virtualització per maquinari no arrenca cap VM |
| RAM | 8 GB | 16 GB | El Lab 4 aixeca 3–4 màquines; Windows en vol 4 GB |
| Disc | 40 GB lliures | SSD amb 80 GB | Cada box ocupa 1–6 GB, més els discos de les VM |
| Sistema amfitrió | Windows 11, Ubuntu 26.04 o AlmaLinux 10 | — | Els tres tenen instruccions a la [instal·lació](installacio.md) |

!!! warning "Compromís ètic"
    Les eines d'atac (Nmap, Kali Linux) només es fan servir contra les màquines del **teu** laboratori i
    dins de xarxes internes de VirtualBox. Escanejar la xarxa del centre o d'altres persones no està permès.

## Versions de referència (desembre de 2026)

| Programari | Versió | Notes |
| --- | --- | --- |
| Vagrant | 2.4.9 | Última estable; llicència BSL 1.1 (vegeu [Vagrant el 2026](context-2026.md)) |
| VirtualBox | 7.2.x | Vagrant 2.4.9 és la primera versió que admet la branca 7.2 |
| Ubuntu | 26.04 LTS | Suport estàndard fins al 2031 |
| AlmaLinux | 10.x | Compatible amb RHEL 10; suport fins al 2035 |
| Windows | Server 2025 i 11 | Imatges d'avaluació de Microsoft per al laboratori |

!!! note "Llicència i autoria"
    Material docent de Diego González (curs 2026-27), amb llicència [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/deed.ca). Les marques són dels seus propietaris.
