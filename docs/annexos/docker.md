# Annex D · Docker com a proveïdor

Vagrant pot crear **contenidors** en lloc de màquines virtuals amb el proveïdor `docker` (inclòs). És útil
quan no hi ha virtualització disponible (per exemple, dins d'una VM sense virtualització niuada o en
integració contínua).

```ruby
Vagrant.configure("2") do |config|
  config.vm.provider "docker" do |d|
    d.image = "nginx:stable"                     # imatge oficial; millor amb digest (@sha256:...)
    d.ports = ["127.0.0.1:8080:80"]              # només per a l'amfitrió, com host_ip
    d.create_args = ["--read-only", "--cap-drop=ALL", "--cap-add=NET_BIND_SERVICE",
                     "--cap-add=CHOWN", "--cap-add=SETUID", "--cap-add=SETGID",
                     "--security-opt=no-new-privileges", "--tmpfs=/var/cache/nginx", "--tmpfs=/run"]
  end
  config.vm.synced_folder ".", "/vagrant", disabled: true
end
```

```bash
vagrant up --provider=docker
```

## Màquina virtual o contenidor?

| | Màquina virtual (VirtualBox, libvirt) | Contenidor (Docker) |
| --- | --- | --- |
| Aïllament | Nucli propi: frontera forta | Comparteix el nucli de l'amfitrió |
| Sistema convidat | Qualsevol (Windows, Linux, BSD) | Linux (el de l'amfitrió) |
| Arrencada | Minuts | Segons |
| Bastionatge del sistema (SSH, SELinux, auditd) | Sí | No té sentit |
| Laboratoris d'atac | Recomanat | Només per a aplicacions (DVWA, Juice Shop…) |

Per a laboratoris de **bastionatge de sistemes**, fes servir màquines virtuals. Els contenidors són per a
aplicacions.

!!! danger "Accés al sòcol de Docker"
    Qui pot parlar amb el dimoni de Docker (`/var/run/docker.sock`, grup `docker`) pot ser root a
    l'amfitrió. No hi afegeixis usuaris que no en necessitin.
