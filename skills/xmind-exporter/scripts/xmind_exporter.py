#!/usr/bin/env python3
"""
XMind 导出器 - 将结构化数据导出为 XMind 文件

用法:
    python xmind_exporter.py --title "主题" --input data.json --output output.xmind
    python xmind_exporter.py --title "主题" --markdown input.md --output output.xmind
"""

import json
import zipfile
import argparse
import re
from datetime import datetime
from pathlib import Path


def parse_markdown_to_structure(md_content):
    """将 Markdown 列表解析为层级结构（自动检测缩进宽度）"""

    # 注意：不要用 strip()，会丢失第一行的缩进信息
    lines = md_content.split('\n')

    # 自动检测缩进宽度：找第一个有缩进的行，计算其缩进空格数
    indent_width = 4  # 默认 4 空格
    for line in lines:
        stripped = line.lstrip()
        indent = len(line) - len(stripped)
        if indent > 0 and stripped:
            indent_width = indent
            break

    structure = []
    stack = [(0, structure)]  # (indent_level, parent_list)

    for line in lines:
        if not line.strip():
            continue

        # 计算缩进级别
        stripped = line.lstrip()
        indent = len(line) - len(stripped)

        # 提取标题（移除 - * # 等标记和数字前缀）
        title = re.sub(r'^[#*\-]+\s*', '', stripped).strip()
        # 处理 "1. 标题" 格式
        if re.match(r'^\d+\.\s', title):
            title = re.sub(r'^\d+\.\s*', '', title)
        if not title:
            continue

        # 计算层级
        level = indent // indent_width if indent > 0 else 0

        node = {"title": title, "children": []}

        # 找到正确的父节点
        while stack and stack[-1][0] >= level:
            stack.pop()

        if stack:
            stack[-1][1].append(node)

        # 将当前节点加入栈，作为可能的父节点
        stack.append((level, node["children"]))

    return structure


def parse_json_to_structure(json_content):
    """解析 JSON 内容"""
    if isinstance(json_content, str):
        data = json.loads(json_content)
    else:
        data = json_content

    # 如果有 root 或直接是列表
    if isinstance(data, dict):
        if "children" in data:
            return data["children"]
        elif "structure" in data:
            return data["structure"]
    elif isinstance(data, list):
        return data

    return []


def build_xmind_node(node, node_id):
    """递归构建 XMind 节点"""
    result = {
        "id": node_id,
        "title": node.get("title", "未命名")
    }

    children = node.get("children", [])
    if children:
        result["children"] = {
            "attached": [
                build_xmind_node(child, f"{node_id}_{i}")
                for i, child in enumerate(children)
            ]
        }

    return result


def create_xmind(root_title, structure, output_path):
    """创建 XMind 文件"""

    # 构建 rootTopic
    root_topic = build_xmind_node({"title": root_title, "children": structure}, "main")

    # content.json
    content = [{
        "id": "root",
        "title": root_title,
        "rootTopic": root_topic
    }]

    # metadata.json
    metadata = {
        "creator": {
            "name": "Claude Code",
            "version": "1.0"
        },
        "created": datetime.now().isoformat(),
        "modified": datetime.now().isoformat()
    }

    # manifest.json
    manifest = {
        "file-entries": {
            "content.json": {},
            "metadata.json": {}
        }
    }

    # 创建 ZIP 文件
    with zipfile.ZipFile(output_path, 'w', zipfile.ZIP_DEFLATED) as zf:
        zf.writestr('content.json', json.dumps(content, ensure_ascii=False, indent=2))
        zf.writestr('metadata.json', json.dumps(metadata, ensure_ascii=False, indent=2))
        zf.writestr('manifest.json', json.dumps(manifest, ensure_ascii=False, indent=2))

    return output_path


def count_nodes(structure):
    """计算节点总数"""
    count = 0
    for node in structure:
        count += 1
        if "children" in node:
            count += count_nodes(node["children"])
    return count


def main():
    parser = argparse.ArgumentParser(description='导出 XMind 文件')
    parser.add_argument('--title', '-t', required=True, help='中心主题标题')
    parser.add_argument('--output', '-o', default=None, help='输出文件路径')
    parser.add_argument('--input', '-i', default=None, help='JSON 输入文件')
    parser.add_argument('--markdown', '-m', default=None, help='Markdown 输入文件')

    args = parser.parse_args()

    # 解析输入
    structure = []

    if args.input:
        with open(args.input, 'r', encoding='utf-8') as f:
            content = f.read()
        structure = parse_json_to_structure(content)
    elif args.markdown:
        with open(args.markdown, 'r', encoding='utf-8') as f:
            content = f.read()
        structure = parse_markdown_to_structure(content)
    else:
        # 从 stdin 读取 JSON
        import sys
        content = sys.stdin.read()
        structure = parse_json_to_structure(content)

    # 确定输出路径
    if args.output:
        output_path = args.output
        if not output_path.endswith('.xmind'):
            output_path += '.xmind'
    else:
        # 清理文件名中的特殊字符
        safe_title = re.sub(r'[<>:"/\\|?*]', '', args.title)
        output_path = f"{safe_title}.xmind"

    # 创建文件
    create_xmind(args.title, structure, output_path)

    # 统计信息
    node_count = count_nodes(structure) + 1  # +1 for root

    print(f"XMind 文件已创建: {output_path}")
    print(f"节点总数: {node_count}")


if __name__ == "__main__":
    main()
