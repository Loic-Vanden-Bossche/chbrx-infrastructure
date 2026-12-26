#!/bin/sh
set -eu
umask 077
test -s /secrets/sasl && test -s /keys/tls.key && test -s /config/tls.crt || exit 1
# Replace the image defaults, including its public listeners and its local delivery routes.
cp /config/main.cf /etc/postfix/main.cf
chmod 644 /etc/postfix/main.cf
postconf -MX smtp/inet submission/inet
while read -r port sender; do
    test -n "$port" || continue
    escaped=$(printf '%s' "$sender" | sed 's/\./[.]/g')
    printf '/^%s$/ OK\n/.*/ REJECT 5.7.1 Unauthorized sender\n' "$escaped" > "/etc/postfix/sender-$port"
    printf '/^From:/ REPLACE From: %s\n/^(Resent-From|Sender|Return-Path):/ IGNORE\n' "$sender" > "/etc/postfix/headers-$port"
    chmod 644 "/etc/postfix/sender-$port" "/etc/postfix/headers-$port"
    postconf -M "$port/inet=$port inet n - n - 10 smtpd" \
      "clean$port/unix=clean$port unix n - n - 0 cleanup"
    postconf -P "$port/inet/cleanup_service_name=clean$port" \
      "$port/inet/smtpd_relay_restrictions=check_sender_access,regexp:/etc/postfix/sender-$port,reject" \
      "clean$port/unix/header_checks=regexp:/etc/postfix/headers-$port"
done < /config/clients
# local-path provisions the queue volume with a world-writable root.
chmod 0755 /var/spool/postfix
umask 022
postfix check
exec postfix start-fg
