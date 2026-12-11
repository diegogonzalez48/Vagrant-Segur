# Annex A · libvirt/KVM

A Linux, l'hipervisor natiu és **KVM**, gestionat amb **libvirt**. Amb el connector `vagrant-libvirt`,
els mateixos Vagrantfiles funcionen sense VirtualBox, amb més rendiment i sense mòduls de nucli de
tercers (cosa que simplifica Secure Boot).

## Instal·lació

=== "Ubuntu 26.04"

    ```bash
    sudo apt install -y qemu-kvm libvirt-daemon-system libvirt-dev ebtables dnsmasq-base \
      libxslt-dev libxml2-dev zlib1g-dev ruby-dev build-essential
    sudo usermod -aG libvirt "$USER"      # tanca la sessió i torna a entrar
    vagrant plugin install vagrant-libvirt
    ```

=== "AlmaLinux 10"

    ```bash
    sudo dnf install -y qemu-kvm libvirt libvirt-devel gcc make ruby-devel
    sudo systemctl enable --now libvirtd
    sudo usermod -aG libvirt "$USER"
    vagrant plugin install vagrant-libvirt
    ```

!!! note "El grup `libvirt` dona molt poder"
    Pertànyer al grup `libvirt` permet crear màquines que muntin qualsevol disc de l'amfitrió: a efectes
    pràctics, és com ser root. Afegeix-hi només usuaris de confiança.

## Diferències al Vagrantfile

```ruby
Vagrant.configure("2") do |config|
  config.vm.box = "almalinux/10"                 # la box ha de tenir versió per a libvirt
  config.vm.box_server_url = "https://vagrant.almalinux.org"

  config.vm.provider "libvirt" do |lv|
    lv.memory = 2048
    lv.cpus   = 2
    lv.graphics_type = "none"                    # sense consola gràfica (menys superfície)
  end

  # Xarxa aïllada sense DHCP ni sortida (equivalent a una xarxa interna de VirtualBox)
  config.vm.network "private_network", ip: "192.168.10.10",
    libvirt__network_name: "lab-lan", libvirt__forward_mode: "none", libvirt__dhcp_enabled: false
end
```

| VirtualBox | libvirt |
| --- | --- |
| `vb.memory`, `vb.cpus` | `lv.memory`, `lv.cpus` |
| `virtualbox__intnet: "lan"` | `libvirt__network_name: "lan"`, `libvirt__forward_mode: "none"` |
| `vb.linked_clone = true` | Per defecte (els discos són *backing files* qcow2) |
| Carpeta compartida per vboxsf | NFS o virtiofs (o, millor, cap) |

```bash
vagrant up --provider=libvirt
# o per a tots els projectes:
export VAGRANT_DEFAULT_PROVIDER=libvirt
```

Les boxes d'AlmaLinux tenen versió per a libvirt. Per a les altres, comprova-ho al catàleg o genera-la
amb Packer (Bento té el constructor `qemu`).
