#!/usr/bin/env bash
# Deploy BloomGift to Arc Testnet (chain 5042002). Testnet only — never mainnet.
# Prereq: deployer funded with test USDC from https://faucet.circle.com
#   (select USDC + Arc Testnet; 20 USDC per 2h; reCAPTCHA, no account)
# Key lives OUTSIDE the repo at ~/.bloomgift-deployer.json (mode 600).
set -euo pipefail
cd "$(dirname "$0")/.."
RPC=https://rpc.testnet.arc.io
KEY=$(python3 -c "import json;d=json.load(open('$HOME/.bloomgift-deployer.json'));print(d[0]['private_key'] if isinstance(d,list) else d['private_key'])")
ADDR=$(cast wallet address --private-key "$KEY")
BAL=$(cast balance "$ADDR" --rpc-url "$RPC")
echo "deployer $ADDR balance(wei-like,18dec USDC) $BAL"
if [ "$BAL" = "0" ]; then
  echo "UNFUNDED: claim test USDC at https://faucet.circle.com for $ADDR then re-run."
  exit 2
fi
forge create contracts/BloomGift.sol:BloomGift --rpc-url "$RPC" --private-key "$KEY" --broadcast \
  | tee docs/deploy-output.txt
echo "Next: set BLOOMGIFT_CONTRACT env on Vercel + record address in README/EVIDENCE."
