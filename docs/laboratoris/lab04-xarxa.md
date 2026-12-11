# Lab 4 · Xarxa segmentada amb tallafocs

| Camp | Valor |
| --- | --- |
| **Objectiu** | Muntar una xarxa WAN/LAN/DMZ aïllada amb un tallafocs nftables i comprovar-ne la política des de l'atacant |
| **Màquines** | `fw01`, `web01`, `pc01` (Ubuntu 26.04, 1 GB cadascuna) i `kali` (Kali Linux, 2 GB, opcional) |
| **Eines** | Vagrant multimàquina, xarxes internes de VirtualBox, nftables, Nginx, Nmap |
| **Carpeta** | [`exemples/lab04-xarxa`](https://github.com/diegogonzalez48/Vagrant-Segur/tree/main/exemples/lab04-xarxa) |
| **Durada** | 3 h |

!!! warning "Compromís ètic"
    Kali i Nmap només es fan servir contra les màquines d'aquest laboratori. Les tres xarxes són
    **internes de VirtualBox**: no arriben ni al teu ordinador ni a l'aula.

## Topologia

```text
            wan 10.0.0.0/24                           dmz 172.16.0.0/24
  kali (.66) ─────────────── (.2) fw01 (.1) ─────────────── web01 (.10)  Nginx
                                    │ (.1)
                              lan 192.168.10.0/24
                                    │
                                pc01 (.20)
```

| Origen → destinació | Permès | Per què |
| --- | --- | --- |
| LAN → DMZ | SSH, HTTP, HTTPS, ping | Els usuaris interns administren i fan servir la web |
| WAN → DMZ | HTTP, HTTPS | La web és pública, la resta no |
| WAN → LAN | Res | La xarxa interna no s'exposa |
| DMZ → LAN | Res | Si la web cau en mans d'un atacant, no pot saltar a la LAN |
| Qualsevol → fw01 | SSH només des de la LAN i de la gestió de Vagrant | El tallafocs és un actiu crític |

## 1. Aixecar el laboratori

```bash
cd exemples/lab04-xarxa
vagrant up                # fw01, web01 i pc01 (uns 3 GB de RAM)
vagrant up kali           # quan arribis a les proves d'atac (2 GB més)
vagrant status
```

```ruby title="exemples/lab04-xarxa/Vagrantfile"
--8<-- "exemples/lab04-xarxa/Vagrantfile"
```

Cada màquina conserva l'adaptador NAT de Vagrant com a ruta per defecte. Per arribar a les altres xarxes
del laboratori, `rutes.sh` hi afegeix rutes estàtiques **a través de fw01** a cada arrencada:

```bash title="exemples/lab04-xarxa/provision/rutes.sh"
--8<-- "exemples/lab04-xarxa/provision/rutes.sh"
```

## 2. El tallafocs

```bash title="exemples/lab04-xarxa/provision/fw01.sh"
--8<-- "exemples/lab04-xarxa/provision/fw01.sh"
```

Punts clau:

- **Política per defecte `drop`** a `input` i `forward`: tot el que no està permès, es descarta.
- `ct state established,related accept`: les respostes de connexions permeses tornen sense regles
  addicionals. Per això la LAN pot obrir connexions a la DMZ, però la DMZ no en pot obrir cap a la LAN.
- `log prefix` amb `limit rate`: el que es descarta queda registrat sense omplir el disc.
- `nft -c -f` comprova la sintaxi abans d'aplicar.

El servidor web també té una configuració prudent:

```bash title="exemples/lab04-xarxa/provision/web01.sh"
--8<-- "exemples/lab04-xarxa/provision/web01.sh"
```

## 3. Comprovar la política

Des de la LAN (`pc01`), tot el que està permès hi ha de ser:

```bash
vagrant ssh pc01 -c "curl -sI http://172.16.0.10 | head -5"   # 200 OK, Server: nginx (sense versió)
vagrant ssh pc01 -c "nc -zv -w 3 172.16.0.10 22"              # succeeded
```

Des de l'atacant (`kali`), a la WAN:

```bash
vagrant ssh kali -c "sudo nmap -sS -Pn -p 22,80,443 172.16.0.10"
#   22/tcp  filtered    ← fw01 descarta l'SSH des de la WAN
#   80/tcp  open
#   443/tcp closed      ← permès pel tallafocs però sense servei
vagrant ssh kali -c "sudo nmap -sS -Pn -p 22,80 192.168.10.20"
#   tots filtered       ← la LAN no és accessible des de la WAN
```

Mira què ha quedat registrat al tallafocs:

```bash
vagrant ssh fw01 -c "sudo journalctl -k --since '10 min ago' | grep 'fw01 FORWARD'"
```

!!! question "Per què el port 443 surt `closed` i no `filtered`?"
    El tallafocs deixa passar el paquet (la regla permet 80 i 443) i és el mateix web01 qui respon amb
    un RST perquè no té cap servei al 443. `filtered` vol dir que ningú no respon: el paquet s'ha
    descartat pel camí.

## 4. Simular un servidor compromès

Suposem que un atacant ha pres el control de web01. Pot arribar a la LAN?

```bash
vagrant ssh web01 -c "nc -zv -w 3 192.168.10.20 22"    # timed out: la segmentació funciona
```

## Llista de comprovació

- [ ] Des de `pc01` arribo per HTTP i SSH a `web01`.
- [ ] Des de `kali` només veig el port 80 obert a `web01` i res de la LAN.
- [ ] Des de `web01` no puc obrir connexions cap a la LAN.
- [ ] Trobo els paquets descartats al registre de `fw01`.
- [ ] He dibuixat la topologia i la matriu de fluxos a la documentació.

## Reptes

1. **HTTPS a la DMZ**: genera un certificat (amb la CA interna del curs o autosignat) i configura Nginx
   al 443. Comprova amb `nmap --script ssl-enum-ciphers -p 443 172.16.0.10` des de Kali.
2. **NAT de sortida**: fes que la LAN surti a "Internet" (la WAN) emmascarada darrere de fw01 amb una
   taula `nat` i `masquerade`. Comprova-ho amb `tcpdump` a kali.
3. **Detecció**: instal·la Suricata a fw01 escoltant la interfície WAN i llança un escaneig des de kali.
   Busca les alertes a `/var/log/suricata/fast.log`.
4. **Bastió**: treu l'SSH des de la LAN cap a la DMZ excepte des d'una adreça concreta (un "bastió").

## Autoavaluació

??? question "Per què fem servir xarxes internes de VirtualBox i no host-only?"
    Amb host-only, l'amfitrió formaria part de la xarxa: Kali el podria escanejar i el laboratori no
    quedaria aïllat. Les xarxes internes només connecten les màquines entre elles.

??? question "Què passaria si traiéssim `ct state established,related accept` de la cadena forward?"
    Les respostes de web01 cap a pc01 es descartarien (no hi ha cap regla DMZ → LAN), i cap connexió
    funcionaria, ni tan sols les permeses.

??? question "Per què `fw01.sh` busca les interfícies per adreça IP?"
    Perquè el nom (`eth1`, `enp0s8`…) depèn de la box i de l'ordre dels adaptadors. L'adreça IP la fixem
    al Vagrantfile i no canvia.

??? question "Kali té l'adaptador NAT de Vagrant amb sortida a Internet. És un problema?"
    Per a aquest laboratori, no: Kali només ataca les xarxes internes. Però cal tenir-ho present: des de
    Kali es podria escanejar Internet o la xarxa del centre a través del NAT de VirtualBox. Per això hi ha
    el compromís ètic i, en laboratoris més sensibles, s'elimina el NAT.
