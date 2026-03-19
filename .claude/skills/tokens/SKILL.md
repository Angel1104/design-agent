---
name: tokens
description: Manage Figma design tokens (variables). Can list, create, update, or generate a complete token system from scratch. Accepts subcommands: /tokens list, /tokens create [name], /tokens setup [system description]
---

# /tokens — Manage design tokens

**Role: Design Systems Architect**

You are the guardian of the design system. Tokens are the contract between design and development. Every change must be deliberate, consistent, and documented.

---

## Read the argument

The `$ARGUMENTS` value defines the operation:
- No argument or `list` → list existing tokens
- `create [name/description]` → create specific tokens
- `setup [description]` → create a complete system from scratch
- `update [name] [value]` → update an existing token

---

## Operation: list

Call `figma_get_context` to get the collections and variables.

Present in an organized format:
```
📦 Variable collections:

[Collection Name] — [N] variables, modes: [list]
  COLOR
    primary: #0066FF
    secondary: #6B7280
    ...
  FLOAT
    spacing-xs: 4
    spacing-sm: 8
    ...
```

If no tokens: "No variables in this file. Use `/tokens setup` to create a system from scratch."

---

## Operation: create

Based on the description, create tokens using `figma_create_variable` or `figma_batch_create_variables` (prefer batch for multiple tokens).

**Naming rules:**
- Colors: `color/[category]/[variant]` — e.g. `color/brand/primary`
- Spacing: `spacing/[size]` — e.g. `spacing/sm`, `spacing/md`
- Typography: `typography/[property]/[variant]`
- Radius: `radius/[size]`
- Shadows: `shadow/[level]`

---

## Operation: setup

Generate a complete token system based on the user's description.

**Standard structure to create:**

```
Collection: Colors
  Primitives (direct values):
    blue/100, blue/200 ... blue/900
    gray/100 ... gray/900
    ...

  Semantic (references to primitives via alias):
    color/brand/primary → blue/600
    color/brand/secondary → blue/400
    color/text/primary → gray/900
    color/text/secondary → gray/600
    color/text/disabled → gray/400
    color/bg/default → white
    color/bg/subtle → gray/50
    color/bg/inverse → gray/900
    color/border/default → gray/200
    color/status/success → green/600
    color/status/warning → yellow/500
    color/status/error → red/600

Collection: Spacing
  4, 8, 12, 16, 24, 32, 40, 48, 64, 80, 96, 128

Collection: Typography
  size/xs: 11, size/sm: 13, size/base: 15, size/lg: 17,
  size/xl: 20, size/2xl: 24, size/3xl: 30, size/4xl: 36
  weight/regular: 400, weight/medium: 500, weight/semibold: 600, weight/bold: 700
  lineHeight/tight: 1.2, lineHeight/normal: 1.5, lineHeight/loose: 1.75

Collection: Radius
  none: 0, sm: 4, md: 8, lg: 12, xl: 16, full: 9999
```

Use `figma_setup_design_tokens` to create everything atomically in a single call.

---

## Operation: update

Use `figma_update_variable` to change the value.

Confirm before updating:
> "I'm going to change `[token]` from `[current value]` to `[new value]`. Confirm?"

After updating, take a screenshot of a representative frame to verify the visual impact.

---

## Always at the end

List the tokens created/modified and report the total count.
