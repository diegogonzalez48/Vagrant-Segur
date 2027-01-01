# Vagrant segur

**🌐 Web: <https://diegogonzalez48.github.io/Vagrant-Segur/>**

Guia pràctica per aprendre **Vagrant** amb **VirtualBox** des de la ciberseguretat, amb sistemes de
suport llarg: **Ubuntu 26.04 LTS**, **AlmaLinux 10** i **Windows Server 2025 / Windows 11**. CFGS ASIX,
perfil professional en ciberseguretat (material de suport per a 0374, 0378, C037 i C038).

| Part | Contingut |
| --- | --- |
| [Comença aquí](docs/context-2026.md) | Estat de Vagrant el 2026, instal·lació segura, primer Vagrantfile, conceptes |
| [Aprèn a fons](docs/xarxes.md) | Xarxes i aïllament, aprovisionament, boxes, seguretat de Vagrant |
| [Lab 1](docs/laboratoris/lab01-ubuntu.md) | Bastionatge d'Ubuntu 26.04 (SSH, UFW, fail2ban, auditd, Lynis) |
| [Lab 2](docs/laboratoris/lab02-almalinux.md) | AlmaLinux 10: SELinux, firewalld, Ansible i OpenSCAP (CIS) |
| [Lab 3](docs/laboratoris/lab03-windows.md) | Windows Server 2025 / 11: WinRM, tallafocs, Defender, auditoria |
| [Lab 4](docs/laboratoris/lab04-xarxa.md) | Xarxa WAN/LAN/DMZ amb nftables i proves des de Kali |
| [Annexos](docs/annexos/libvirt.md) | libvirt, Hyper-V, VMware, Docker, alternatives, xuleta, problemes |

## Exemples

Tots els Vagrantfiles i guions són a [`exemples/`](exemples/). El web els inclou directament
(`pymdownx.snippets`), de manera que el codi del web i el del repositori són sempre el mateix.

```bash
git clone https://github.com/diegogonzalez48/Vagrant-Segur.git
cd Vagrant-Segur/exemples/lab01-ubuntu
vagrant up
```

Si el centre té un repositori de boxes propi, defineix `BOX_REPO` (per exemple,
`http://boxes.empresa.lab` o `file:///Z:/boxes`) i els exemples el fan servir automàticament.

| Carpeta | Què és |
| --- | --- |
| `01-primera-vm` | Una Ubuntu 26.04 amb els ajustos de seguretat bàsics |
| `02-multimaquina` | Dues màquines en una xarxa interna aïllada |
| `lab01-ubuntu` … `lab04-xarxa` | Laboratoris |
| `boxes` | Guions per preparar boxes pròpies (Linux i Windows) i generar el catàleg amb SHA-256 |

## Web

El web es genera amb [Zensical](https://zensical.org/) (successor de Material for MkDocs, que llegeix el
mateix `mkdocs.yml`) i es publica a GitHub Pages automàticament amb cada `push` a `main`.

Per activar-ho la primera vegada: **Settings → Pages → Build and deployment → Source: GitHub Actions**.

## Treballar en local

```bash
python3 -m venv .venv && . .venv/bin/activate
pip install --require-hashes -r requirements.txt
zensical serve          # http://127.0.0.1:8000
```

Les pàgines són fitxers Markdown a `docs/`; el menú es defineix a `mkdocs.yml`.

## Manteniment

El web és estàtic: el risc és a la cadena de construcció (Python, Zensical i les actions), no al servidor.
Aquest repositori comparteix la plantilla de manteniment amb MP07, MP08, MP14, C037, C038, 0374, 0371 i 0378.

| Component | Versió fixada | Fi de suport |
| --- | --- | --- |
| Zensical (generador) | 0.1.8 (beta, MIT) | sense data; manté `mkdocs.yml` |
| Python (CI) | 3.14 | 31/10/2030 |
| Runner de GitHub Actions | `ubuntu-26.04` | 29/05/2031 |
| Actions (checkout, setup-python, pages) | fixades per SHA | Node 24: 30/04/2028 |

**Contingut que caduca** (revisar cada setembre): versions de Vagrant i VirtualBox, d'on surten les boxes
(el registre de HashiCorp tanca el 31/12/2026), possible canvi de llicència de Vagrant 2.4.0 a MPL a
finals de 2027.

**Automàtic**

- Dependabot obre cada dilluns una PR agrupada si hi ha versions noves (amb 7 dies d'espera).
- El workflow *Auditoria de seguretat* passa `pip-audit` (PyPI i OSV) a cada *push*, PR i l'1 de cada mes, i revisa els enllaços externs.
- Cal tenir actives les alertes de Dependabot i el *secret scanning* amb *push protection* a *Settings → Advanced Security*.

**Revisions manuals**: cada setembre, fusionar les PR pendents i revisar aquesta taula; abans de l'octubre de
2030, passar a Python 3.15; abans del maig de 2031, canviar el runner a la següent LTS d'Ubuntu.

### Actualitzar les dependències a mà

```bash
pip install pip-tools
pip-compile --generate-hashes --strip-extras --allow-unsafe -o requirements.txt requirements.in
pip-compile --generate-hashes --strip-extras --allow-unsafe -o .github/audit/requirements.txt .github/audit/requirements.in
```

Els dibuixos són a `docs/assets/images/` i es generen amb `python3 eines/dibuixos/genera.py` (només biblioteca estàndard). No es retoquen a mà.

Contingut: [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/deed.ca).
