# 4 · Xarxes i aïllament

La xarxa és on més errors de seguretat es cometen amb Vagrant. Cada tipus d'adaptador decideix **qui pot
arribar a la màquina**.

## Els cinc tipus de connexió

| Tipus | Al Vagrantfile | Qui hi arriba | Ús en el laboratori |
| --- | --- | --- | --- |
| **NAT** (sempre hi és) | automàtic, 1r adaptador | Ningú de fora; la VM surt a Internet | Gestió de Vagrant (SSH) i actualitzacions |
| **Port reenviat** | `forwarded_port` | Qui pugui arribar a l'adreça `host_ip` de l'amfitrió | Provar un servei des del navegador |
| **Host-only** | `private_network`, ip: | Només l'amfitrió i les VM del mateix rang | Administrar des de l'amfitrió |
| **Xarxa interna** | `private_network`, ip:, `virtualbox__intnet:` | Només les VM connectades a la mateixa xarxa interna | **Laboratoris d'atac i defensa** |
| **Pont** (*bridged*) | `public_network` | **Tota la xarxa física** (l'aula, el centre) | Gairebé mai; vegeu l'avís |

```text
                    ┌─────────────────────── amfitrió ────────────────────────┐
  Internet ◄── NAT ─┤ VM ── host-only 192.168.56.0/24 ── amfitrió             │
                    │ VM ══ intnet "lan" ══ VM          (l'amfitrió no la veu)│
  Aula ◄── pont ────┤ VM  (com si fos un ordinador més de l'aula)             │
                    └─────────────────────────────────────────────────────────┘
```

## Ports reenviats: sempre amb `host_ip`

```ruby
# MALAMENT: obre el 8080 a totes les interfícies de l'amfitrió (també a la xarxa de l'aula)
config.vm.network "forwarded_port", guest: 80, host: 8080

# BÉ: només accessible des del mateix ordinador
config.vm.network "forwarded_port", guest: 80, host: 8080, host_ip: "127.0.0.1"
```

El port SSH que Vagrant reenvia automàticament (2222 → 22) ja fa servir `127.0.0.1` per defecte.

## Host-only: el rang permès

Des de VirtualBox 6.1.28, en amfitrions Linux i macOS les xarxes host-only només poden fer servir
**192.168.56.0/21** (de 192.168.56.0 a 192.168.63.255). Si poses una altra adreça, `vagrant up` falla.
Per això els exemples fan servir `192.168.56.x`. Si cal un altre rang, s'ha de declarar a
`/etc/vbox/networks.conf` (per exemple, `* 10.0.0.0/8 192.168.0.0/16`).

```ruby
config.vm.network "private_network", ip: "192.168.56.22"
```

## Xarxes internes: el lloc on fer proves d'atac

```ruby
config.vm.network "private_network", ip: "192.168.10.10", virtualbox__intnet: "lan"
```

- La xarxa interna és un commutador virtual **sense cap cable cap a fora**: ni l'amfitrió hi arriba.
- Totes les VM amb el mateix nom (`"lan"`) hi queden connectades, encara que siguin de Vagrantfiles diferents.
- No hi ha cap rang obligatori: pots reproduir l'adreçament que vulguis (per exemple, el de 0378:
  `wan` 10.0.0.0/24, `lan` 192.168.10.0/24, `dmz` 172.16.0.0/24).

!!! note "I l'adaptador NAT?"
    Totes les màquines de Vagrant tenen el primer adaptador en NAT: és per on Vagrant hi entra. Cada VM té
    el seu NAT **separat**: dues VM no es poden veure entre elles pel NAT. Però la VM sí que pot sortir a
    Internet per aquí. En un laboratori d'anàlisi de programari maliciós això no és acceptable: cal un
    entorn sense NAT (fora de l'abast d'aquesta guia).

## Pont (`public_network`): només si saps per què

```ruby
config.vm.network "public_network"   # ← la VM apareix a la xarxa de l'aula amb IP pròpia
```

La màquina queda exposada a tothom de la xarxa física, amb la contrasenya `vagrant` i serveis de prova.
**No el facis servir en laboratoris de seguretat.** Si mai el necessites, bastiona primer la màquina i
desactiva l'autenticació per contrasenya.

## Com queden les interfícies dins la VM

```bash
vagrant ssh -c "ip -br addr"
```

```text
lo      UNKNOWN  127.0.0.1/8
eth0    UP       10.0.2.15/24     ← NAT (gestió de Vagrant)
eth1    UP       192.168.56.22/24 ← private_network
```

Els noms (`eth0`, `enp0s3`…) depenen de la box. Als guions, busca la interfície **per l'adreça IP**,
com fa [`fw01.sh`](laboratoris/lab04-xarxa.md) del Lab 4.

## Autoavaluació

??? question "Vull que el company de taula vegi la meva web de proves. Què faig?"
    Res, millor. Si de debò cal, un port reenviat amb `host_ip` igual a l'adreça de la teva targeta de xarxa
    (no `0.0.0.0`) i només mentre dura la prova. Un pont exposaria tota la màquina.

??? question "Per què el Lab 4 fa servir xarxes internes i no host-only?"
    Perquè l'atacant (Kali) i les víctimes han de quedar aïllats de l'amfitrió i de l'aula. Amb host-only,
    l'amfitrió també hi seria i podria ser atacat o fer de pont.

??? question "`vagrant up` falla dient que l'adreça 10.10.10.10 no és vàlida per a una xarxa host-only. Per què?"
    VirtualBox només permet 192.168.56.0/21 per a host-only si no ho canvies a `/etc/vbox/networks.conf`.
    Amb `virtualbox__intnet` (xarxa interna) no hi ha aquesta limitació.
