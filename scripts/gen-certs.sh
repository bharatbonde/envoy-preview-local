set -euo pipefail

mkdir -p /certs

if [ -d /certs/ca.crt ]; then
  rm -rf /certs/ca.crt
fi

if [ ! -f /certs/ca.crt ]; then
  openssl req -x509 -newkey rsa:2048 -nodes -days 365 \
    -subj "/CN=Local Test CA" \
    -keyout /certs/ca.key \
    -out /certs/ca.crt
fi

gen_server_cert() {
  local name="$1"
  local csr="/certs/${name}.csr"
  local key="/certs/${name}.key"
  local crt="/certs/${name}.crt"
  local ext="/certs/${name}.ext"

  if [ -f "$crt" ] && [ -f "$key" ]; then
    return
  fi

  printf "subjectAltName=DNS:%s\n" "$name" > "$ext"

  openssl req -new -newkey rsa:2048 -nodes \
    -subj "/CN=${name}" \
    -keyout "$key" \
    -out "$csr"

  openssl x509 -req -days 365 \
    -in "$csr" \
    -CA /certs/ca.crt \
    -CAkey /certs/ca.key \
    -CAcreateserial \
    -out "$crt" \
    -extfile "$ext"
}

gen_server_cert "service-a-pr-1728.preview.local"
gen_server_cert "service-a-pr-1729.preview.local"
