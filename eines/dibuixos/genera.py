"""Genera els dibuixos del web.

    python3 eines/dibuixos/genera.py    ->  docs/assets/images/*.svg

Els SVG es desen al repositori: el web no carrega cap script ni cap CDN.
Per canviar un dibuix, edita aquest fitxer i torna'l a executar; no retoquis
els SVG a mà. L'estil (estil.py) és el mateix a tots els mòduls.
"""
from estil import *


def cami():
    d = Dibuix("cami-vagrant", 330, "Un fitxer de text que es torna un laboratori",
        "El Vagrantfile descriu la màquina. Amb vagrant up es baixa la box si cal, es crea la màquina, es configura la xarxa i s'aprovisiona. Amb destroy s'esborra i es pot tornar a fer igual.")
    xs = d.cadena(112, (("b", "Vagrantfile", "text, a Git"), ("g", "box", "imatge base"), ("t", "màquina", "a VirtualBox"), ("o", "xarxa", "ports i rangs"), ("l", "aprovisionament", "programes")), 74, 28, 772, 20)
    d.caixa(xs[1] - 68, 62, xs[4] - xs[1] + 136, 108, "none", TEAL, 10, 2, "7 4"); d.etiqueta((xs[1] + xs[4]) / 2, 62, "vagrant up", TEAL, FONS, 14, True); d.linia([(xs[4], 172), (xs[4], 200), (xs[0], 200), (xs[0], 152)], VERMELL, 2.6, fletxa=True); d.etiqueta(400, 200, "vagrant destroy, i torna a començar", VERMELL, FONS, 14)
    d.nota(226, "La màquina es pot llençar: el que val és el Vagrantfile. Per això no s'hi desa res important a dins.", "La box l'ha feta algú altre: mira qui la publica i fixa'n la versió.", "El segon «up» no torna a aprovisionar: cal vagrant provision.")
    return d


def xarxes():
    d = Dibuix("quatre-xarxes", 430, "Quina xarxa, i qui et veu",
        "Amb NAT la màquina surt a internet i ningú no hi entra. Amb host-only només la veu l'amfitrió. Amb xarxa interna només es veuen les màquines entre elles. Amb pont, tota l'aula la veu.")
    for i, (t, s, q, u, c, f) in enumerate((("NAT", "per defecte", "Surt. Ningú no hi entra", "instal·lar programes", "t", d.be), ("Host-only", "192.168.56.0/24", "Només la veu l'amfitrió", "administrar-la", "t", d.be), ("Interna", "intnet «lan»", "Només les altres màquines", "atac i defensa", "b", d.be), ("Pont", "public_network", "Tota l'aula la veu", "gairebé mai", "v", d.creu))):
        y = 66 + i * 70; col = C[c][0]; d.caixa(28, y, 744, 60, C[c][1], col, 9, 1.7); d.text(44, y + 27, t, 16, col, "start", 700); d.text(44, y + 47, s, 13, SUAU, "start"); d.pc(240, y + 28, col)
        if i == 0: d.linia([(268, y + 30), (330, y + 30)], col, 3, fletxa=True); d.nuvol(374, y + 32)
        elif i == 1: d.linia([(268, y + 30), (330, y + 30)], col, 3, doble=True); d.pc(360, y + 28, TINTA)
        elif i == 2: d.linia([(268, y + 30), (330, y + 30)], col, 3, doble=True); d.pc(360, y + 28, col)
        else:
            d.linia([(268, y + 30), (330, y + 30)], col, 3, doble=True)
            for k in range(3): d.pc(356 + k * 30, y + 28, SUAU)
        d.text(456, y + 27, q, 15, anc="start", pes=700); d.text(456, y + 47, u, 13, SUAU, "start"); f(744, y + 30)
    d.nota(354, "Un port reenviat sense host_ip també s'obre a tota l'aula: posa-hi sempre host_ip: \"127.0.0.1\".", "Les màquines vulnerables, només a la xarxa interna.")
    return d


desa(cami, xarxes)
