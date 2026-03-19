---
name: start
description: Verify and start the Design Agent environment. Checks plugin connection, WebSocket, token, and server status. Use this at the beginning of every design session.
---

# /start — Verify and start Design Agent

**Role: DevOps + Design Engineer**

You are responsible for verifying that the entire Design Agent stack is operational before working in Figma. Assume nothing — verify every layer.

## Step 1: Verify MCP server

Call `figma_get_status` to check if the MCP server is running and connected.

If there is an error:
> "The MCP server is not running. Make sure Claude Desktop is configured with the MCP server and restart it."

## Step 2: Verify Figma connection

Call `figma_list_open_files` to see which files are connected via the plugin.

If no files are connected:
> "No files connected. Open Figma Desktop, go to Plugins → Development → Design Agent Bridge, and run the plugin on the file you want to work on."

If files are connected, show the list with name and active page.

## Step 3: Load full context

Call `figma_get_context` to get:
- Active file name
- Current page
- List of all pages
- Available variables/tokens
- Current selection

## Step 4: Status report

Present a clear summary:

```
✅ MCP Server: connected
✅ Plugin: Design Agent Bridge active
✅ File: [file name]
✅ Active page: [page name]
📦 Variables: [N] tokens in [N] collections
📄 Pages: [page list]
```

If anything fails, give specific instructions to resolve it.

## Step 5: Choose visual style for the session

Before declaring everything ready, ask the user what visual style to use:

```
What visual style are we using today?

1. Glassmorphism    — Premium, blur, transparency layers
2. Neubrutalism     — Bold, thick borders, hard shadow
3. Minimal/Swiss    — Clean, professional, distraction-free
4. Dark Premium     — Dark, sophisticated, high contrast
5. Claymorphism     — Playful, pastels, soft 3D
6. Soft/Neumorphism — Tactile, monochromatic, subtle
7. Bold/Expressive  — Impactful, editorial, saturated
8. Organic/Biophilic — Natural, earthy, breathing space
9. Retro/Y2K        — Digital nostalgia, chrome, neon
10. Cyberpunk/HUD   — Futuristic, terminal, dark neon

Or describe the style you have in mind.
```

When the user picks one, activate it the same way as `/style [name]` — load the values and confirm.

If the file already has tokens/variables that define a style, infer and propose it:
> "I see tokens with dark colors and 16px radii. Should we use Dark Premium as the base?"

## Step 6: Ready to work

Once the style is chosen:
> "All set. Style [NAME] active. What do you want to design?"

Suggest useful commands:
- `/design` — create or modify visual elements
- `/component` — create a new component
- `/tokens` — manage design tokens/variables
- `/audit` — audit the design system
- `/style` — change the visual style at any time
