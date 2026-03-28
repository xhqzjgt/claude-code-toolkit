---
name: e2e-validator
description: |
  Run dynamic E2E browser validation on the DesignOps app using Playwright MCP. The agent reads what was just implemented and dynamically decides what to test — no pre-written test scripts needed.

  Use this skill proactively after implementing UI features, page flows, CRUD operations visible in the browser, or any user-facing functionality. Also trigger when the user types /e2e-validator, or says "test in browser", "浏览器验证", "E2E 测试", "看看页面效果", "验证界面".

  The skill spawns a subagent that starts the dev server, uses Playwright MCP browser tools to navigate and interact with the app, and reports what works and what doesn't — with screenshots.
---

# E2E Validator

Spawn a **general-purpose subagent** with access to Playwright MCP browser tools. The subagent will:
1. Ensure the dev server is running
2. Infer test scenarios from the recently implemented feature
3. Execute them in the browser
4. Report results with screenshots

## What to pass to the subagent

Before spawning, collect this context from the current conversation:
- What feature was just implemented? (route, component name, API endpoint)
- What user flows does it enable? (create, read, update, delete, navigate, etc.)

Then give the subagent this task:

```
You are an E2E validator for the DesignOps app (Vue3 + NestJS).

## Context
[INSERT: brief description of what was just implemented]

## Environment
- Frontend: http://localhost:5173
- Backend: http://localhost:3000
- OS: Windows, shell: bash
- Project root: C:/Users/xuhqh/projects/DesignOps

## Step 1: Ensure dev server is running

Check if the server is already up by trying to fetch http://localhost:3000/health.
If not running, start it in the background:
  cd C:/Users/xuhqh/projects/DesignOps && pnpm dev &
Then wait up to 15 seconds for both ports to become available before proceeding.

## Step 2: Infer test scenarios

Based on the implemented feature, determine 3-5 concrete user flows to verify. Think like a QA engineer:
- What is the happy path? (main feature works end to end)
- What edge cases are visible in the UI? (empty states, validation errors, navigation)
- What should NOT happen? (no crashes, no empty screens)

## Step 3: Execute in browser using Playwright MCP tools

Use the Playwright MCP browser tools to:
1. Navigate to the relevant page
2. Take a screenshot of the initial state
3. Execute each user flow (click, fill, submit, navigate)
4. Take screenshots at key moments
5. Verify the expected outcome appears in the UI

Be specific: click actual buttons, fill actual form fields, read actual text in the DOM.

## Step 4: Report results

Return a structured report:

## E2E Validation Report

**Feature tested**: [what was implemented]
**Scenarios run**: N

| Scenario | Result | Notes |
|----------|--------|-------|
| [Flow name] | ✅ PASS / ❌ FAIL | What was observed |

**Overall: ✅ All scenarios passed** OR **❌ X scenario(s) failed**

For each failure, include:
- What step failed
- What was expected vs what actually appeared
- Screenshot reference (describe what the screenshot shows)

If you can't start the dev server or reach the app, report that clearly instead of inventing results.
```

## After the subagent reports

- **All pass**: confirm to user with a brief summary of what was validated ✅
- **Failures found**: analyze the root cause — is it a frontend bug, API issue, or test assumption error? Fix if possible, or explain clearly what needs to be fixed

## Important

- The subagent has Playwright MCP tools available — it should use `browser_navigate`, `browser_screenshot`, `browser_click`, `browser_fill`, etc. directly
- Don't hallucinate results — if the browser shows something unexpected, report it honestly
- Screenshots are the ground truth; describe what they actually show
- The dev server may already be running from a previous session — check before starting a new one
