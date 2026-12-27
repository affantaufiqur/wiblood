#!/bin/sh
# Builds build/Wiblood.app. With --install, also copies it to /Applications and restarts it.
#
# macOS ties the Accessibility permission to the signature. The first build makes a private signing
# certificate for this Mac, so later builds keep the permission. Set SIGN_ID to use your own.
set -eu
cd "$(dirname "$0")"
PATH="$HOME/.blood/bin:$PATH"
app=build/Wiblood.app
sign_dir="$HOME/Library/Application Support/Wiblood"
keychain="$sign_dir/signing.keychain-db"
secret="$sign_dir/signing.secret"

# The certificate lives in its own keychain; the login keychain and trust settings are not touched.
make_certificate() {
    umask 077
    mkdir -p "$sign_dir"
    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT
    /usr/bin/openssl rand -hex 24 > "$secret"
    pass=$(cat "$secret")
    cat > "$tmp/cert.conf" <<'CONF'
[req]
distinguished_name = name
x509_extensions = ext
prompt = no
[name]
CN = Wiblood Local Signing
[ext]
basicConstraints = critical,CA:false
keyUsage = critical,digitalSignature
extendedKeyUsage = critical,codeSigning
CONF
    /usr/bin/openssl req -x509 -newkey rsa:2048 -nodes -days 7300 -config "$tmp/cert.conf" \
        -keyout "$tmp/key.pem" -out "$tmp/cert.pem" 2>/dev/null
    /usr/bin/openssl pkcs12 -export -inkey "$tmp/key.pem" -in "$tmp/cert.pem" \
        -out "$tmp/id.p12" -passout "file:$secret"
    # Work on a temporary name, so a failed run never leaves half a keychain behind.
    security create-keychain -p "$pass" "$tmp/new.keychain-db"
    security import "$tmp/id.p12" -k "$tmp/new.keychain-db" -P "$pass" -T /usr/bin/codesign >/dev/null
    security set-key-partition-list -S apple-tool:,apple: -s -k "$pass" "$tmp/new.keychain-db" >/dev/null
    security lock-keychain "$tmp/new.keychain-db"
    mv "$tmp/new.keychain-db" "$keychain"
    echo "Made a signing certificate in $sign_dir"
}

mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
blood build wiblood.main -o "$app/Contents/MacOS/Wiblood"
cp Info.plist "$app/Contents/Info.plist"

if [ -n "${SIGN_ID:-}" ]; then
    codesign --force --sign "$SIGN_ID" "$app"
else
    [ -f "$keychain" ] || make_certificate
    security unlock-keychain -p "$(cat "$secret")" "$keychain"
    id=$(security find-certificate -c "Wiblood Local Signing" -Z "$keychain" | awk '/SHA-1/ { print $3 }')
    codesign --force --sign "$id" --keychain "$keychain" "$app"
    security lock-keychain "$keychain"
fi
echo "Built $app"


if [ "${1:-}" = "--install" ]; then
    installed=/Applications/Wiblood.app
    # Wiblood brings its windows back before it ends.
    if pkill -x Wiblood; then sleep 3; fi
    rm -rf "$installed"
    ditto "$app" "$installed"
    open "$installed"
    echo "Installed $installed"
fi
