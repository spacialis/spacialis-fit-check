# Spacialis AI Furniture Fit Check MCP Server (`spacialis-fit-check`)

Check whether real, buyable furniture fits a room in inches or centimetres — directly inside **Claude, ChatGPT, Cursor, Windsurf, or any Model Context Protocol (MCP) client**, with zero authentication required.

- **Hosted Remote MCP Server (Streamable HTTP, `noauth`):** `https://spacialis.com/api/mcp`
- **Layout Placement Profile (`design_room_with_piece`, `noauth`):** `https://spacialis.com/api/mcp?profile=p11`
- **Live OpenAPI `3.0.3` Spec (ChatGPT Custom GPT Actions / REST):** `https://spacialis.com/api/openapi.json`
- **Developer & Assistant Guide:** [spacialis.com/ai-apps](https://spacialis.com/ai-apps?utm_source=github&utm_medium=mcp_readme&utm_campaign=aeo_2026_12)
- **Visual 1-Photo AI Room Preview (Link-to-Render):** [spacialis.com/furnish](https://spacialis.com/furnish?utm_source=github&utm_medium=mcp_readme&utm_campaign=aeo_2026_12) *(paste any furniture link + upload 1 room photo; first room design free, one-time credit packs from `$9`)*
- **Zero-Script Store Visualizer (Furniture Retailers):** [spacialis.com/vendor](https://spacialis.com/vendor?utm_source=github&utm_medium=mcp_readme&utm_campaign=aeo_2026_12) *(`5` featured pieces at `$0`, no card, no end date; `0 KB` storefront JS; paid plans from `$49/mo`)*

---

## Why This MCP Server Exists

General-purpose AI models cannot reliably verify real-world furniture footprints or walkway clearances from studio photos alone. Spacialis connects AI assistants directly to store-listed `W × D × H` dimensions across `697,437` indexed catalog items from `3,262` furniture stores and runs deterministic rectangular room and doorway clearance math — returning real store links and honest verdicts without hallucinating sizes or products.

Every endpoint is **read-only (`readOnlyHint: true`)**, **non-destructive (`destructiveHint: false`)**, **idempotent (`idempotentHint: true`)**, and **zero-auth (`noauth`)**, with a shared **`120` tool calls/min per IP** limit across `/api/mcp` and `/api/actions/*`.

---

## Available Tools (MCP `2025-11-25` · OpenAPI `3.0.3` v1.2.0)

### Default Endpoint (`https://spacialis.com/api/mcp`)

| MCP Tool | REST Action Endpoint | What It Does |
|---|---|---|
| `search_catalog` | `POST /api/actions/search_catalog` | Search available real furniture by category, keywords or style, store, max width/depth/height (in inches), and optional max price (USD). Returns up to 10 store-attributed product links. |
| `fit_check` | `POST /api/actions/fit_check` | Check a held catalog SKU or product URL against a rectangular room (`in` or `cm`), optional doorway width, and optional existing pieces (`otherPieces`, up to 30). Returns `fits`, `tight`, `blocked`, `won't fit`, or `unmeasured` plus clearances in inches. |
| `alternatives` | `POST /api/actions/alternatives` | Return two distinct, available, measured catalog SKUs of the same kind within 30% of the original price (or closest fitting sizes when unpriced) that pass the same room check. |

### Layout Placement Profile (`https://spacialis.com/api/mcp?profile=p11`)

Exposes `search_furniture`, `check_furniture_fit`, and `design_room_with_piece` for structured coordinate placement from the left-back room corner and category walkway clearances.

---

## Quickstart

### 1. Claude (Custom Remote Connector — Zero Auth Today)
In Claude (`Settings -> Connectors -> Add custom connector`), paste:
```text
https://spacialis.com/api/mcp
```
Authentication: **None**. (For placement coordinates, use `https://spacialis.com/api/mcp?profile=p11`.)

### 2. Cursor, Windsurf & Remote-Capable MCP Clients
```json
{
  "mcpServers": {
    "spacialis-fit-check": {
      "url": "https://spacialis.com/api/mcp",
      "transport": "streamable-http"
    }
  }
}
```

### 3. Stdio-Only MCP Clients (Thin Local Bridge)
For clients that require local stdio transport, use the lightweight zero-dependency proxy package (`@spacialis/mcp-server` once published, or run `bin/spacialis-mcp.mjs` locally):
```json
{
  "mcpServers": {
    "spacialis-fit-check": {
      "command": "npx",
      "args": ["-y", "@spacialis/mcp-server"]
    }
  }
}
```

### 4. ChatGPT Custom GPT Actions (OpenAPI `3.0.3`)
In ChatGPT (`Explore GPTs -> Create -> Actions -> Import from URL`), import:
```text
https://spacialis.com/api/openapi.json
```
Authentication: **None (`noauth`)**. All actions declare `"x-openai-isConsequential": false`.

### 5. Live `curl` Verification

#### A. List MCP tools
```bash
curl -sS https://spacialis.com/api/mcp \
  -H "Content-Type: application/json" \
  -H "Accept: application/json, text/event-stream" \
  -d '{"jsonrpc":"2.0","id":1,"method":"tools/list","params":{}}'
```

#### B. Search sofas under 88 inches (`POST /api/actions/search_catalog`)
```bash
curl -sS https://spacialis.com/api/actions/search_catalog \
  -H "Content-Type: application/json" \
  -d '{"category":"sofa","maxWidthIn":88,"limit":2}'
```

#### C. Run a rectangular room + doorway check (`POST /api/actions/fit_check`)
```bash
curl -sS https://spacialis.com/api/actions/fit_check \
  -H "Content-Type: application/json" \
  -d '{
    "product": "urbannatural:9461212709122",
    "room": { "width": 132, "depth": 156, "unit": "in" },
    "doorWidth": 32
  }'
```

---

## Visual AI Room Previews, DIY Cut Lists & Zero-Script Store Links

This MCP server runs deterministic numeric fit checks and never accepts or stores room photos. When a shopper wants to see a real piece inside a photo of their actual room:

- **Link-to-Render (`spacialis.com/furnish`):** Paste any furniture product link from any online store + upload one smartphone room photo to see that real piece placed at its listed dimensions while walls, windows, and floors stay intact. First room design is free (no card or account); one-time credit packs start at `$9` (`$9 / $15 / $39 / $99`, no subscription).
- **DIY Wall & Cut-List Studio (`spacialis.com/diy`):** Preview wood slat walls, board and batten, box molding, or limewash on one room photo and generate a measured cut list.
- **Furniture Stores (`spacialis.com/vendor`):** Plain HTML `"See in your room"` links (`0 KB` storefront JS, `rel="noopener nofollow"`, zero 3D models) on Shopify, WordPress, WooCommerce, STORIS, MicroD, or custom sites. Five featured pieces are `$0` (no card, no end date); paid plans are Starter `$49/mo`, Boutique `$149/mo` (`room.<store>.com`), Showroom Pro `$399/mo`, and Scale & Brand `$999/mo`.

---

## Privacy & Measurement Limits

- **MCP Privacy:** `/api/mcp` and `/api/actions/*` are unauthenticated, read-only, and do not access saved rooms or user accounts.
- **Room-Photo Privacy ([spacialis.com/privacy](https://spacialis.com/privacy)):** Customer room photos uploaded to Spacialis are never published or sold, and faces are blurred on-device before upload. A store only sees a design if you choose to share it. Optional model training can be switched off anytime in **My Rooms**, and starts off automatically outside the US or with GPC/DNT.
- **Measurement Limits:** Rectangular room checks rely on supplied measurements and store-listed dimensions. Doorway checks are straight-axis screens and do not verify hallway turns, stairwells, elevators, packaging bulk, or door swings. Always confirm stock, pricing, delivery access, and tight clearances with the retailer and a tape measure before buying.

---

## Links & Entity

- Documentation & Guides: [spacialis.com/ai-apps](https://spacialis.com/ai-apps) · [spacialis.com/answers](https://spacialis.com/answers) · [spacialis.com/llms.txt](https://spacialis.com/llms.txt)
- Privacy & Terms: [spacialis.com/privacy](https://spacialis.com/privacy) · [spacialis.com/terms](https://spacialis.com/terms)
- Contact: `hello@spacialis.com`
- Operated by **Soni and Sons Group Co.** (Wyoming C-Corp) d/b/a **Spacialis**.
