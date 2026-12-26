#!/bin/sh
set -eu
mkdir -p /config /keys /secrets
openssl req -x509 -nodes -newkey ec -pkeyopt ec_paramgen_curve:prime256v1 \
  -days 1 -subj /CN=fixture -addext "subjectAltName=DNS:postfix.chbrx-smtp.svc.cluster.local,DNS:smtp.tem.scaleway.com" \
  -keyout /fixture/key.pem -out /fixture/cert.pem
chmod 644 /fixture/key.pem
cp /fixture/key.pem /keys/tls.key
cp /fixture/cert.pem /config/tls.crt
printf '[smtp.tem.scaleway.com]:587 fixture:local-only\n' >/secrets/sasl
chmod 400 /secrets/sasl /keys/tls.key
sed 's|^smtp_tls_CAfile = .*|smtp_tls_CAfile = /config/tls.crt|' /source/main.cf >/config/main.cf
cat > /config/clients <<'CLIENTS'
2525 noreply@hollybike.chbrx.com
2526 noreply@hollyfilms.chbrx.com
2527 noreply@hollygaming.chbrx.com
2528 noreply@hollyweather.chbrx.com
CLIENTS
# Exercise retry after a transient failure without waiting for production backoff.
printf "\nminimal_backoff_time = 2s\nqueue_run_delay = 2s\n" >> /config/main.cf
exec /bin/sh /source/start.sh
