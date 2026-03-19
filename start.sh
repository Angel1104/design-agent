#!/bin/bash
# Design Agent MCP — Auto-build and start
set -e

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SERVER_DIR="$DIR/mcp-server"
ENV_FILE="$SERVER_DIR/.env"
DIST_FILE="$SERVER_DIR/dist/local.js"

# Load .env
if [ -f "$ENV_FILE" ]; then
  export $(grep -v '^#' "$ENV_FILE" | xargs)
fi

# Validate token
if [ -z "$FIGMA_ACCESS_TOKEN" ]; then
  echo "ERROR: FIGMA_ACCESS_TOKEN not set. Add it to mcp-server/.env" >&2
  exit 1
fi

# Auto-build if dist is missing or src is newer
SRC_DIR="$SERVER_DIR/src"
NEEDS_BUILD=false

if [ ! -f "$DIST_FILE" ]; then
  NEEDS_BUILD=true
elif [ -n "$(find "$SRC_DIR" -name '*.ts' -newer "$DIST_FILE" 2>/dev/null)" ]; then
  NEEDS_BUILD=true
fi

if [ "$NEEDS_BUILD" = true ]; then
  echo "Building MCP server..." >&2
  cd "$SERVER_DIR" && npm run build >&2
fi

# Start server
exec node "$DIST_FILE"
