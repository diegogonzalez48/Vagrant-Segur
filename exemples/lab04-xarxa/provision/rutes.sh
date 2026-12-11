#!/usr/bin/env bash
# Afegeix rutes estàtiques cap a les altres xarxes del laboratori a través de fw01.
# Ús: rutes.sh <passarel·la> <xarxa1> [xarxa2 ...]
# La ruta per defecte continua sortint per la interfície NAT de Vagrant (gestió i Internet).
set -euo pipefail
passarela="$1"; shift
for xarxa in "$@"; do
  ip route replace "$xarxa" via "$passarela"
  echo "Ruta: $xarxa via $passarela"
done
