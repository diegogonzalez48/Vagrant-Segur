# 1 · Instal·lació segura

Instal·larem **VirtualBox 7.2** (l'hipervisor) i **Vagrant 2.4.9** (qui el governa). Des de la
seguretat, la regla és senzilla: **només des de la font oficial i verificant-ne la integritat**.

!!! danger "Abans de res: la virtualització per maquinari"
    Entra a la UEFI de l'ordinador i comprova que **Intel VT-x** o **AMD-V (SVM)** estan activats.
    Sense això, VirtualBox no pot arrencar màquines de 64 bits.

## Pas 1 · VirtualBox

=== "Windows 11"

    ```powershell
    # Des d'una consola de PowerShell (winget verifica la signatura del paquet)
    winget install --id Oracle.VirtualBox --exact
    ```

    O descarrega l'instal·lador de <https://www.virtualbox.org/wiki/Downloads> i comprova'n el resum
    SHA-256 amb el fitxer `SHA256SUMS` de la mateixa pàgina:

    ```powershell
    Get-FileHash .\VirtualBox-7.2.*-Win.exe -Algorithm SHA256
    ```

    !!! warning "Hyper-V, WSL2 i la integritat de memòria (VBS)"
        Si Windows té actius Hyper-V, WSL2 o la **integritat de memòria** (Seguretat de Windows →
        Seguretat del dispositiu → Aïllament del nucli), VirtualBox funciona *per sobre* de Hyper-V i va
        més lent (veuràs una tortuga verda a la finestra de la VM).

        **No desactivis aquestes proteccions a la lleugera**: protegeixen l'amfitrió. Accepta que vagi una
        mica més lent, o fes servir el proveïdor Hyper-V ([annex B](annexos/hyperv.md)). Desactivar-les
        és una decisió de seguretat que s'ha de prendre conscientment.

=== "Ubuntu 26.04"

    ```bash
    sudo apt update
    sudo apt install virtualbox      # paquet de multiverse, amb els mòduls DKMS
    ```

    Si l'ordinador té **Secure Boot**, l'instal·lador demana una contrasenya per inscriure una clau MOK:
    en reiniciar, accepta-la a la pantalla blava (*Enroll MOK*). Sense aquest pas, els mòduls de
    VirtualBox no es carreguen (és la mateixa protecció que impedeix carregar mòduls no signats).

    Per tenir sempre l'última 7.2, també pots fer servir el paquet `.deb` d'Oracle de la pàgina de
    descàrregues i verificar-lo amb `sha256sum -c`.

=== "AlmaLinux 10"

    A AlmaLinux, l'hipervisor natiu és KVM. La manera més neta de fer servir Vagrant és amb el proveïdor
    **libvirt** ([annex A](annexos/libvirt.md)). Si vols VirtualBox igualment, fes servir els paquets
    RPM d'Oracle per a EL de la pàgina de descàrregues, si n'hi ha per a la teva versió, i instal·la
    abans `kernel-devel` i `gcc` perquè es puguin compilar els mòduls.

Comprova-ho:

```bash
VBoxManage --version      # 7.2.x
```

## Pas 2 · Vagrant

=== "Windows 11"

    ```powershell
    winget install --id Hashicorp.Vagrant --exact
    ```

    Tanca i torna a obrir la consola perquè es carregui el `PATH`, i reinicia si l'instal·lador ho demana.

=== "Ubuntu 26.04"

    Repositori oficial de HashiCorp, amb la clau de signatura limitada a aquest repositori (`signed-by`):

    ```bash
    wget -O- https://apt.releases.hashicorp.com/gpg | \
      sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
    gpg --no-default-keyring --keyring /usr/share/keyrings/hashicorp-archive-keyring.gpg --fingerprint
    echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | \
      sudo tee /etc/apt/sources.list.d/hashicorp.list
    sudo apt update && sudo apt install vagrant
    ```

    Si `apt update` dona error 404 per a `resolute` (26.04), canvia `$(lsb_release -cs)` per `noble`:
    els paquets de Vagrant són binaris autònoms i funcionen igual.

=== "AlmaLinux 10"

    ```bash
    sudo dnf install -y dnf-plugins-core
    sudo dnf config-manager --add-repo https://rpm.releases.hashicorp.com/RHEL/hashicorp.repo
    sudo dnf install -y vagrant
    ```

### Verificar la descàrrega a mà (opcional, però és ofici)

Si descarregues Vagrant de <https://releases.hashicorp.com/vagrant/>, HashiCorp hi publica un fitxer
`SHA256SUMS` i la seva signatura `SHA256SUMS.sig`:

```bash
VER=2.4.9
wget https://releases.hashicorp.com/vagrant/$VER/vagrant_${VER}_SHA256SUMS{,.sig}
wget -qO- https://www.hashicorp.com/.well-known/pgp-key.txt | gpg --import
gpg --verify vagrant_${VER}_SHA256SUMS.sig vagrant_${VER}_SHA256SUMS   # ha de dir "Good signature"
sha256sum --ignore-missing -c vagrant_${VER}_SHA256SUMS                  # ha de dir "OK"
```

La **signatura** demostra que el fitxer de resums és de HashiCorp; el **resum** demostra que el paquet
no s'ha modificat. Calen totes dues coses.

Comprova-ho:

```bash
vagrant --version         # Vagrant 2.4.9
vagrant plugin list       # millor que estigui buit: cada connector és codi Ruby que s'executa a l'amfitrió
```

## Pas 3 · Repositori de boxes del centre (si n'hi ha)

Si el professorat ha preparat un repositori de boxes, defineix la variable `BOX_REPO` i tots els
exemples d'aquesta guia el faran servir automàticament:

=== "Windows (PowerShell)"

    ```powershell
    [Environment]::SetEnvironmentVariable("BOX_REPO", "http://boxes.empresa.lab", "User")
    # o una carpeta compartida: file:///Z:/boxes
    ```

=== "Linux"

    ```bash
    echo 'export BOX_REPO=http://boxes.empresa.lab' >> ~/.bashrc
    ```

Si no la defineixes, els exemples intenten fer servir les boxes públiques.

## Autoavaluació

??? question "Per què no n'hi ha prou amb comprovar el SHA-256 d'un fitxer descarregat de la mateixa web?"
    Si algú ha manipulat la web, pot canviar alhora el paquet i el fitxer de resums. La **signatura GPG**
    del fitxer de resums lliga el resultat a la clau de HashiCorp, que has obtingut per un altre camí i
    pots comprovar per l'empremta.

??? question "Què vol dir `signed-by` a la línia del repositori APT?"
    Que la clau de HashiCorp només serveix per validar paquets d'**aquest** repositori. Si la poséssim al
    clauer global, HashiCorp podria signar paquets que substituïssin els d'Ubuntu.

??? question "Tinc la integritat de memòria activada a Windows i VirtualBox va lent. La desactivo?"
    No sense pensar-ho. La integritat de memòria protegeix el nucli de Windows. És preferible acceptar el
    rendiment, fer servir Hyper-V com a proveïdor o tenir un ordinador de laboratori dedicat.
