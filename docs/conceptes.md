# 3 · Conceptes clau

Amb sis paraules entens tot Vagrant.

| Concepte | Què és | Exemple | Pregunta de seguretat |
| --- | --- | --- | --- |
| **Box** | Imatge base empaquetada (disc + metadades) | `bento/ubuntu-26.04`, `almalinux/10` | Qui l'ha feta? L'he verificada? |
| **Proveïdor** (*provider*) | L'hipervisor que crea la VM | `virtualbox`, `libvirt`, `hyperv`, `vmware_desktop`, `docker` | Està actualitzat? |
| **Aprovisionador** (*provisioner*) | Qui configura la VM per dins | `shell`, `file`, `ansible_local`, `ansible` | Hi ha secrets al codi? |
| **Comunicador** (*communicator*) | Com parla Vagrant amb la VM | `ssh` (Linux), `winrm` (Windows) | Va xifrat? Amb quines credencials? |
| **Carpeta sincronitzada** | Carpeta compartida entre amfitrió i VM | `/vagrant` | La necessito de debò? |
| **Xarxa** | Com es connecta la VM | NAT, port reenviat, privada, pont | Qui hi pot arribar? |

## El Vagrantfile és Ruby

```ruby
Vagrant.configure("2") do |config|   # "2" = versió del format de configuració
  config.vm.box = "almalinux/10"     # una assignació
  config.vm.provider "virtualbox" do |vb|
    vb.memory = 2048                 # un bloc per a cada proveïdor
  end
end
```

No cal saber Ruby, però sí recordar una cosa: **el Vagrantfile és un programa**. Pot llegir variables
d'entorn, fer bucles… i també esborrar fitxers o descarregar programari. Abans de fer `vagrant up` amb un
Vagrantfile que no és teu, **llegeix-lo**.

## Diverses màquines en un sol fitxer

Exemple: [`exemples/02-multimaquina`](https://github.com/diegogonzalez48/Vagrant-Segur/tree/main/exemples/02-multimaquina)

```ruby title="exemples/02-multimaquina/Vagrantfile"
--8<-- "exemples/02-multimaquina/Vagrantfile"
```

```bash
vagrant up                      # les dues
vagrant status                  # estat de cada una
vagrant ssh cli01 -c "ping -c 3 192.168.10.10"
vagrant destroy -f srv01        # només una
```

Amb `config.vm.define` cada màquina té nom propi. Tot el que és fora dels blocs `define` (la box, la
carpeta desactivada) s'aplica a totes.

## L'ordre de les coses en un `vagrant up`

```text
1. Llegeix el Vagrantfile (i el de la box, si no l'ignores)
2. Si la box no hi és: la descarrega i en comprova el resum (si n'hi ha)
3. Importa la box a VirtualBox (o en fa un clon enllaçat)
4. Configura el maquinari: memòria, CPU, adaptadors de xarxa
5. Arrenca i espera que el comunicador (SSH/WinRM) respongui
6. Substitueix la clau SSH insegura per una de nova (només Linux)
7. Configura el nom de la màquina i les xarxes privades
8. Munta les carpetes sincronitzades
9. Executa els aprovisionadors (només la primera vegada, si no dius el contrari)
```

## La clau "insegura" de Vagrant

Les boxes públiques porten una clau SSH coneguda per tothom (la *insecure key*, publicada al repositori
de Vagrant). Serveix perquè Vagrant pugui entrar la primera vegada. A continuació, Vagrant **genera un
parell de claus nou**, n'instal·la la pública a la VM i esborra la insegura. La privada nova queda a
`.vagrant/machines/<nom>/virtualbox/private_key`.

!!! danger "No ho desactivis"
    `config.ssh.insert_key = false` deixa la clau pública coneguda a la màquina. Qualsevol que hi arribi
    per xarxa hi podria entrar. Només té sentit mentre prepares una box.

## Autoavaluació

??? question "Una box de VirtualBox serveix per a libvirt?"
    No. Les boxes són específiques de cada proveïdor (el format del disc és diferent). Una mateixa box pot
    tenir versions per a diversos proveïdors amb el mateix nom.

??? question "Quin comunicador fa servir una màquina Windows?"
    `winrm` (Windows Remote Management). També pot fer servir `ssh` si la box té OpenSSH Server.

??? question "On és la clau privada per entrar a una màquina creada per Vagrant?"
    A `.vagrant/machines/<nom>/<proveïdor>/private_key`, dins la carpeta del projecte.
    `vagrant ssh-config` mostra el camí exacte i el port.

??? question "Què fa el `\"2\"` de `Vagrant.configure(\"2\")`?"
    Indica la versió del format de configuració. Totes les versions actuals de Vagrant fan servir la 2.
