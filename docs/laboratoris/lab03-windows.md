# Lab 3 · Windows Server 2025 i Windows 11

| Camp | Valor |
| --- | --- |
| **Objectiu** | Gestionar Windows amb Vagrant per WinRM i aplicar-hi un bastionatge bàsic amb PowerShell |
| **Màquines** | `win01` (Windows Server 2025 o Windows 11, 4 GB de RAM, 2 CPU) |
| **Eines** | Vagrant, WinRM, PowerShell, tallafocs de Windows, Microsoft Defender, `auditpol` |
| **Carpeta** | [`exemples/lab03-windows`](https://github.com/diegogonzalez48/Vagrant-Segur/tree/main/exemples/lab03-windows) |
| **Durada** | 2 h (més la preparació de la box, si no la tens) |

!!! warning "Abans de començar: la box"
    No hi ha boxes oficials de Windows. Cal la box del centre (`centre/windows-server-2025` o
    `centre/windows-11`) o fer-la seguint l'[opció C de la pàgina Boxes](../boxes.md#opcio-c-windows-server-2025-i-windows-11).
    Per defecte, el Vagrantfile la busca a la carpeta `exemples/boxes/` (fitxers `windows-server-2025.box`
    i `windows-server-2025.json` generat amb `genera-metadata.sh`) o al repositori indicat a `BOX_REPO`.
    Per a una box en una carpeta local, l'URL base del catàleg és la mateixa carpeta (a Windows, executa el
    guió amb Git Bash o WSL):

    ```bash
    cd exemples/boxes
    ./genera-metadata.sh windows-server-2025.box centre/windows-server-2025 2026.12.11 \
      "file:///C:/Users/alumne/Vagrant-Segur/exemples/boxes"
    ```

## 1. Arrencar la màquina

```bash
cd exemples/lab03-windows
vagrant up                          # Windows Server 2025
# WIN_BOX=windows-11 vagrant up     # Windows 11 (PowerShell: $env:WIN_BOX="windows-11")
```

```ruby title="exemples/lab03-windows/Vagrantfile"
--8<-- "exemples/lab03-windows/Vagrantfile"
```

| Opció | Per què |
| --- | --- |
| `config.vm.guest = :windows` | Vagrant fa servir les ordres de Windows per al nom de màquina i la xarxa |
| `config.vm.communicator = "winrm"` | Windows no té SSH per defecte; WinRM és la seva gestió remota |
| `winrm.transport = :negotiate` | La contrasenya no viatja en clar (Basic la codificaria en Base64) |
| `ENV.fetch("WIN_PASS", ...)` | La contrasenya es pot canviar sense tocar el fitxer |
| `boot_timeout = 900` | La primera arrencada de Windows és lenta |

Prova la connexió:

```bash
vagrant winrm -c "hostname; Get-ComputerInfo -Property OsName,OsVersion"
vagrant rdp          # obre l'escriptori remot (cal un client RDP a l'amfitrió)
```

## 2. Aplicar el bastionatge

```bash
vagrant snapshot save net
vagrant provision --provision-with bastionat
```

```powershell title="exemples/lab03-windows/provision/bastionat.ps1"
--8<-- "exemples/lab03-windows/provision/bastionat.ps1"
```

!!! note "Per què les subcategories d'auditoria van per GUID"
    `auditpol /set /subcategory:"Logon"` només funciona en un Windows en anglès; en castellà la
    subcategoria es diu *Inicio de sesión*. El **GUID** és el mateix en tots els idiomes. El mateix passa
    amb el grup d'administradors: per això els guions el busquen pel SID `S-1-5-32-544`.

## 3. Comprovar

```bash
vagrant provision --provision-with comprova
```

```powershell title="exemples/lab03-windows/provision/comprova.ps1"
--8<-- "exemples/lab03-windows/provision/comprova.ps1"
```

## 4. Veure l'auditoria en acció

Dins la màquina (RDP o `vagrant winrm`):

```powershell
# Inicis de sessió fallats (4625) dels darrers 10 minuts
Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4625; StartTime=(Get-Date).AddMinutes(-10)} |
  Select-Object TimeCreated, @{n='Usuari';e={$_.Properties[5].Value}} -First 5

# Processos creats (4688) amb la línia d'ordres
Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4688} -MaxEvents 5 |
  Select-Object TimeCreated, @{n='Ordre';e={$_.Properties[8].Value}}
```

Prova-ho: intenta tres vegades entrar per RDP amb una contrasenya incorrecta i busca els 4625.

## Llista de comprovació

- [ ] `vagrant winrm -c hostname` respon `win01`.
- [ ] `comprova.ps1` dona totes les comprovacions en `[OK]`.
- [ ] Veig els esdeveniments 4625 dels meus intents fallats i els 4688 amb la línia d'ordres.
- [ ] He canviat la contrasenya de l'usuari `vagrant` i he arrencat amb `WIN_PASS`.
- [ ] He documentat cada mesura al registre de bastionatge, amb la referència a la línia base de Microsoft o al CIS.

## Reptes

1. Canvia la contrasenya de `vagrant` dins la VM i fes servir `WIN_PASS` a l'amfitrió per continuar
   gestionant-la. Per què és important en una box compartida per tota la classe?
2. Instal·la el **Microsoft Security Compliance Toolkit** i compara la configuració amb la línia base de
   seguretat de Windows Server 2025 amb *Policy Analyzer*.
3. Activa **OpenSSH Server** a Windows i canvia el comunicador a `ssh` (`config.vm.communicator = "ssh"`).
   Quins avantatges i inconvenients té respecte de WinRM?
4. Configura WinRM per HTTPS (port 5986) amb un certificat de la CA interna i `winrm.transport = :ssl`.

## Autoavaluació

??? question "Per què el guió torna a activar la regla de WinRM després de posar el tallafocs en bloqueig?"
    Bloquejar l'entrada per defecte no desactiva les regles permeses, però ens n'assegurem: si la regla de
    WinRM quedés desactivada, Vagrant perdria la connexió amb la màquina.

??? question "Què és LLMNR i per què es desactiva?"
    És un protocol de resolució de noms per difusió a la xarxa local. Un atacant de la mateixa xarxa pot
    respondre-hi fent-se passar pel servidor buscat i capturar credencials (enverinament amb eines com
    Responder). En un domini amb DNS no fa falta.

??? question "Per què no es pot publicar la box de Windows en un repositori públic?"
    Perquè conté programari de Microsoft amb llicència d'avaluació, que no es pot redistribuir. A més,
    porta credencials conegudes (`vagrant/vagrant`).

??? question "Què aporta l'esdeveniment 4688 amb la línia d'ordres activada?"
    Permet veure exactament quina ordre s'ha executat (per exemple, un `powershell -enc ...`), que és clau
    per detectar atacs i per a l'anàlisi forense.
