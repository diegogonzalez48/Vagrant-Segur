#!/usr/bin/env bash
# Laboratori 2 · Auditoria amb OpenSCAP i el perfil CIS Server Level 1.
# Deixa l'informe a /root/informe-cis.html. Per copiar-lo a l'amfitrió:
#   vagrant ssh -c "sudo cat /root/informe-cis.html" > informe-cis.html
set -uo pipefail

dnf -y -q install openscap-scanner scap-security-guide

# Busca el contingut de seguretat (datastream) per a la versió 10 de la distribució.
DS=$(ls /usr/share/xml/scap/ssg/content/ssg-*10-ds.xml 2>/dev/null | head -1)
if [ -z "$DS" ]; then
  echo "No s'ha trobat cap datastream per a la versió 10 a /usr/share/xml/scap/ssg/content/"
  exit 1
fi
echo "Datastream: $DS"

PERFIL="xccdf_org.ssgproject.content_profile_cis_server_l1"
if ! oscap info --profiles "$DS" | grep -q "$PERFIL"; then
  echo "Aquest datastream no té el perfil $PERFIL. Perfils disponibles:"
  oscap info --profiles "$DS"
  exit 1
fi

# oscap torna 2 quan alguna regla falla: és normal, no és un error del guió.
oscap xccdf eval --profile "$PERFIL" \
  --results /root/resultats-cis.xml \
  --report /root/informe-cis.html \
  "$DS" > /root/oscap.log 2>&1
codi=$?

echo "Regles superades: $(grep -c '^Result.*pass' /root/oscap.log)"
echo "Regles fallades:  $(grep -c '^Result.*fail' /root/oscap.log)"
echo "Informe: /root/informe-cis.html (codi de sortida d'oscap: $codi)"
