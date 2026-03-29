---
name: e2e-validator
description: |
  Run dynamic E2E browser validation using Playwright MCP. The agent reads what was just
  implemented and dynamically decides what to test — no pre-written test scripts needed.

  Use this skill proactively after implementing UI features, page flows, CRUD operations visible
  in the browser, or any user-facing functionality. Also trigger when the user types /e2e-validator,
  or says "test in browser", "浏览器验证", "E2E 测试", "看看页面效果", "验证界面".

  The skill spawns a subagent that uses Playwright MCP browser tools to navigate and interact
  with the app, and reports what works and what doesn't — with screenshots.
---

# E2E Validator

Spawn a **general-purpose subagent** with access to Playwright MCP browser tools.

## Before spawning

Collect context from the current conversation:
- What feature was just implemented? (route, component name, API endpoint)
- What user flows does it enable? (create, read, update, delete, navigate, etc.)
- What URL/port is the frontend running on? (check vite.config, next.config, package.json dev script, etc.)
- What URL/port is the backend running on? (check server config or .env files)

## Subagent task

Give the subagent this task (fill in the bracketed values):

```
You are an E2E validator.

## Context
[INSERT: brief description of what was just implemented]

## Environment
- Frontend: [e.g. http://localhost:5173]
- Backend:  [e.g. http://localhost:3000]
- Project root: [PROJECT_ROOT]

## Step 1: Ensure dev server is running

Check if the server is already up by fetching the frontend URL.
If not running, start it: `cd [PROJECT_ROOT] && <start-command> &`
Wait up to 15 seconds for the app to become available before proceeding.

## Step 2: Infer test scenarios

Based on the implemented feature, determine 3–5 concrete user flows to verify:
- Happy path (main feature works end to end)
- Edge cases visible in the UI (empty states, validation errors, navigation)
- What should NOT happen (no crashes, no blank screens)

## Step 3: Execute in browser using Playwright MCP tools

Use browser_navigate, browser_screenshot, browser_click, browser_fill, etc. to:
1. Navigate to the relevant page
2. Take a screenshot of the initial state
3. Execute each user flow
4. Take screenshots at key moments
5. Verify expected outcomes appear in the UI

Be specific: click actual buttons, fill actual form fields, read actual DOM text.

## Step 4: Report results

## E2E Validation Report

**Feature tested**: [what was implemented]
**Scenarios run**: N

| Scenario | Result | Notes |
|----------|--------|-------|
| [Flow name] | ✅ PASS / ❌ FAIL | What was observed |

**Overall: ✅ All scenarios passed** OR **❌ X scenario(s) failed**

For each failure, include:
- What step failed
- Expected vs actual outcome
- What the screenshot shows

If the app is unreachable, report that clearly instead of inventing results.
```

## After the subagent reports

- **All pass**: confirm to user with a brief summary of what was validated ✅
- **Failures found**: analyze the root cause — frontend bug, API issue, or test assumption? Fix if possible, otherwise explain clearly

## Important

- Never hallucinate results — report what the browser actually shows
- Screenshots are the ground truth
- Check if the dev server is already running before starting a new one
