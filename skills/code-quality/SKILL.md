---
name: code-quality
description: |
  Run automated code quality checks on the DesignOps project: TypeScript build (type checking), unit/integration tests.

  Use this skill proactively whenever you've just finished implementing a feature, fixing a bug, or making code changes — don't wait for the user to ask. Also trigger when the user types /code-quality, or says things like "run checks", "验证一下", "跑一下测试", "检查代码质量", or "validate the implementation".

  The skill spawns a subagent that runs all checks and reports back a clear ✅/❌ summary so you can catch issues immediately without user involvement.
---

# Code Quality Validator

Spawn a **general-purpose subagent** to run all code quality checks, then report the results back in this conversation.

## Subagent task

Give the subagent this exact task (fill in the actual working directory):

```
You are a code quality validator for the DesignOps monorepo.

Working directory: C:/Users/xuhqh/projects/DesignOps
Shell: bash (Windows/Git Bash environment)

Run the following checks IN ORDER and collect the results:

1. **Server TypeScript build** (type check):
   Command: cd C:/Users/xuhqh/projects/DesignOps && pnpm --filter @design-ops/server build

2. **Client TypeScript build** (type check):
   Command: cd C:/Users/xuhqh/projects/DesignOps && pnpm --filter @design-ops/client build

3. **Server unit/integration tests**:
   Command: cd C:/Users/xuhqh/projects/DesignOps && pnpm --filter @design-ops/server test

For each check, capture:
- Whether it passed (exit code 0) or failed
- On failure: the key error lines (not the full output — just the actionable part, max 10 lines)

Return a structured report in this format:

## Code Quality Report

| Check | Status | Details |
|-------|--------|---------|
| Server Build | ✅ PASS / ❌ FAIL | Error summary if failed |
| Client Build | ✅ PASS / ❌ FAIL | Error summary if failed |
| Server Tests | ✅ PASS / ❌ FAIL | N passed, M failed — error summary if failed |

**Overall: ✅ All checks passed** OR **❌ X check(s) failed**

If any check fails, also list the specific errors under "## Failures" with enough detail to fix them.
```

## After the subagent reports

- If **all checks pass**: confirm to the user that the implementation is verified ✅
- If **any check fails**: analyze the errors and either fix them immediately or explain what needs to be fixed — don't just relay the error output, take action

## Notes

- Run both build checks even if one fails (don't short-circuit), so you get a complete picture
- The test suite uses vitest with an in-memory SQLite DB — no external services needed
- Build artifacts go to `packages/server/dist` and `packages/client/dist` — this is expected and fine
