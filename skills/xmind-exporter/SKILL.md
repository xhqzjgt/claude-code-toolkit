---
name: xmind-exporter
description: 将结构化思维导图内容导出为 XMind 文件。当用户想要导出思维导图、创建 XMind 文件、将内容转为思维导图格式时使用。支持多层级结构、自定义样式。
---

# XMind 导出器

将结构化的思维导图内容导出为标准 XMind 格式的 .xmind 文件。

## 使用场景

- 用户说"导出为 XMind"、"生成思维导图文件"、"导出为 xmind"
- 用户提供了层级结构的内容，希望转为可视化思维导图
- 用户想要保存讨论结果为思维导图格式

## 输入格式

用户可以提供以下任意格式的内容：

### 格式一：Markdown 列表

```markdown
# 主题
- 一级节点1
  - 二级节点1
  - 二级节点2
- 一级节点2
  - 二级节点1
    - 三级节点1
```

### 格式二：JSON 结构

```json
{
  "title": "主题",
  "children": [
    {
      "title": "一级节点1",
      "children": [
        {"title": "二级节点1"},
        {"title": "二级节点2"}
      ]
    }
  ]
}
```

### 格式三：纯文本层级描述

直接描述层级关系，skill 会自动解析。

## 工作流程

1. **解析内容**：识别用户提供的层级结构
2. **转换格式**：将内容转换为 XMind 内部 JSON 格式
3. **生成文件**：打包为 .xmind 文件
4. **保存输出**：保存到用户指定路径或当前目录

## XMind 文件结构

XMind 文件是一个 ZIP 压缩包，包含：

```
.xmind
├── content.json      # 核心内容（节点结构）
├── metadata.json     # 元数据（创建者、时间）
└── manifest.json     # 清单文件
```

## 执行脚本

脚本位置（安装后）: `~/.claude/skills/xmind-exporter/scripts/xmind_exporter.py`

支持三种输入格式，自动检测缩进宽度：

### 方式1：从 Markdown 文件导出

```bash
python3 ~/.claude/skills/xmind-exporter/scripts/xmind_exporter.py --title "主题标题" --markdown input.md --output output.xmind
```

### 方式2：从 JSON 文件导出

```bash
python3 ~/.claude/skills/xmind-exporter/scripts/xmind_exporter.py --title "主题标题" --input data.json --output output.xmind
```

### 方式3：从标准输入导出（管道）

```bash
echo '{"children": [{"title": "节点1"}, {"title": "节点2"}]}' | python3 ~/.claude/skills/xmind-exporter/scripts/xmind_exporter.py --title "主题"
```

## Markdown 格式说明

支持以下格式，**自动检测缩进宽度**（2空格、4空格、Tab 都支持）：

```markdown
主题标题
    一级节点1
        二级节点1
        二级节点2
    一级节点2
        二级节点1
            三级节点1
```

或带数字前缀：

```markdown
项目计划
    1. 需求分析
        - 用户调研
        - 竞品分析
    2. 设计阶段
        - UI设计
        - 架构设计
```

## 示例

### 示例 1：从 Markdown 列表导出

**用户输入：**
```
请把以下内容导出为 XMind：

# 项目计划
## 需求分析
### 用户调研
### 竞品分析
## 设计阶段
### UI 设计
### 架构设计
## 开发阶段
### 前端开发
### 后端开发
```

**输出：** `项目计划.xmind`

### 示例 2：从 JSON 导出

**用户输入：**
```
导出为 XMind 文件：
{
  "title": "技术选型",
  "children": [
    {"title": "前端", "children": [{"title": "React"}, {"title": "Vue"}]},
    {"title": "后端", "children": [{"title": "Python"}, {"title": "Go"}]}
  ]
}
```

**输出：** `技术选型.xmind`

## 注意事项

1. **中文支持**：确保使用 `ensure_ascii=False` 以正确处理中文
2. **节点数量**：建议单个思维导图不超过 500 个节点，以保证性能
3. **文件路径**：默认保存到当前工作目录，用户可指定路径
4. **命名规范**：文件名从根主题自动提取，或由用户指定

## 输出确认

生成完成后，向用户确认：
- 文件保存路径
- 节点总数
- 是否需要进一步编辑或调整
