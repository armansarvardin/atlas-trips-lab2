#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p backend/.tls assets
if [ ! -s backend/.tls/key.pem ]; then
  (umask 077
   openssl req -x509 -newkey rsa:2048 -nodes -days 365 -subj '/CN=localhost' \
     -addext 'subjectAltName=DNS:localhost,IP:127.0.0.1' \
     -keyout backend/.tls/key.pem -out backend/.tls/cert.pem)
fi
cp backend/.tls/cert.pem assets/local_mock.pem
