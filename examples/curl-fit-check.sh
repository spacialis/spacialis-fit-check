#!/usr/bin/env bash
# Verified live read-only smoke test against Spacialis MCP & Actions endpoints ($0, noauth)
set -euo pipefail

echo "=== 1. MCP tools/list ==="
curl -sS https://spacialis.com/api/mcp \
  -H "Content-Type: application/json" \
  -H "Accept: application/json, text/event-stream" \
  -d '{"jsonrpc":"2.0","id":1,"method":"tools/list","params":{}}' | head -c 400
echo -e "\n"

echo "=== 2. Actions search_catalog (sofas <= 88in) ==="
curl -sS https://spacialis.com/api/actions/search_catalog \
  -H "Content-Type: application/json" \
  -d '{"category":"sofa","maxWidthIn":88,"limit":2}' | head -c 500
echo -e "\n"

echo "=== 3. Actions fit_check (67in sofa, 11x13ft room, 32in doorway) ==="
curl -sS https://spacialis.com/api/actions/fit_check \
  -H "Content-Type: application/json" \
  -d '{"product":"urbannatural:9461212709122","room":{"width":132,"depth":156,"unit":"in"},"doorWidth":32,"otherPieces":[]}'
echo ""
