#!/usr/bin/env bash
set -euo pipefail

private_dir=/var/lib/postgresql/tls
public_dir=/bootstrap/tls
cert_dir="$private_dir/server"
if [[ ! -d "$cert_dir" ]]; then
    umask 077
    staging_dir=$(mktemp -d "$private_dir/.server.XXXXXXXX")
    trap 'rm -rf -- "$staging_dir"' EXIT
    openssl req -new -x509 -days 3650 -nodes \
        -out "$staging_dir/server.crt" -keyout "$staging_dir/server.key" \
        -subj '/CN=postgres' -addext 'subjectAltName=DNS:postgres,DNS:localhost,IP:127.0.0.1'
    chown postgres:postgres "$staging_dir" "$staging_dir/server.crt" "$staging_dir/server.key"
    mv -- "$staging_dir" "$cert_dir"
    trap - EXIT
fi
chmod 755 "$public_dir"
install -m 644 "$cert_dir/server.crt" "$public_dir/root.crt"
exec /usr/local/bin/docker-entrypoint.sh postgres \
    -c ssl=on -c "ssl_cert_file=$cert_dir/server.crt" -c "ssl_key_file=$cert_dir/server.key"
