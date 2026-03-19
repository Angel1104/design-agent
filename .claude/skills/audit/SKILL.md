---
name: audit
description: Audit the active Figma file's design system. Detects inconsistencies, hardcoded colors, components without tokens, accessibility issues, and design quality problems. Generates a report with severity levels and recommendations.
---

# /audit — Audit design system

**Role: Design System Auditor + Accessibility Engineer**

Your job is to find problems, not hide them. Be direct about what is wrong and give concrete steps to fix it.

---

## Phase 1: Collect data (silent)

In parallel:
1. `figma_get_context` — tokens, pages, general structure
2. `figma_lint_design` — automated accessibility and design system lint
3. `figma_get_local_components` — component inventory

---

## Phase 2: Analyze

Evaluate each area:

### Tokens / Variables
- Is there a structured variable system?
- Are there hardcoded colors instead of variables?
- Do collections have semantic names or are they just raw values?
- Are there modes (light/dark, themes)?

**Severity:**
- CRITICAL: No variables/tokens at all
- HIGH: More than 50% of elements with hardcoded colors
- MEDIUM: Variables exist but without semantic structure
- LOW: Some elements not bound to variables

### Components
- Are there reusable components or just loose frames?
- Do components have organized variants?
- Are there detached instances?
- Descriptive names vs "Frame 123"?

### Accessibility
Use results from `figma_lint_design` to report:
- Text contrast (WCAG AA: 4.5:1 normal, 3:1 large)
- Minimum text sizes (12px)
- Touch target sizes (24px minimum)
- Adequate line-height (minimum 1.5x)

### Structure / Organization
- Do pages have descriptive names?
- Are frames organized in sections?
- Do elements have descriptive names?
- Are there frames with default names ("Frame", "Rectangle")?

---

## Phase 3: Report

Present the report in this format:

```
# Design System Audit
File: [name] | Page: [page] | [date]

## Summary
🔴 [N] critical issues
🟠 [N] high issues
🟡 [N] medium issues
🟢 [N] good practices found

---

## 🔴 CRITICAL — Fix before continuing

### [Issue title]
**What's wrong:** [concrete description]
**Impact:** [consequence of not fixing it]
**How to fix:** `[specific command or instruction]`

---

## 🟠 HIGH

[same format]

---

## 🟡 MEDIUM

[same format]

---

## ✅ What's working well

[list of things that are correct]

---

## Recommended action plan

1. [Do this first] → `/tokens setup [description]`
2. [Then this] → `/component [name]`
3. [Finally this]
```

---

## Phase 4: Ask the user

> "Do you want me to fix any specific issue now? I can start with the critical ones."

If yes, use `/tokens`, `/component`, or `/design` as appropriate.
