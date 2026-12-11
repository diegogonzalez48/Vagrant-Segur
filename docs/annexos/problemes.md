# Annex G · Resolució de problemes

!!! tip "Primer pas sempre"
    `vagrant up --debug 2>&1 | tee depuracio.log` i busca la primera línia amb `ERROR`. A VirtualBox, el
    registre de cada VM és a *Màquina → Mostra el registre*.

| Símptoma | Causa probable | Solució |
| --- | --- | --- |
| `VT-x is disabled in the BIOS` / `AMD-V is disabled` | Virtualització desactivada a la UEFI | Activar Intel VT-x o AMD-V (SVM) a la UEFI |
| `VERR_VMX_IN_VMX_ROOT_MODE` (Linux) | KVM ocupa la virtualització; des del nucli 6.12 la reserva en carregar-se | `sudo modprobe -r kvm_intel kvm` (o `kvm_amd`) o el paràmetre de nucli `kvm.enable_virt_at_load=0`; o fes servir [libvirt](libvirt.md) |
| La VM va molt lenta i surt una tortuga verda (Windows) | VirtualBox funciona per sobre de Hyper-V | Vegeu la [instal·lació](../installacio.md); o fes servir el [proveïdor Hyper-V](hyperv.md) |
| `The provider 'virtualbox' ... is not supported by this version of Vagrant` | VirtualBox més nou que Vagrant | Actualitza Vagrant (la 2.4.9 admet VirtualBox 7.2) |
| `The IP address configured for the host-only network is not within the allowed ranges` | Rang host-only fora de 192.168.56.0/21 (Linux/macOS) | Fes servir 192.168.56.x, `virtualbox__intnet` o edita `/etc/vbox/networks.conf` |
| `Warning: Authentication failure. Retrying...` | La box no té la clau insegura o els permisos de `~/.ssh` són incorrectes | Revisa la box (`authorized_keys` 0600, `.ssh` 0700, propietari `vagrant`) |
| `Timed out while waiting for the machine to boot` | Arrencada lenta, xarxa NAT sense IP o Windows actualitzant-se | Augmenta `config.vm.boot_timeout`; mira la consola amb `vb.gui = true` |
| `The box 'X' could not be found or could not be accessed in the remote catalog` | La box era al registre de HashiCorp (tancat el 31/12/2026) | Fes servir el repositori del centre (`BOX_REPO`) o el catàleg del distribuïdor |
| `The box you're attempting to add has a name different from the name you requested` | `config.vm.box` no coincideix amb `name` del catàleg JSON | Fes-los coincidir |
| `vboxsf` no disponible en muntar `/vagrant` | La box no té les Guest Additions | Desactiva la carpeta compartida (ho fan tots els exemples) |
| Les ordres de Hyper-V fallen amb accés denegat | Consola sense privilegis | Obre PowerShell com a administrador |
| WinRM: `WinRM::WinRMAuthorizationError` | Credencials incorrectes o WinRM mal configurat a la box | Revisa `WIN_USER`/`WIN_PASS` i `prepara-box-windows.ps1` |
| Els mòduls de VirtualBox no es carreguen (Ubuntu amb Secure Boot) | Mòduls sense signar | Inscriu la clau MOK en reiniciar (*Enroll MOK*) |
| L'antivirus bloqueja la descàrrega de la box o de Kali | Kali conté eines ofensives | Descarrega-la al repositori del centre i afegeix l'excepció de manera controlada |
