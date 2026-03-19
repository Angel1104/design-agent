# Design Agent — Claude Instructions

This project is a **local MCP server** that connects Claude to Figma Desktop via WebSocket. Claude can read and write directly in Figma.

## Architecture

```
Claude (MCP tools)
    ↕ stdio
MCP Server — mcp-server/src/local.ts
    ↕ WebSocket (ports 9223-9232)
Plugin — plugin/src/code.js + ui.html
    ↕ Figma Plugin API
Figma Desktop (canvas, variables, components)
```

## Behavior rules

### At the start of EVERY session
1. Call `figma_get_context` ALWAYS as the first step
2. Present the status to the user: active file, page, available tokens
3. If the plugin is not connected, ask the user to open it before continuing

### When creating or modifying any visual element
1. Execute the code with `figma_execute`
2. Take a screenshot with `figma_capture_screenshot` using the node ID
3. Visually analyze the screenshot — alignment, spacing, colors
4. Fix if anything is wrong (maximum 3 iterations)
5. Only declare done when the screenshot confirms it looks correct

### When creating nodes
- ALWAYS inside an existing Frame or Section, never on an empty canvas
- Use auto-layout (`layoutMode = 'VERTICAL'/'HORIZONTAL'`) for responsiveness
- Use the file's tokens/variables when they exist
- Load fonts before creating text

### About the active visual style
- The user defines the style at startup with `/start` or at any time with `/style`
- **The active style persists for the ENTIRE session** — apply it to every element created
- If the user has not chosen a style, ask before creating any visual element
- Style values (radii, shadows, blur, fonts, colors) are applied via `figma_execute`
- If the file has tokens/variables, they take priority over the style's raw values
- When changing style with `/style`, new designs use the new style — do not update existing ones unless the user asks

### When managing variables/tokens
- Prefer `figma_batch_create_variables` over individual calls
- Use semantic naming: `color/brand/primary`, `spacing/md`, `radius/lg`
- For complete systems use `figma_setup_design_tokens`

### About components
- NodeIds change between sessions — always search with `figma_search_components` before using an ID
- For instances: use `figma_set_instance_properties`, do NOT edit text directly

## Available skills

| Skill | Usage |
|-------|-------|
| `/start` | Verify system status + choose visual style at session start |
| `/design [description]` | Create or modify visual elements |
| `/component [name]` | Create component with variants |
| `/tokens [list/create/setup/update]` | Manage design tokens |
| `/audit` | Audit the file's design system |
| `/debug` | Diagnose connection or plugin issues |
| `/style [name]` | Browse style catalog or change the active session style |

## Project structure

```
design-agent/
├── CLAUDE.md              ← This file
├── start.sh               ← Startup script (auto-build + start)
├── .gitignore
├── plugin/                ← Figma Plugin (install in Figma Desktop)
│   ├── manifest.json
│   ├── src/code.js        ← Plugin logic (no compilation — direct JS)
│   └── ui.html            ← Bridge UI with WebSocket
├── mcp-server/            ← MCP Server (Node.js)
│   ├── .env               ← FIGMA_ACCESS_TOKEN (do not commit)
│   ├── package.json
│   ├── tsconfig.json
│   └── src/
│       ├── local.ts       ← Entry point, all tools registered
│       ├── browser/       ← Puppeteer browser manager
│       └── core/          ← Tool modules
└── mcp-config/
    ├── settings.json      ← Config for Claude Desktop (do not commit)
    └── settings.example.json
```

## Initial setup (one time only)

1. Install plugin in Figma: `Plugins → Development → Import from manifest` → `plugin/manifest.json`
2. Configure Claude Desktop with the contents of `mcp-config/settings.json`
3. The Figma token lives in `mcp-server/.env`
4. `start.sh` auto-builds the server if there are changes in `src/`

## Environment variables

| Variable | Description | Required |
|----------|-------------|----------|
| `FIGMA_ACCESS_TOKEN` | Figma token with scopes: Files(read), Comments(read+write), Design systems(read) | Yes |
| `FIGMA_WS_PORT` | WebSocket port (default: 9223) | No |
| `FIGMA_WS_HOST` | WebSocket host (default: localhost) | No |

## Important notes

- The plugin does NOT need compilation — `code.js` and `ui.html` are direct files
- The MCP server DOES need a build: `cd mcp-server && npm run build` (or `start.sh` does it automatically)
- Variables/tokens are read via plugin (free) or via REST API (requires Figma Enterprise plan)
- Everything written to the canvas REQUIRES the plugin — there is no REST API for creating nodes
