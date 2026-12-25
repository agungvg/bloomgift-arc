#!/usr/bin/env python3
"""Live Arc Testnet evidence: chain, block, gas, USDC ERC-20 face. Read-only."""
import json, urllib.request, datetime
RPC = "https://rpc.testnet.arc.io"
USDC = "0x3600000000000000000000000000000000000000"
def rpc(method, params=[]):
    req = urllib.request.Request(RPC, data=json.dumps(
        {"jsonrpc": "2.0", "id": 1, "method": method, "params": params}).encode(),
        headers={"content-type": "application/json", "user-agent": "bloomgift-evidence/1.0"})
    return json.load(urllib.request.urlopen(req, timeout=20))["result"]
def call(to, data): return rpc("eth_call", [{"to": to, "data": data}, "latest"])
def dec_str(hexs):
    b = bytes.fromhex(hexs[2:]); n = int.from_bytes(b[32:64], "big")
    return b[64:64+n].decode()
ev = {
  "ts_utc": datetime.datetime.now(datetime.timezone.utc).isoformat(),
  "rpc": RPC,
  "chainId": int(rpc("eth_chainId"), 16),
  "block": int(rpc("eth_blockNumber"), 16),
  "gasPrice_gwei": int(rpc("eth_gasPrice"), 16) / 1e9,
  "usdc_erc20": USDC,
  "usdc_symbol": dec_str(call(USDC, "0x95d89b41")),       # symbol()
  "usdc_decimals": int(call(USDC, "0x313ce567"), 16),     # decimals()
  "usdc_code_bytes": (len(rpc("eth_getCode", [USDC, "latest"])) - 2) // 2,
}
ev["transfer_fee_usd_est"] = round(ev["gasPrice_gwei"] * 21000 / 1e9, 6)
print(json.dumps(ev, indent=2))
assert ev["chainId"] == 5042002 and ev["usdc_symbol"] == "USDC" and ev["usdc_decimals"] == 6
print("OK: Arc Testnet live, USDC is native gas + 6-dec ERC-20 face")
