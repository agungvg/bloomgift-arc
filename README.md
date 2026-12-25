# BloomGift 🌸

**Gift USDC. Watch it bloom.**

Send a gift link. Your friend opens a blind bloom — Sprout (70%), Bloom (25%),
or Golden (5%) — and the money is theirs. No wallet to start, no gas token to
buy: on **Arc**, USDC *is* the gas.

![BloomGift](og.png)

## Play in 10 seconds
**Live: https://agungvg.github.io/bloomgift-arc/**

Open the live site, pick $0.10 / $1 / $5 / $20, tap **Plant this gift**.
Guest mode runs on test USDC with no monetary value. The reveal — pack shake,
coin arc, plant growing, golden rays, confetti — is the product: gifting that
feels like a game, settling like money.

## Why Arc + Circle
- **Arc is the settlement layer**: gifts escrow and claim in native USDC;
  fees are paid in the same USDC, finality is deterministic and sub-second.
- **USDC dual face handled**: native balance is 18-decimal, the ERC-20 face at
  `0x3600000000000000000000000000000000000000` is 6-decimal. The contract uses
  native value; the UI reads the ERC-20 face for display.
- **Roadmap integrations** (grant milestones): Circle Wallets (one-tap
  recipient accounts), CCTP (plant on Base, bloom on Arc), Gateway (unified
  sender balance), Nanopayments ($0.01 micro-gifts).

## Contract
`contracts/BloomGift.sol` — `plant(codeHash, ttl, note)` escrows native USDC
against `keccak256(claimCode)`; `claim(id, code)` pays the opener;
`refund(id)` returns unopened gifts after expiry. Rarity is cosmetic and
derived from the committed hash (never `block.prevrandao`, disabled on Arc);
it never changes the amount.

```bash
forge test -vv            # 7/7 passing
python3 scripts/arc-evidence.py   # live Arc Testnet reads
./scripts/deploy.sh       # Arc Testnet deploy (needs faucet USDC, see below)
```

## Arc Testnet evidence
Live reads (2026-12-25, `docs/arc-evidence.json`): chainId **5042002**,
block **79,172,552**, gas **25 gwei** (~$0.0005/transfer, paid in USDC),
USDC ERC-20 `symbol=USDC, decimals=6`. The site header reads the chain live
via `/api/arc`.

Deploy status: **pending faucet**. The deployer
`0x8373Ab9948bD4Dd4A90945b90c06ad1F256F3FF2` needs test USDC from
https://faucet.circle.com (USDC + Arc Testnet, reCAPTCHA, 20 USDC/2h), then
`./scripts/deploy.sh` deploys in one command. Testnet only — no mainnet
funds are touched by this repo.

## Structure
- `index.html` — playable guest hero (single file, no build step)
- `api/arc.js` — Vercel serverless live Arc reads
- `contracts/` + `test/` — Foundry contract + 7 tests
- `docs/` — screenshots, demo video, evidence, grant draft

Built for the Circle Developer Grants program (Arc). Grant draft:
`docs/GRANT-DRAFT.md` — **not submitted**.
