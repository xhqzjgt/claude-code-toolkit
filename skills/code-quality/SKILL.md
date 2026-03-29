---
name: code-quality
description: |
  Run automated code quality checks: TypeScript/build type checking and unit/integration tests.

  Use this skill proactively whenever you've just finished implementing a feature, fixing a bug,
  or making code changes — don't wait for the user to ask. Also trigger when the user types
  /code-quality, or says things like "run checks", "验证一下", "跑一下测试", "检查代码质量",
  or "validate the implementation".

  The skill spawns a subagent that runs all checks and reports back a clear ✅/❌ summary so
  you can catch issues immediately without user involvement.
---

# Code Quality Validator

Spawn a **general-purpose subagent** to run code quality checks, then report results back.

## Before spawning

Collect context from the current conversation:
- What is the project root directory?
- What package manager is in use? (check for `pnpm-lock.yaml`, `yarn.lock`, `package-lock.json`, `bun.lockb`)
- What build/test commands does this project use? (check `package.json` scripts)

## Subagent task

Give the subagent this task (fill in the bracketed values):

```
You are a code quality validator.

Working directory: [PROJECT_ROOT]

Detect the package manager by checking for lock files:
- pnpm-lock.yaml → use pnpm
- yarn.lock       → use yarn
- bun.lockb       → use bun
- package-lock.json → use npm

Then run the following checks IN ORDER. For monorepos, run build/test per workspace package.

1. **TypeScript build / type check**
   Run the build script from package.json (commonly: `<pm> run build` or `<pm> run type-check`).
   If it's a monorepo, run for each relevant package.

2. **Unit / integration tests**
   Run the test script from package.json (commonly: `<pm> run test` or `<pm> test`).

For each check, capture:
- Whether it passed (exit code 0) or failed
- On failure: the key error lines only (max 10 lines, skip verbose output)

Return a structured report:

## Code Quality Report

| Check | Status | Details |
|-------|--------|---------|
| Build | ✅ PASS / ❌ FAIL | Error summary if failed |
| Tests | ✅ PASS / ❌ FAIL | N passed, M failed — error summary if failed |

**Overall: ✅ All checks passed** OR **❌ X check(s) failed**

If any check fails, list specific errors under "## Failures" with enough detail to fix them.
```

## After the subagent reports

- If **all checks pass**: confirm to the user that the implementation is verified ✅
- If **any check fails**: analyze the errors and either fix them immediately or explain what needs to be fixed

## Notes

- Run all checks even if one fails — get the complete picture before acting
- If the project has no test script, skip that step and note it in the report
