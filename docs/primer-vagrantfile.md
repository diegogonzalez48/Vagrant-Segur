# 2 · El primer Vagrantfile

Crearem una Ubuntu 26.04 LTS, hi entrarem per SSH i veurem tot el cicle de vida d'una màquina.

## Opció ràpida: `vagrant init`

```bash
mkdir prova && cd prova
vagrant init --minimal bento/ubuntu-26.04   # crea un Vagrantfile de 3 línies
vagrant up                                  # descarrega la box (només la 1a vegada) i arrenca la VM
vagrant ssh                                 # ja hi ets dins: vagrant@vagrant:~$
```

El fitxer que ha creat és tan curt com això:

```ruby
Vagrant.configure("2") do |config|
  config.vm.box = "bento/ubuntu-26.04"
end
```

Funciona, però no és **segur per defecte**: comparteix la carpeta del projecte amb la màquina, deixa el
porta-retalls de VirtualBox disponible i carrega el Vagrantfile que porta la box. Fem-ne un de millor.

## El Vagrantfile de l'exemple 01, línia a línia

Carpeta: [`exemples/01-primera-vm`](https://github.com/diegogonzalez48/Vagrant-Segur/tree/main/exemples/01-primera-vm)

```ruby title="exemples/01-primera-vm/Vagrantfile"
--8<-- "exemples/01-primera-vm/Vagrantfile"
```

| Bloc | Què fa | Per què importa en seguretat |
| --- | --- | --- |
| `BOX_REPO` | Tria la box del centre o la pública | Controles d'on surt la imatge base |
| `ignore_box_vagrantfile = true` | No carrega el Vagrantfile que hi ha dins la box | Aquell fitxer és **codi Ruby** que s'executaria al teu ordinador |
| `synced_folder ... disabled: true` | No comparteix la carpeta del projecte | Si la VM es compromet, no pot llegir ni escriure fitxers de l'amfitrió |
| `forwarded_port ... host_ip: "127.0.0.1"` | El port 8080 només s'obre per al teu ordinador | Sense `host_ip`, qualsevol de l'aula podria arribar al servei |
| `vb.customize` | Desactiva porta-retalls, arrossegar, àudio, USB i VRDE | Menys canals entre amfitrió i convidat = menys superfície d'atac |
| `provision "shell"` | Actualitza el sistema i instal·la Nginx | La configuració queda escrita i es pot repetir |

Prova-ho:

```bash
cd exemples/01-primera-vm
vagrant up
```

Obre <http://127.0.0.1:8080> al navegador: hi veuràs *Hola des de ubu01*.

## El cicle de vida

| Ordre | Què fa | Estat després (`vagrant status`) |
| --- | --- | --- |
| `vagrant up` | Crea (si cal), arrenca i aprovisiona la 1a vegada | `running` |
| `vagrant ssh` | Obre una sessió SSH amb la clau que ha generat Vagrant | `running` |
| `vagrant reload` | Reinicia aplicant els canvis del Vagrantfile (xarxa, memòria…) | `running` |
| `vagrant provision` | Torna a executar l'aprovisionament sense reiniciar | `running` |
| `vagrant suspend` / `resume` | Desa l'estat de la memòria al disc i el recupera | `saved` / `running` |
| `vagrant halt` | Apaga la màquina de manera ordenada | `poweroff` |
| `vagrant destroy -f` | Esborra la màquina (la box es conserva per a la propera vegada) | `not created` |
| `vagrant snapshot save net` | Fa una instantània anomenada *net* | — |
| `vagrant snapshot restore net` | Torna a la instantània | — |

!!! tip "El flux de treball d'un laboratori de seguretat"
    1. `vagrant up` → màquina neta.
    2. `vagrant snapshot save net` → punt de retorn.
    3. Proves, atacs, errors… (`vagrant ssh`).
    4. `vagrant snapshot restore net` → tornem a començar en segons.
    5. En acabar: `vagrant destroy -f`. El laboratori sencer és al Vagrantfile, no a la VM.

!!! warning "Les instantànies també guarden secrets"
    Una instantània o un estat `suspend` conté la memòria i el disc de la màquina: contrasenyes, claus i
    galetes de sessió. Tracta-les com a dades sensibles i esborra-les quan no les necessitis
    (`vagrant snapshot delete net`).

## On és cada cosa

| Element | On | Comentari |
| --- | --- | --- |
| Vagrantfile | Carpeta del projecte | Es versiona amb Git |
| `.vagrant/` | Carpeta del projecte | Estat de la màquina i **la clau privada SSH**: no s'ha de pujar mai a Git |
| Boxes descarregades | `~/.vagrant.d/boxes` (Windows: `%USERPROFILE%\.vagrant.d\boxes`) | `vagrant box list`, `vagrant box remove` |
| Discos de les VM | Carpeta de màquines de VirtualBox | Els gestiona VirtualBox |

Afegeix sempre això al `.gitignore` del projecte:

```text
.vagrant/
*.box
```

## Autoavaluació

??? question "Faig `vagrant destroy` i després `vagrant up`. Torna a descarregar la box?"
    No. La box queda guardada a `~/.vagrant.d/boxes`. Només es descarrega la primera vegada o quan en
    surt una versió nova i la demanes amb `vagrant box update`.

??? question "Per què `.vagrant/` no s'ha de pujar al repositori?"
    Conté l'identificador de la màquina a VirtualBox i la **clau privada** que Vagrant ha generat per
    entrar-hi per SSH. És estat local i secret.

??? question "He canviat la memòria al Vagrantfile i no passa res. Per què?"
    La configuració del maquinari s'aplica en crear o arrencar la màquina. Cal `vagrant reload`.

??? question "Quina diferència hi ha entre `vagrant halt` i `vagrant suspend`?"
    `halt` apaga el sistema (com prémer *Apaga*). `suspend` congela la memòria al disc i en reprendre
    continua exactament on era, amb tot el que hi havia en memòria.
