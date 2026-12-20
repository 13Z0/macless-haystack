#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

wasm_asset="web/crypto/findmy_decrypt_wasm.wasm"
if [ -e "$wasm_asset" ]; then
  echo "Refusing to overwrite existing WASM asset: $wasm_asset" >&2
  exit 1
fi

cargo build \
  --locked \
  --manifest-path crypto_wasm/Cargo.toml \
  --release \
  --target wasm32-unknown-unknown

mkdir -p "$(dirname "$wasm_asset")"
cp crypto_wasm/target/wasm32-unknown-unknown/release/findmy_decrypt_wasm.wasm \
  "$wasm_asset"

cleanup() {
  rm -f "$wasm_asset"
  rmdir "$(dirname "$wasm_asset")" 2>/dev/null || true
}
trap cleanup EXIT

flutter build web --wasm "$@"
