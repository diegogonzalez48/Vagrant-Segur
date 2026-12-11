#!/usr/bin/env bash
# Genera el fitxer de metadades (catàleg) d'una box perquè Vagrant la pugui descarregar,
# verificar (SHA-256) i saber quan n'hi ha una versió nova (vagrant box outdated).
#
# Ús: genera-metadata.sh <fitxer.box> <nom> <versió> <URL base>
#   ./genera-metadata.sh ubuntu-26.04.box centre/ubuntu-26.04 2026.12.11 http://boxes.empresa.lab
# Resultat: ubuntu-26.04.json al costat de la box. Si el JSON ja existeix, hi afegeix la versió.
#
# Al Vagrantfile:
#   config.vm.box     = "centre/ubuntu-26.04"            (ha de coincidir amb <nom>)
#   config.vm.box_url = "http://boxes.empresa.lab/ubuntu-26.04.json"
set -euo pipefail

[ $# -eq 4 ] || { sed -n '2,12p' "$0"; exit 1; }
BOX="$1"; NOM="$2"; VERSIO="$3"; BASE="${4%/}"
[ -f "$BOX" ] || { echo "No existeix $BOX"; exit 1; }
command -v python3 > /dev/null || { echo "Cal python3"; exit 1; }

FITXER=$(basename "$BOX")
JSON="$(dirname "$BOX")/${FITXER%.box}.json"
SUMA=$(sha256sum "$BOX" | awk '{print $1}')
# El proveïdor (virtualbox, libvirt...) és dins el metadata.json de la box.
PROVEIDOR=$(tar -xOf "$BOX" metadata.json 2>/dev/null | python3 -c 'import json,sys; print(json.load(sys.stdin).get("provider","virtualbox"))' || echo virtualbox)

python3 - "$JSON" "$NOM" "$VERSIO" "$PROVEIDOR" "$BASE/$FITXER" "$SUMA" <<'EOF'
import json, os, sys
ruta, nom, versio, proveidor, url, suma = sys.argv[1:]
cataleg = json.load(open(ruta)) if os.path.exists(ruta) else {"name": nom, "description": f"Box {nom} del centre", "versions": []}
if cataleg["name"] != nom:
    sys.exit(f"El catàleg {ruta} és de {cataleg['name']}, no de {nom}")
cataleg["versions"] = [v for v in cataleg["versions"] if v["version"] != versio]
cataleg["versions"].append({
    "version": versio,
    "providers": [{
        "name": proveidor,
        "url": url,
        "checksum_type": "sha256",
        "checksum": suma,
        "architecture": "amd64",
        "default_architecture": True,
    }],
})
json.dump(cataleg, open(ruta, "w"), indent=2, ensure_ascii=False)
print(f"{ruta}: {nom} {versio} ({proveidor}) sha256={suma[:16]}…")
EOF
