# CLAUDE.md

> 项目专属指令文件。Claude Code 在每次对话开始时会自动加载此文件。
> 删除不适用的章节，按项目实际情况填写。

## 项目概述

[一句话描述项目是什么、做什么用的]

## 技术栈

- **语言**: [e.g. TypeScript 5, Python 3.11]
- **框架**: [e.g. Next.js 14, FastAPI, NestJS]
- **包管理器**: [pnpm / npm / yarn / bun]
- **数据库**: [e.g. PostgreSQL, SQLite, MongoDB]
- **测试**: [e.g. Vitest, Jest, Pytest]
- **其他**: [e.g. Docker, Prisma, tRPC]

## 目录结构

```
[项目名]/
├── src/
│   ├── [主要模块目录]
│   └── [其他目录]
├── tests/
└── [其他顶层目录]
```

## 常用命令

```bash
# 开发
[启动开发服务器的命令]

# 构建
[构建命令]

# 测试
[运行测试命令]

# 代码检查
[lint 命令]
```

## 代码规范

- [e.g. 使用单引号，不加分号]
- [e.g. 组件使用函数式，不用 class]
- [e.g. 文件名用 kebab-case，组件名用 PascalCase]
- [e.g. 异步一律用 async/await，不用 .then()]
- [e.g. 禁止使用 any，类型必须明确]

## 架构约定

- [e.g. API 路由统一放在 src/routes/，业务逻辑放在 src/services/]
- [e.g. 数据库操作只能在 repository 层，不允许在 controller 直接查询]
- [e.g. 环境变量通过 src/config.ts 统一管理，不直接读 process.env]

## 禁止事项

- 禁止修改 [某个关键文件，e.g. src/db/schema.ts] 的结构，除非明确要求
- 禁止删除或重命名现有 API 端点（可能破坏兼容性）
- 禁止引入新的依赖包，除非先征得同意
- 禁止在代码中硬编码密钥、密码、URL 等敏感信息
- [其他项目特定的禁止事项]

## 重要文件

| 文件 | 说明 |
|------|------|
| [文件路径] | [这个文件是做什么的] |
| [文件路径] | [这个文件是做什么的] |

## 外部依赖 / 服务

- [e.g. 依赖 Redis，本地开发需要 `docker-compose up redis`]
- [e.g. 需要 .env.local 文件，模板在 .env.example]
- [e.g. 测试使用内存 SQLite，无需额外服务]

## 测试说明

- [e.g. 单元测试和集成测试都在 tests/ 目录]
- [e.g. 测试文件命名规则：*.test.ts]
- [e.g. 每个功能修改后必须有对应测试]

## 当前开发重点

> 可选：告知 Claude 当前在做什么，帮助建立上下文

- [ ] [当前任务或 milestone]
