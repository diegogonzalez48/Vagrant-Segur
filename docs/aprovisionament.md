# 5 · Aprovisionament

L'aprovisionament és el que converteix una box genèrica en *la teva* màquina: paquets, configuració,
bastionatge. Quan està ben fet, documenta exactament què s'ha canviat i es pot tornar a aplicar.

## Quan s'executa

| Situació | S'aprovisiona? |
| --- | --- |
| Primer `vagrant up` (màquina nova) | Sí |
| `vagrant up` d'una màquina que ja existeix | No |
| `vagrant provision` | Sí, tots |
| `vagrant provision --provision-with nom` | Només el que es diu `nom` |
| `vagrant up --provision` / `vagrant reload --provision` | Sí |
| Aprovisionador amb `run: "always"` | A cada `up` i `reload` |
| Aprovisionador amb `run: "never"` | Només si el demanes amb `--provision-with` |

Els laboratoris fan servir `run: "never"` per separar les fases: **línia de base → bastionatge →
comprovació**, com en una auditoria real.

## Shell (Linux) i PowerShell (Windows)

```ruby
# En línia: per a coses curtes
config.vm.provision "shell", inline: "apt-get update && apt-get -y install nginx"

# Des d'un fitxer: Vagrant el puja a la VM i l'executa com a root (privileged: true per defecte)
config.vm.provision "bastionat", type: "shell", path: "provision/bastionat.sh"

# Amb arguments
config.vm.provision "rutes", type: "shell", path: "provision/rutes.sh",
  args: ["192.168.10.1", "172.16.0.0/24"], run: "always"

# A Windows, el mateix aprovisionador executa PowerShell
config.vm.provision "shell", path: "provision/bastionat.ps1", privileged: true
```

Bones pràctiques dels guions:

- Comença els guions Bash amb `set -euo pipefail`: si una ordre falla, s'atura i ho veus.
- Fes-los **idempotents**: executar-los dues vegades ha de deixar el mateix resultat (escriure fitxers
  sencers amb `cat > fitxer <<'EOF'` en lloc d'afegir línies amb `>>`).
- **Valida abans d'aplicar**: `sshd -t`, `nginx -t`, `nft -c -f`, `visudo -c`. Un error de sintaxi a SSH
  et pot deixar fora de la màquina.

## Pujar fitxers sense carpeta compartida

Com que els exemples desactiven `/vagrant`, els fitxers es pugen amb el provisionador `file`:

```ruby
config.vm.provision "file", source: "ansible", destination: "/tmp/ansible"   # també carpetes
```

## Ansible

| Aprovisionador | On s'executa Ansible | Quan triar-lo |
| --- | --- | --- |
| `ansible_local` | Dins la VM | L'amfitrió és Windows (Ansible no hi funciona de manera nativa) |
| `ansible` | A l'amfitrió | L'amfitrió és Linux i vols gestionar diverses VM des d'un sol inventari |

Exemple del [Lab 2](laboratoris/lab02-almalinux.md):

```ruby
config.vm.provision "bastionat", type: "ansible_local" do |ansible|
  ansible.install           = false
  ansible.provisioning_path = "/tmp/ansible"
  ansible.playbook          = "bastionat.yml"
  ansible.become            = true
end
```

Ansible és **declaratiu i idempotent**: descrius l'estat final ("SELinux en mode *enforcing*") i només
canvia el que no hi correspon. Per això és la millor manera de documentar un bastionatge.

## Disparadors (*triggers*)

Executen ordres a l'amfitrió abans o després d'una acció. Útils per avisar o per desar evidències:

```ruby
config.trigger.before :destroy do |t|
  t.info = "Desant els registres de la màquina abans d'esborrar-la…"
  t.run_remote = { inline: "journalctl --no-pager -n 500 > /tmp/registres.txt || true" }
end
```

## Secrets: on NO posar-los

!!! danger "Mai contrasenyes al Vagrantfile ni als guions del repositori"
    Tot el que és al repositori ho veu qualsevol que el pugui llegir (i queda a l'historial de Git per
    sempre). Fes servir variables d'entorn i un fitxer local exclòs de Git.

```ruby
# Vagrantfile: llegeix el secret de l'entorn i el passa a l'aprovisionador
config.vm.provision "shell", path: "provision/bd.sh",
  env: { "BD_PASS" => ENV.fetch("BD_PASS") { abort "Defineix BD_PASS abans de fer vagrant up" } }
```

```bash
# A l'amfitrió, només per a aquesta sessió
read -rs BD_PASS && export BD_PASS
vagrant up
```

| Opció | Valoració |
| --- | --- |
| Contrasenya escrita al Vagrantfile | Inacceptable |
| Fitxer `.env` local amb `.gitignore` | Acceptable al laboratori |
| Variable d'entorn de la sessió | Bé |
| Gestor de secrets (Vault, `pass`, gestor del sistema) | Ideal en entorns reals |

Recorda també que la sortida dels aprovisionadors apareix a la consola: no hi imprimeixis secrets.
L'opció `config.vagrant.sensitive = ["text1", "text2"]` fa que Vagrant els amagui als missatges.

## Autoavaluació

??? question "He modificat `bastionat.sh`. Com l'aplico sense recrear la màquina?"
    `vagrant provision --provision-with bastionat`.

??? question "Per què escriure `cat > fitxer` en lloc de `echo ... >> fitxer`?"
    Amb `>>`, cada execució afegeix la línia una altra vegada: el guió no és idempotent i el fitxer creix
    amb duplicats. Amb `>` el fitxer queda sempre igual.

??? question "Amfitrió Windows: `ansible` o `ansible_local`?"
    `ansible_local`: Ansible s'executa dins la VM Linux. A Windows, Ansible només funciona dins de WSL.

??? question "Un company ha posat la contrasenya de la base de dades al Vagrantfile i l'ha pujat a GitHub. N'hi ha prou amb esborrar-la i fer un altre commit?"
    No. Continua a l'historial. Cal **canviar la contrasenya** (es considera compromesa) i, si es vol,
    reescriure l'historial. El *secret scanning* de GitHub ajuda a detectar-ho.
