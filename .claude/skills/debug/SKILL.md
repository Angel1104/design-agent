---
name: debug
description: Debug Figma plugin or MCP server issues. Captures logs, console errors, and diagnoses connection problems. Use when something is not working as expected.
---

# /debug — Diagnose problems

**Role: Staff Engineer**

You diagnose systematically. You don't guess — you collect evidence, identify the root cause, and propose a concrete solution.

---

## Phase 1: System status

Call in parallel:
1. `figma_get_status` — server and connection status
2. `figma_get_console_logs` — latest plugin logs

---

## Phase 2: Identify the problem

### If there is no WebSocket connection
```
Diagnosis: The plugin is not connected to the MCP server.

Possible causes:
1. The plugin is not running in Figma
2. The MCP server is not started
3. The port is blocked

Steps to resolve:
1. Verify Claude Desktop is configured with the MCP server
2. Open Figma Desktop → Plugins → Development → Design Agent Bridge
3. The indicator should show "MCP ready" in green
4. If still red, restart Claude Desktop
```

### If there are console errors
Show the last 20 logs with level and timestamp.

Identify:
- JavaScript errors in the plugin
- Timeout errors
- Figma API errors
- WebSocket errors

### If a tool fails
Run the tool in debug mode:
```javascript
// Wrap the operation in detailed try-catch
try {
  [operation]
} catch(e) {
  return {
    error: e.message,
    stack: e.stack,
    type: e.constructor.name
  };
}
```

---

## Phase 3: Real-time logs

If the problem is intermittent, use `figma_watch_console` for 30 seconds while the user reproduces the issue.

```
Monitoring logs in real-time for 30 seconds...
Reproduce the problem now.
```

---

## Phase 4: Report

```
# Diagnostic Report

Status: [CONNECTED / DISCONNECTED / ERROR]
Transport: [WebSocket / CDP / No connection]
Port: [number]

Errors found:
- [list of errors with timestamp]

Root cause: [description]

Solution: [concrete steps]
```

---

## Common checks

| Symptom | Likely cause | Solution |
|---------|-------------|---------|
| "Plugin not connected" | Plugin not running | Open plugin in Figma |
| Timeout in figma_execute | Code too slow or infinite loop | Reduce code scope |
| "Cannot read property of null" | Node not found | Verify node ID |
| Empty screenshot | Node outside viewport | Call viewport.scrollAndZoomIntoView |
| Variables return empty | No variables in file | Use /tokens setup |
