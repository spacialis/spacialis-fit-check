# Spacialis Fit Check MCP Server (`spacialis-fit-check`)

Check whether real furniture fits a room in inches or centimetres — directly from ChatGPT, Claude, Cursor, or any Model Context Protocol (MCP) client.

- **Assistant & Developer Overview (Indexable Landing Page):** [spacialis.com/ai-apps](https://spacialis.com/ai-apps?utm_source=github&utm_medium=mcp_readme&utm_campaign=chatgpt_rank1)
- **Hosted MCP Endpoint (Streamable HTTP, zero auth):** `https://spacialis.com/api/mcp`
- **OpenAPI 3.1.0 Spec (ChatGPT Actions / REST):** `https://spacialis.com/api/openapi.json`
- **Visual 1-Photo Room Preview (Shoppers):** [spacialis.com](https://spacialis.com/?utm_source=github&utm_medium=mcp_readme&utm_campaign=chatgpt_rank1) *(first render free — no card or account needed)*
- **Zero-Script Store Links (Furniture Retailers):** [spacialis.com/vendor](https://spacialis.com/vendor?utm_source=github&utm_medium=mcp_readme&utm_campaign=chatgpt_rank1) *(5 featured pieces at $0, no card, no end date)*

---

## Why This Exists

General-purpose language models cannot reliably check physical furniture clearances from studio product photos alone. Spacialis connects assistants directly to store-listed `W × D × H` dimensions across real furniture catalogs (`3,263` stores, `705,000+` SKUs indexed) and runs deterministic 3D footprint and clearance checks without inventing dimensions or hallucinating products.

Every tool is **read-only**, **idempotent**, and **zero-auth (`noauth`)** with a shared **`120` tool calls/min per IP** limit across `/api/mcp` and `/api/actions/*`.

---

## Available Tools (`OpenAPI v1.2.0` · MCP `2025-11-25`)

| Tool | REST Action Endpoint | What It Does |
|---|---|---|
| `search_catalog` | `POST /api/actions/search_catalog` | Search catalog furniture by category, keyword/style, store, max width/depth/height (in inches), and optional max price (USD, when listed price is current). Returns up to 10 store-attributed links. |
| `fit_check` | `POST /api/actions/fit_check` | Check a held catalog SKU or product URL against a rectangular room (`in` or `cm`), optional doorway width, and up to 30 existing room pieces (`x/y` centers). Returns `fits`, `tight`, `blocked`, `won't fit`, or `unmeasured` plus clearances in inches. |
| `alternatives` | `POST /api/actions/alternatives` | Return two distinct, measured, in-catalog alternatives of the same kind (within 30% of original price when priced, or closest fitting sizes when unpriced) that pass the same room check. Never fabricates substitutes. |

---

## Quickstart

### 1. Connect via MCP (`Claude Desktop`, `Cursor`, `Windsurf`, MCP Clients)

Add the remote Streamable HTTP endpoint to your MCP client configuration:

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

### 2. Connect via ChatGPT Actions (OpenAPI 3.1.0)

In ChatGPT (`Explore GPTs -> Create -> Actions -> Import from URL`), import:

```text
https://spacialis.com/api/openapi.json
```

Authentication: **None (`noauth`)**. CORS is enabled for `https://chatgpt.com` and `https://claude.ai`.

### 3. Test With `curl` (Verified Live Examples)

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

#### C. Run a live room + doorway check (`POST /api/actions/fit_check`)
```bash
curl -sS https://spacialis.com/api/actions/fit_check \
  -H "Content-Type: application/json" \
  -d '{
    "product": "urbannatural:9461212709122",
    "room": { "width": 132, "depth": 156, "unit": "in" },
    "doorWidth": 32,
    "otherPieces": []
  }'
```

Example live response (`POST /api/actions/fit_check` returns `content` + `structuredContent`; excerpt catching a `41"` high sofa failing a `32"` doorway screen by `-9"`):
```json
{
  "structuredContent": {
    "product": {
      "sku": "urbannatural:9461212709122",
      "title": "Sarasota A Series Sofa (67\") in Umbria Moss",
      "kind": "sofa",
      "store": "Urban Natural Home"
    },
    "verdict": "won't fit",
    "rotation": 0,
    "dimensionsIn": { "width": 67, "depth": 43, "height": 41 },
    "clearancesIn": {
      "left": 32.5,
      "right": 32.5,
      "front": 113,
      "back": 0,
      "doorway": -9,
      "walkway": 113
    },
    "collision": false,
    "limitation": "Rectangular room; the reported placement and right-angle orientations only. Clearances use supplied measurements and listed dimensions. Doorway is a straight-axis screen, not delivery clearance; packaging, stairs, turns, door swing and installation are not verified. Confirm price, stock and delivery with the store."
  }
}
```

---

## Visual Room Previews & Zero-Script Store Links

This MCP server checks numeric dimensions and clearances without requiring photos. When a shopper wants to **visually preview a real furniture piece inside a photo of their own room**:

- **Consumers:** Upload one ordinary smartphone photo at [spacialis.com](https://spacialis.com/?utm_source=github&utm_medium=mcp_readme&utm_campaign=chatgpt_rank1) and paste any furniture link (or browse `3,263` stores). First render is free with no card or account; customer photos stay private and faces are blurred on-device before upload.
- **Furniture Stores (Shopify, WordPress, WooCommerce, Custom Sites):** Add a **zero-script plain HTML link** (`zero <script> tags` on merchant product pages, zero site slowdown, zero tracking on merchant product pages, zero 3D models required) pointing to your hosted `spacialis.com/s/<store>` showroom with `5` featured pieces at `$0` with no card and no end date at [spacialis.com/vendor](https://spacialis.com/vendor?utm_source=github&utm_medium=mcp_readme&utm_campaign=chatgpt_rank1); paid plans expand coverage to the full catalog on `room.<store>.com` with printable showroom QR cards and zero storefront scripts.

---

## Honest Measurement Limits

- Clearances rely on supplied room measurements and store-listed product dimensions.
- Doorway checks are straight-axis screens — they do not verify hallway turns, stairwells, elevator depths, packaging bulk, or door swings.
- Always confirm tight clearances, stock, pricing, and delivery access with the retailer and a tape measure before buying.

---

## Support & Entity

- Documentation & crawler index: [spacialis.com/llms.txt](https://spacialis.com/llms.txt) · [spacialis.com/answers](https://spacialis.com/answers)
- Privacy policy: [spacialis.com/privacy](https://spacialis.com/privacy)
- Contact: `hello@spacialis.com`
- Operated by **Soni and Sons Group Co.** (Wyoming C-Corp) d/b/a **Spacialis**.
