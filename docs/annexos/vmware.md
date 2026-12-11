# Annex C · VMware Workstation

**VMware Workstation Pro** és gratuït per a qualsevol ús des del novembre de 2024 (cal un compte de
Broadcom per descarregar-lo). Per fer-lo servir amb Vagrant calen dues peces:

1. El servei **Vagrant VMware Utility** (instal·lador de HashiCorp).
2. El connector `vagrant-vmware-desktop`:

```bash
vagrant plugin install vagrant-vmware-desktop
```

```ruby
config.vm.provider "vmware_desktop" do |v|
  v.vmx["memsize"]  = "2048"
  v.vmx["numvcpus"] = "2"
  v.gui = false
  # Seguretat: sense porta-retalls ni arrossegar entre amfitrió i convidat
  v.vmx["isolation.tools.copy.disable"]  = "TRUE"
  v.vmx["isolation.tools.paste.disable"] = "TRUE"
  v.vmx["isolation.tools.dnd.disable"]   = "TRUE"
end
```

```bash
vagrant up --provider=vmware_desktop
```

Les boxes han de tenir proveïdor `vmware_desktop` (AlmaLinux en publica). Les xarxes privades fan
servir les xarxes *VMnet* de Workstation: per a un laboratori aïllat, crea una VMnet de tipus
*host-only* sense DHCP o un segment LAN.
