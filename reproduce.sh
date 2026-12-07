#!/usr/bin/env bash
# Full end-to-end reproduction script for Alien Protocol
# Records: install → format → build → test → deploy → wire → smoke → generate → dev
set -euo pipefail

NETWORK="${NETWORK:-testnet}"
SOURCE="${SOURCE:-admin}"

echo "========================================"
echo " Alien Protocol — Full Reproduction Run"
echo " Network : $NETWORK"
echo " Identity: $SOURCE"
echo "========================================"

# ── 1. Install dependencies ──────────────────────────────────────────────────
echo ""
echo "[ 1/9 ] Installing npm dependencies..."
npm ci

# ── 2. Doctor (pre-flight check) ─────────────────────────────────────────────
echo ""
echo "[ 2/9 ] Running Caatinga doctor..."
npm run doctor || true  # exits non-zero when contracts not yet deployed — expected at this stage

# ── 3. Format check ──────────────────────────────────────────────────────────
echo ""
echo "[ 3/9 ] Checking Rust formatting..."
npm run contracts:fmt

# ── 4. Build all WASMs ───────────────────────────────────────────────────────
echo ""
echo "[ 4/9 ] Building contracts..."
npm run contracts:build

# ── 5. Native tests (415 tests) ──────────────────────────────────────────────
echo ""
echo "[ 5/9 ] Running native test suite..."
npm test

# ── 6. WASM integration tests (12 tests) ─────────────────────────────────────
echo ""
echo "[ 6/9 ] Running WASM integration tests..."
npm run contracts:test:wasm

# ── 7. Deploy to testnet (fresh) ─────────────────────────────────────────────
echo ""
echo "[ 7/9 ] Deploying all contracts to $NETWORK..."
export STELLAR_RPC_URL="https://soroban-testnet.stellar.org"
export STELLAR_NETWORK_PASSPHRASE="Test SDF Network ; September 2015"
npx ctg deploy --network "$NETWORK" --source "$SOURCE" --no-generate

# ── 8. Smoke test ────────────────────────────────────────────────────────────
# Wire already ran inside `ctg deploy` above; just verify the wiring here.
echo ""
echo "[ 8/9 ] Running smoke tests..."
npx ctg smoke --network "$NETWORK" --source "$SOURCE"

# ── 9. Generate bindings + final status ──────────────────────────────────────
echo ""
echo "[ 9/9 ] Generating TypeScript bindings..."
npm run caatinga:generate

echo ""
echo "        Contract status:"
npm run contracts:status

echo ""
echo "========================================"
echo " All steps passed. Start the dev server:"
echo "   npm run dev"
echo "========================================"
