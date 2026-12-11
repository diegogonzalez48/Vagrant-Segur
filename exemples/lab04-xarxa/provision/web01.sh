#!/usr/bin/env bash
# Laboratori 4 · web01: servidor web de la DMZ amb una configuració prudent de Nginx.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

apt-get update -q
apt-get -y -q install nginx netcat-openbsd

# No mostrar la versió de Nginx i afegir capçaleres de seguretat.
cat > /etc/nginx/conf.d/seguretat.conf <<'EOF'
server_tokens off;
add_header X-Content-Type-Options "nosniff" always;
add_header X-Frame-Options "DENY" always;
add_header Referrer-Policy "no-referrer" always;
add_header Content-Security-Policy "default-src 'self'" always;
EOF

cat > /var/www/html/index.html <<'EOF'
<!doctype html>
<html lang="ca"><meta charset="utf-8"><title>web01 · DMZ</title>
<h1>web01 · servidor de la DMZ</h1>
<p>Si veus aquesta pàgina, el tallafocs fw01 et deixa passar cap al port 80.</p>
</html>
EOF

nginx -t
systemctl enable nginx
systemctl reload nginx
