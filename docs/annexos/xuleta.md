# Annex F · Xuleta d'ordres

## Màquines

| Ordre | Què fa |
| --- | --- |
| `vagrant init --minimal BOX` | Crea un Vagrantfile mínim |
| `vagrant validate` | Comprova que el Vagrantfile és correcte |
| `vagrant up [nom]` | Crea i arrenca (totes o una) |
| `vagrant up --provider=libvirt` | Tria el proveïdor |
| `vagrant status` / `vagrant global-status --prune` | Estat d'aquest projecte / de tots |
| `vagrant ssh [nom]` | Entra per SSH |
| `vagrant ssh nom -c "ordre"` | Executa una ordre i surt |
| `vagrant ssh-config` | Mostra port, usuari i clau (per fer servir `ssh` o `scp` directament) |
| `vagrant winrm -c "ordre"` | Executa PowerShell en una màquina Windows |
| `vagrant rdp` | Escriptori remot a Windows |
| `vagrant reload [--provision]` | Reinicia aplicant canvis |
| `vagrant provision [--provision-with nom]` | Torna a aprovisionar |
| `vagrant halt` / `vagrant suspend` / `vagrant resume` | Atura / suspèn / reprèn |
| `vagrant destroy -f [nom]` | Esborra |
| `vagrant port [nom]` | Ports reenviats |
| `vagrant upload origen destí [nom]` | Puja un fitxer a la màquina |

## Instantànies

| Ordre | Què fa |
| --- | --- |
| `vagrant snapshot save nom` | Desa una instantània |
| `vagrant snapshot list` | Llista |
| `vagrant snapshot restore nom` | Restaura |
| `vagrant snapshot delete nom` | Esborra |

## Boxes

| Ordre | Què fa |
| --- | --- |
| `vagrant box list` | Boxes descarregades |
| `vagrant box add NOM [--provider P]` | Descarrega una box |
| `vagrant box add NOM URL.box` | Afegeix una box des d'un fitxer o URL |
| `vagrant box outdated [--global]` | Hi ha versions noves? |
| `vagrant box update` | Actualitza la box del projecte |
| `vagrant box prune` | Esborra versions antigues |
| `vagrant box remove NOM` | Esborra una box |
| `vagrant box repackage NOM PROVEÏDOR VERSIÓ` | Torna a generar el `.box` d'una box instal·lada |
| `vagrant package --base VM --output fitxer.box` | Crea una box a partir d'una VM de VirtualBox |

## Connectors

| Ordre | Què fa |
| --- | --- |
| `vagrant plugin list` | Connectors instal·lats |
| `vagrant plugin install NOM` | Instal·la |
| `vagrant plugin uninstall NOM` | Desinstal·la |

## Variables d'entorn útils

| Variable | Per a què |
| --- | --- |
| `VAGRANT_DEFAULT_PROVIDER` | Proveïdor per defecte (`virtualbox`, `libvirt`, `hyperv`…) |
| `VAGRANT_SERVER_URL` | Catàleg de boxes per defecte (en lloc del de HashiCorp) |
| `VAGRANT_HOME` | On es guarden les boxes (per defecte `~/.vagrant.d`) |
| `VAGRANT_LOG=info` | Més detall per depurar |
| `BOX_REPO` | (D'aquesta guia) repositori de boxes del centre |
