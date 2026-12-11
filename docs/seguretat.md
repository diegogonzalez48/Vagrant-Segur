# 7 · Seguretat de Vagrant

Vagrant és una eina per fer laboratoris de seguretat, però també és **una superfície d'atac** en si
mateixa: executa codi a l'amfitrió, descarrega imatges de tercers i obre canals entre l'amfitrió i les
màquines. Aquesta pàgina recull el model d'amenaces i una llista de comprovació.

## Model d'amenaces

| Actiu | Amenaça | Com passa | Mesura |
| --- | --- | --- | --- |
| Amfitrió | Execució de codi | Un Vagrantfile o un connector maliciós (són Ruby) | Llegir el Vagrantfile abans de `up`; pocs connectors i oficials; `ignore_box_vagrantfile` |
| Amfitrió | Lectura/escriptura de fitxers | VM compromesa amb carpeta sincronitzada | `synced_folder ... disabled: true` o carpetes concretes en només lectura |
| Amfitrió | Fuga entre amfitrió i VM | Porta-retalls, arrossegar, VRDE, USB | Desactivar-los amb `vb.customize` |
| Amfitrió | Escapament de la VM | Vulnerabilitat de VirtualBox o de les Guest Additions | VirtualBox i Guest Additions actualitzats |
| VM | Box manipulada | Descàrrega d'una font no fiable o sense verificar | Fonts oficials, SHA-256, HTTPS, repositori propi |
| VM | Accés no autoritzat | `vagrant/vagrant`, clau insegura, port obert a l'aula | `insert_key` actiu, `host_ip: "127.0.0.1"`, no fer servir `public_network`, bloquejar contrasenya |
| VM | Credencials de Windows en clar | WinRM sense xifrar amb autenticació Basic | `winrm.transport = :negotiate`, xarxa aïllada, canviar la contrasenya |
| Dades | Secrets al repositori | Contrasenyes al Vagrantfile o als guions | Variables d'entorn, `.gitignore`, *secret scanning* |
| Dades | Secrets a les instantànies | `snapshot`/`suspend` guarden memòria i disc | Esborrar-les; no compartir-les |
| Xarxa | Atacs que surten del laboratori | Proves d'atac en una xarxa amb sortida | Xarxes internes (`virtualbox__intnet`) |

## Llista de comprovació per a qualsevol Vagrantfile

- [ ] He llegit el Vagrantfile (i sé d'on surt la box).
- [ ] La box ve d'una font oficial o del repositori del centre, i es verifica amb SHA-256.
- [ ] `config.vm.ignore_box_vagrantfile = true`.
- [ ] La carpeta sincronitzada està desactivada, o només comparteix el que cal (i en només lectura si es pot).
- [ ] Cada `forwarded_port` té `host_ip: "127.0.0.1"`.
- [ ] No hi ha `public_network`.
- [ ] Porta-retalls, arrossegar, àudio, USB i VRDE desactivats.
- [ ] No hi ha cap contrasenya ni clau al Vagrantfile ni als guions.
- [ ] `.vagrant/` i `*.box` són al `.gitignore`.
- [ ] Les proves d'atac es fan en xarxes internes.
- [ ] VirtualBox, Vagrant i les Guest Additions estan actualitzats.

## Carpetes sincronitzades: si de debò en necessites una

```ruby
# Només una subcarpeta, en només lectura (VirtualBox)
config.vm.synced_folder "./dades", "/srv/dades", mount_options: ["ro"]

# Còpia d'un sol sentit (amfitrió → VM) amb rsync: la VM no pot escriure a l'amfitrió
config.vm.synced_folder "./web", "/var/www/html", type: "rsync"
```

## Connectors (*plugins*)

```bash
vagrant plugin list          # quins tens
vagrant plugin uninstall X   # treu el que no facis servir
```

Cada connector és una gemma de Ruby amb accés total al teu usuari. Instal·la'n només de coneguts
(`vagrant-libvirt`, `vagrant-vmware-desktop`…) i revisa'n la procedència.

## Les Guest Additions

Les Guest Additions de VirtualBox milloren el rendiment i permeten carpetes compartides, però són
**programari que s'executa amb privilegis dins la VM i parla amb l'hipervisor**. En màquines que han de
rebre atacs, millor sense carpetes compartides ni porta-retalls. I mantén-les a la mateixa versió que
VirtualBox.

## Autoavaluació

??? question "Per què és perillós fer `vagrant up` amb un Vagrantfile descarregat d'un fòrum?"
    Perquè és codi Ruby que s'executa amb el teu usuari a l'amfitrió. Pot fer qualsevol cosa: llegir les
    teves claus SSH, instal·lar programari o esborrar fitxers. Cal llegir-lo abans.

??? question "Una VM del laboratori ha estat compromesa i tenia `/vagrant` muntat. Què pot haver passat?"
    L'atacant pot haver llegit i modificat els fitxers de la carpeta del projecte a l'amfitrió, inclosos
    els guions d'aprovisionament (que s'executaran la propera vegada) i, si la carpeta era més amunta,
    altres fitxers teus.

??? question "Què protegeix `winrm.transport = :negotiate` respecte de Basic?"
    Amb Basic sense HTTPS, la contrasenya viatja codificada en Base64 (que no és xifrat). Amb Negotiate
    (NTLM/Kerberos), la contrasenya no es transmet i el missatge va xifrat.
