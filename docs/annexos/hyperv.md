# Annex B · Hyper-V

Si l'amfitrió és Windows 11 Pro/Education/Enterprise i ja tens Hyper-V actiu (per WSL2 o per la
seguretat basada en virtualització), Vagrant el pot fer servir directament: el proveïdor `hyperv` ve
inclòs amb Vagrant.

## Activar-lo

```powershell
# PowerShell com a administrador, i reinicia
Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V -All
```

Les ordres de Vagrant amb Hyper-V s'han d'executar **en una consola d'administrador** (o amb un usuari del
grup *Administradors de Hyper-V*).

## Diferències importants

| Tema | VirtualBox | Hyper-V |
| --- | --- | --- |
| IP fixa amb `private_network` | Sí | **No**: Vagrant no configura la xarxa; tria un commutador virtual |
| Xarxa aïllada | `virtualbox__intnet` | Commutador virtual **intern** o **privat** creat abans amb `New-VMSwitch` |
| Box | Proveïdor `virtualbox` | Proveïdor `hyperv` (AlmaLinux en té) |
| Carpetes compartides | vboxsf | SMB (demana credencials de l'amfitrió: millor desactivar-les) |

```powershell
# Commutador privat: només connecta màquines entre elles (equivalent a una xarxa interna)
New-VMSwitch -Name "lab-lan" -SwitchType Private
```

```ruby
Vagrant.configure("2") do |config|
  config.vm.box = "almalinux/10"
  config.vm.box_server_url = "https://vagrant.almalinux.org"
  config.vm.synced_folder ".", "/vagrant", disabled: true
  config.vm.network "public_network", bridge: "Default Switch"   # NAT de Hyper-V per a la gestió
  config.vm.provider "hyperv" do |h|
    h.vmname = "alma01"
    h.memory = 2048
    h.cpus   = 2
    h.linked_clone = true
  end
end
```

!!! note "`public_network` a Hyper-V no vol dir pont"
    Amb Hyper-V, `public_network` només serveix per triar el commutador. El **Default Switch** fa NAT i
    no exposa la màquina a l'aula; un commutador **extern**, en canvi, sí.

**Avantatge de seguretat**: Hyper-V conviu amb la integritat de memòria (HVCI) i Credential Guard de
Windows sense penalitzar el rendiment.
