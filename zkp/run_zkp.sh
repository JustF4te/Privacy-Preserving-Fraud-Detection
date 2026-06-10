#!/bin/bash
set -e

if ! command -v snarkjs > /dev/null 2>&1; then
    echo "Error: snarkjs is not installed."
    echo "Install it using: npm install -g snarkjs"
    exit 1
fi

echo "Running ZKP verification..."

BANK_A_EXPECTED="$1"
BANK_B_EXPECTED="$2"

cd zkp

echo "Generating Bank A witness and proof..."
node risk_score_js/generate_witness.js risk_score_js/risk_score.wasm bankA_input.json bankA_witness.wtns
snarkjs groth16 prove risk_score_final.zkey bankA_witness.wtns bankA_proof.json bankA_public.json

echo "Generating Bank B witness and proof..."
node risk_score_js/generate_witness.js risk_score_js/risk_score.wasm bankB_input.json bankB_witness.wtns
snarkjs groth16 prove risk_score_final.zkey bankB_witness.wtns bankB_proof.json bankB_public.json

echo "Verifying Bank A proof..."
snarkjs groth16 verify verification_key.json bankA_public.json bankA_proof.json

echo "Verifying Bank B proof..."
snarkjs groth16 verify verification_key.json bankB_public.json bankB_proof.json

BANK_A_RISK=$(node -e "console.log(require('./bankA_public.json')[0])")
BANK_B_RISK=$(node -e "console.log(require('./bankB_public.json')[0])")

if [ "$BANK_A_RISK" != "$BANK_A_EXPECTED" ]; then
  echo "Bank A ZKP risk mismatch. Expected $BANK_A_EXPECTED but proof output was $BANK_A_RISK"
  exit 1
fi

if [ "$BANK_B_RISK" != "$BANK_B_EXPECTED" ]; then
  echo "Bank B ZKP risk mismatch. Expected $BANK_B_EXPECTED but proof output was $BANK_B_RISK"
  exit 1
fi

echo "ZKP verification passed."
echo "Bank A proved risk score: $BANK_A_RISK"
echo "Bank B proved risk score: $BANK_B_RISK"
