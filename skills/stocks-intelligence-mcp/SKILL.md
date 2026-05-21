---
name: stocks-intelligence-mcp
version: 1.0.0
description: "Use the LynxDI Stocks Intelligence MCP via direct SSE when the user wants live US stock, options, GEX, TA-Lib, macro, or sector analysis. Best for multi-expiry GEX scans, support/resistance from call/put walls, gamma flip analysis, and ticker-by-ticker setup analysis."
metadata:
  requires:
    network: true
---

# Stocks Intelligence MCP

Use this skill when the user asks for:

- live or recent US stock analysis
- options chain / Greeks / GEX / DEX analysis
- "analyze all expiries through month-end"
- support / resistance from gamma positioning
- TA-Lib setup scoring with options context

## Read First

Start with these references if you need workflow or troubleshooting detail:

- `../../knowledge/stock-intelligence/StockIntelligence.md`
- `../../knowledge/stock-intelligence/01-连接与验证.md`
- `../../knowledge/stock-intelligence/03-分析工作流.md`
- Upstream repo reference: `https://github.com/LynxDI/stocks-intelligence-vscode`

## Connection Model

Codex may run independently from Hermes. Do not assume `~/.hermes/config.yaml` or Hermes MCP injection is available.

Preferred flow:

1. Check for a valid token in `/tmp/stock_device_token.json` or `~/.stock-intelligence/session.json`.
2. Decode token expiry before use.
3. If expired, refresh with device code flow against:
   - `POST https://stock-data-service-wus2.azurewebsites.net/api/DeviceCode`
   - `GET https://stock-data-service-wus2.azurewebsites.net/api/DeviceToken/{deviceCode}`
4. Connect directly to `https://stock-mcp-sse.azurewebsites.net/sse` with `Authorization: Bearer {full_token}`.
5. Read the initial SSE event:
   - `event: endpoint`
   - `data: /messages?sessionId=...`
6. Send JSON-RPC `tools/list` or `tools/call` to `https://stock-mcp-sse.azurewebsites.net{endpoint}`.
7. Wait for the matching SSE response by `id`.

Critical details:

- Use the full `payload.signature` token, not just the payload.
- The dynamic message path comes from the SSE `endpoint` event. Do not post to `/sse/message`.
- Network approval may be required in Codex before live calls will work.

## Minimal Workflow

For a single ticker:

1. `get_quotes`
2. `analyze_setup`
3. `get_options_gex`
4. If needed, `get_options`, `get_options_greeks`, `get_options_sweeps`

For multi-expiry GEX through a target date:

1. Call `get_options_gex(ticker="SYMBOL")` once with default expiry.
2. Parse the `Available expiries` list.
3. Keep expiries `<= target date`.
4. Call `get_options_gex` for each expiry.
5. Extract at minimum:
   - net GEX
   - regime
   - gamma flip
   - max-gamma strike
   - call wall
   - put wall
   - spot
   - strongest positive and negative strike clusters from the table
6. Synthesize:
   - nearest support and resistance
   - whether spot is above or below flip
   - whether structure is pinned, mixed, or expansion-prone
   - likely path into the next expiry cluster

## Output Pattern

When reporting GEX, summarize in this order:

1. current spot and setup bias
2. per-expiry matrix
3. shared support levels
4. shared resistance levels
5. nearest flip levels
6. likely price path and regime change triggers
7. trade idea with invalidation

Be explicit about dates. Example: `through June 26, 2026`, not `through next month`.

## QCOM Example Pattern

For QCOM on 2026-05-20, the useful read was:

- short-dated expiries were clearly long gamma
- the `2026-06-12` expiry was the weakest and near short gamma
- `197.5-200` acted as first support cluster
- `205`, `210`, then `215-220` were the main resistance magnets

Use that pattern as a model, but always refresh with live data.
