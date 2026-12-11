# Annex E · Alternatives a Vagrant

No hi ha cap substitut lliure que faci *exactament* el mateix que Vagrant (un fitxer declaratiu, molts
proveïdors i Windows, Linux i macOS com a amfitrions). El fork amb llicència MIT que es va crear el 2023
(Viagrunts) no va prosperar. Aquestes eines cobreixen part del que fa:

| Eina | Llicència | Amfitrió | Fitxer declaratiu | Fort en… | Limitació |
| --- | --- | --- | --- | --- | --- |
| **Incus** | Apache 2.0 | Linux | Perfils YAML + cloud-init | VM i contenidors de sistema, imatges a `images:` | No funciona en amfitrions Windows |
| **libvirt + `virt-install`** | LGPL/GPL | Linux | Guions + cloud-init | Estàndard de la indústria, lleuger | Més manual |
| **Lima** | Apache 2.0 | macOS, Linux | YAML | VM Linux per a desenvolupament | No per a Windows; poc multimàquina |
| **Multipass** | GPL 3 | Windows, macOS, Linux | cloud-init (i proveïdor de Terraform) | Molt fàcil | Només Ubuntu; xarxa limitada |
| **OpenTofu** + proveïdors (libvirt, Incus, Proxmox) | MPL 2.0 | Tots | HCL | Infraestructura com a codi "de veritat" | Més feixuc per a un PC d'alumne |
| **Packer** | BSL 1.1 | Tots | HCL | Construir imatges (boxes, plantilles de Proxmox, AMI) | No crea entorns; només imatges |
| **VirtualBox + `VBoxManage` + cloud-init** | GPL 3 | Tots | Guió propi | Sense dependències | L'has de mantenir tu |

## Estratègia recomanada

```text
 ┌────────────────────────── es manté ───────────────────────────┐
 │ imatge cloud oficial · cloud-init · guions Bash/PowerShell ·  │
 │ playbooks d'Ansible                                            │
 └───────────────────────────────────────────────────────────────┘
 ┌────────────────────────── es pot canviar ─────────────────────┐
 │ Vagrant + VirtualBox · Incus · libvirt · Proxmox · OpenTofu    │
 └───────────────────────────────────────────────────────────────┘
```

Si la configuració viu en formats estàndard, canviar l'eina que crea les màquines és qüestió d'hores.

## Una nota sobre el futur de Vagrant

Les versions BSL de HashiCorp passen a MPL 2.0 (lliure) quatre anys després de publicar-se. Vagrant 2.4.0
(novembre de 2023) hauria de quedar lliure a finals de 2027, cosa que podria reactivar un fork comunitari.
Val la pena seguir-ho, però no comptar-hi.
