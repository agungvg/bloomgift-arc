# Circle Developer Grant — DRAFT (DO NOT SUBMIT without Lyso review)

Program verified live 2026-12-25 at https://www.circle.com/grant :
- $10,000–$100,000 USDC, most grants $10,000–$20,000; $25k+ needs traction.
- Rolling, no deadline; apply via grants portal (Questbook).
- Minimum bar: (1) working product, not idea/deck; (2) technical roadmap
  showing Circle products + Arc; (3) ≥1 Circle integration demonstrable on video.
- Arc must be / become the USDC settlement layer; Circle products
  (USDC, Wallets, CCTP, Nanopayments, Gateway) core building blocks.
- Priority areas include peer-to-peer payments + agentic economic activity.
- Milestone-based disbursement; initial review → finalist technical review
  (Circle Ventures/Product/BD) → milestone design → paid per milestone.

## Ask: $15,000 USDC (inside the typical $10–20k band)

## Project: BloomGift
Consumer USDC gifting game on Arc. Sender plants a gift ($0.10–$20) into
escrow; recipient opens a share link and reveals a blind bloom
(Sprout/Bloom/Golden rarity, cosmetic) and claims. No wallet or gas token
needed to receive — Arc's USDC-as-gas + sub-second finality make a $0.10
gift economically real.

Working today: playable web app (guest mode, mobile), BloomGift.sol escrow
contract (7/7 Foundry tests), live Arc Testnet reads in the UI
(chain 5042002, ~$0.0005 fees), demo video, open-source repo.
Honest gap at draft time: contract deploy to Arc Testnet pending one
Circle-faucet claim (reCAPTCHA step); deploy script is one command.

## Milestones
1. **Arc Testnet live end-to-end — $4,000** (weeks 1–3)
   Contract deployed + verified on Arc Testnet; plant/claim from the web UI
   with a real wallet; gift-link claim flow; public metrics page
   (gifts planted/claimed, median claim time). Video demo of the Circle
   integration (USDC escrow + claim on Arc).
2. **Circle Wallets + CCTP — $6,000** (weeks 4–8)
   Recipient one-tap Circle Wallet creation on claim (email/social, no seed
   phrase); CCTP so gifts planted from Base/Ethereum USDC bloom on Arc;
   sender unified balance via Gateway. Target: 500 testnet gifts,
   100 unique claimants, claim completion rate reported publicly.
3. **Mainnet readiness + growth loop — $5,000** (weeks 9–12)
   Arc mainnet (chain 5042) deployment with audited escrow params, daily
   streak/quest loop, share-card virality, Nanopayments micro-gift tier
   ($0.01). Target: 1,000 mainnet gifts in first month or honest post-mortem
   with funnel data.

## Why us / traction plan
Solo builder shipping consumer crypto games; distribution via share-link
virality (every gift is an invite), X share cards, streaks. Metrics reported
per milestone; no token, no speculation — pure USDC utility.

## Risks stated plainly
Rarity is cosmetic (no gambling: amount never varies, no purchase of odds).
Claim-code links are bearer instruments — mitigated by expiry + refund,
optional recipient binding in milestone 2. Testnet today; mainnet only
after milestone 2 review.
