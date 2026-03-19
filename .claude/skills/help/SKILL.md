---
name: help
description: Shows full help for Design Agent — what it is, how to install, how to use, and command examples. Useful for new users or to remember available skills.
---

# /help — Design Agent Help

Show the following information to the user, adapting it based on context (whether there is an active connection or not):

---

## What to show

```
# Design Agent — Help

Claude connected directly to Figma. Design, create components, and manage
tokens using natural language.

---

## Quick setup (if not configured yet)

1. Install dependencies:
   cd mcp-server && npm install

2. Create mcp-server/.env with your Figma token:
   FIGMA_ACCESS_TOKEN=figd_your_token_here
   (Get it at figma.com → Settings → Security → Personal access tokens)
   Permissions: Files (read contents + metadata + comments), Design systems (read)

3. Install the plugin in Figma Desktop:
   Plugins → Development → Import plugin from manifest → plugin/manifest.json

4. Configure Claude Desktop:
   Copy mcp-config/settings.json to:
   ~/Library/Application Support/Claude/claude_desktop_config.json

5. Restart Claude Desktop

---

## How to use

Every session starts with:
  /start → verifies connection and loads context of the active file

Then just ask for what you need in natural language.

---

## Available commands

/start              Verify connection and load active file context
                    Use at the beginning of each session or when switching files

/design [text]      Create or modify visual elements
                    Examples:
                    → /design a hero section with headline and blue CTA button
                    → /design change the header color to black
                    → /design add 24px padding to all cards

/component [name]   Create a component with variants and auto-layout
                    Examples:
                    → /component Button
                    → /component Product card with image, title, and price
                    → /component Input with error, focus, and disabled states

/style [name]       Set or change the visual style for the session
                    Examples:
                    → /style glassmorphism
                    → /style dark premium
                    → /style (no argument to see full catalog)

/tokens [action]    Manage design tokens (Figma variables)
                    Actions:
                    → /tokens list — see all tokens in the file
                    → /tokens setup — create complete system from scratch
                    → /tokens create primary color #0066FF
                    → /tokens update color/brand/primary #0055EE

/audit              Audit the active file's design system
                    Detects: hardcoded colors, accessibility issues,
                    components without tokens, unnamed elements, low contrast

/debug              Diagnose connection or plugin errors
                    Use when: plugin won't connect, a command fails,
                    unexpected behavior occurs

/help               This help

---

## Typical session flow

/start
→ Design a landing page for a finance app
→ /tokens setup blue corporate color system with dark mode
→ /component Button primary, secondary, ghost
→ /audit
→ Fix the contrast issues found by the audit

---

## How it works internally

Claude connects to Figma via a local plugin running in Figma Desktop.
The plugin receives commands via WebSocket and executes them with Figma's Plugin API.
No internet or external services required — everything is local.

Plugin required for: creating nodes, editing, variables (all plans)
Figma token for: reading metadata, components, exporting images, comments

---

## Common issues

Plugin won't connect:
  → Open Figma Desktop → Plugins → Development → Design Agent Bridge
  → The indicator should be green "MCP ready"

Claude can't find the MCP server:
  → Verify claude_desktop_config.json has the design-agent entry
  → Restart Claude Desktop completely

Invalid token:
  → Verify mcp-server/.env has the correct FIGMA_ACCESS_TOKEN
  → The token must start with figd_

For more help: /debug
```

---

## Adapt based on context

If `figma_get_status` shows an active connection, add at the end:

```
---
## Current status
✅ Connected to: [file name]
📄 Active page: [name]

Ready to work. What do you want to do?
```

If no connection, prioritize the Quick setup block and say:
```
⚠️  No active connection with Figma.
Follow the setup steps to connect.
```
