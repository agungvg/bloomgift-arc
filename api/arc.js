// Live Arc Testnet reads for the landing page. No keys, read-only.
const RPC = process.env.ARC_RPC || "https://rpc.testnet.arc.io";
const CONTRACT = process.env.BLOOMGIFT_CONTRACT || null;
async function rpc(method, params = []) {
  const r = await fetch(RPC, {
    method: "POST",
    headers: { "content-type": "application/json" },
    body: JSON.stringify({ jsonrpc: "2.0", id: 1, method, params }),
  });
  const j = await r.json();
  if (j.error) throw new Error(j.error.message);
  return j.result;
}
export default async function handler(req, res) {
  try {
    const [chainId, block, gas] = await Promise.all([
      rpc("eth_chainId"), rpc("eth_blockNumber"), rpc("eth_gasPrice"),
    ]);
    let contractGifts = null;
    if (CONTRACT) {
      const out = await rpc("eth_call", [{ to: CONTRACT, data: "0xed700374" }, "latest"]).catch(() => null);
      contractGifts = out ? parseInt(out, 16) : null;
    }
    res.setHeader("cache-control", "s-maxage=5, stale-while-revalidate=30");
    res.status(200).json({
      chainId: parseInt(chainId, 16),
      block: parseInt(block, 16),
      gasGwei: parseInt(gas, 16) / 1e9,
      contract: CONTRACT,
      usdc: "0x3600000000000000000000000000000000000000",
      ts: new Date().toISOString(),
    });
  } catch (e) {
    res.status(502).json({ error: String(e.message || e) });
  }
}
