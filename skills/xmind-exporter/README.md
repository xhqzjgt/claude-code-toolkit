# XMind 导出器

将结构化内容导出为 XMind 思维导图文件。

## 快速开始

直接告诉 Claude：

```
把以下内容导出为 XMind：
# 主题
- 一级节点1
  - 二级节点1
- 一级节点2
```

## 支持的输入格式

- Markdown 列表（带缩进）
- JSON 结构
- 纯文本层级描述

## 文件结构

```
xmind-exporter/
├── SKILL.md              # Skill 定义文件
├── scripts/
│   └── xmind_exporter.py # 导出脚本
└── README.md             # 说明文档
```
