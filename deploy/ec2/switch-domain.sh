#!/usr/bin/env bash
# Move the site to a new domain on this EC2 host and remove the old domain + its certificate.
# Usage (from the repo root on the EC2):  bash deploy/ec2/switch-domain.sh mynexgo.in mynexgo.com
#   1st argument = new domain, 2nd = old domain to remove.
# Before running: the new domain's A record (and www) must already point at this server's public IP.
set -euo pipefail
cd "$(dirname "$0")/../.."

NEW="${1:?new domain, e.g. mynexgo.in}"
OLD="${2:?old domain to remove, e.g. mynexgo.com}"
CONF=/etc/nginx/conf.d/nexgo.conf
STAMP=$(date +%Y%m%d-%H%M%S)

# 1. DNS must already point here, or Let's Encrypt cannot issue the certificate.
MYIP=$(curl -fsS https://checkip.amazonaws.com | tr -d '[:space:]')
for host in "$NEW" "www.$NEW"; do
  got=$(getent ahostsv4 "$host" | awk 'NR==1{print $1}')
  if [ "$got" != "$MYIP" ]; then
    echo "DNS: $host points to '${got:-nothing}', this server is $MYIP."
    echo "Set the A record of @ (and www) to $MYIP at the domain registrar, wait a few minutes, then run this again."
    exit 1
  fi
done
echo "DNS OK: $NEW and www.$NEW -> $MYIP"

# 2. Certificate for the new domain (nginx plugin answers the challenge itself; nothing is changed permanently).
sudo certbot certonly --nginx --non-interactive --agree-tos --register-unsafely-without-email \
  --cert-name "$NEW" -d "$NEW" -d "www.$NEW"

# 3. nginx: back up every file that mentions the old domain, then install the repo config for the new one.
mapfile -t oldfiles < <(sudo grep -rlE "server_name[^;]*\b${OLD//./\\.}\b" /etc/nginx/ 2>/dev/null || true)
for f in "${oldfiles[@]}" "$CONF"; do [ -f "$f" ] && sudo cp "$f" "/root/$(basename "$f").bak-$STAMP"; done
for f in "${oldfiles[@]}"; do [ "$f" != "$CONF" ] && sudo rm -f "$f" && echo "Removed old nginx file $f"; done
sed -e "s/server_name app.example.com;/server_name $NEW www.$NEW;/" \
    -e "s#/etc/letsencrypt/live/app.example.com/#/etc/letsencrypt/live/$NEW/#" \
    deploy/nginx/nexgo.conf | sudo tee "$CONF" >/dev/null
sudo nginx -t
sudo systemctl reload nginx
echo "nginx now serves $NEW (backups in /root/*.bak-$STAMP)"

# 4. Remove the old certificate(s) (any certificate whose name or domains mention the old domain).
for name in $(sudo certbot certificates 2>/dev/null | awk -v old="$OLD" '
    /Certificate Name:/ {n=$3} /Domains:/ { for (i=2;i<=NF;i++) if ($i==old || $i=="www." old) print n }' | sort -u); do
  sudo certbot delete --non-interactive --cert-name "$name" && echo "Deleted certificate $name"
done

# 5. App settings: cookies, CORS, e-mail links and the site's own URL use the new domain.
cp .env ".env.bak-$STAMP"
setenv() { if grep -q "^$1=" .env; then sed -i "s#^$1=.*#$1=$2#" .env; else echo "$1=$2" >> .env; fi; }
setenv FRONTEND_ORIGIN "https://$NEW"
setenv NEXT_PUBLIC_SITE_URL "https://$NEW"
echo "Updated FRONTEND_ORIGIN and NEXT_PUBLIC_SITE_URL in .env (backup .env.bak-$STAMP)"

# 6. Rebuild (the site URL is baked into the web build) and restart.
bash deploy/ec2/deploy.sh
curl -fsS -o /dev/null -w "https://$NEW/login -> %{http_code}\n" "https://$NEW/login"
sudo certbot certificates
