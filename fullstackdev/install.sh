#!/usr/bin/env bash
# install.sh — 把 fullstackdev 的 skill 平铺软链到 ~/.agents/skills/（真身链接）
# 并从 ~/.claude/skills/ 二次软链过去。对标 OpenSpec 的安装范式。
#
# 用法：
#   ./install.sh              软链安装（Windows 需开发者模式或管理员权限）
#   ./install.sh --copy       退化为复制（无 symlink 权限时用；改仓库后需重跑）
#   ./install.sh --uninstall  移除本家族全部已安装项
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AGENTS_DIR="$HOME/.agents/skills"
CLAUDE_DIR="$HOME/.claude/skills"
MODE=link
[ "${1:-}" = "--copy" ] && MODE=copy
[ "${1:-}" = "--uninstall" ] && MODE=uninstall

# 发现 skill：fullstackdev/<阶段目录>/<skill目录>/SKILL.md，name 取 frontmatter
skills=()
while IFS= read -r f; do
  name=$(sed -n 's/^name: //p' "$f" | head -1 | tr -d '"'"'"' \r')
  [ -n "$name" ] && skills+=("$name|$(dirname "$f")")
done < <(find "$ROOT" -mindepth 3 -maxdepth 3 -name SKILL.md | sort)

[ ${#skills[@]} -eq 0 ] && { echo "未发现任何 skill"; exit 1; }

mkdir -p "$AGENTS_DIR" "$CLAUDE_DIR"

# 目录链接：优先 junction（Windows 免开发者模式/管理员），退回原生 symlink，再退回失败
link_dir() { # link_dir <target> <link>
  local target="$1" link="$2"
  if [ -n "${MSYSTEM:-}" ] && command -v powershell >/dev/null 2>&1; then
    powershell -NoProfile -Command \
      "New-Item -ItemType Junction -Path '$(cygpath -w "$link")' -Target '$(cygpath -w "$target")' | Out-Null" \
      >/dev/null 2>&1 && return 0
  fi
  MSYS=winsymlinks:nativestrict ln -s "$target" "$link" 2>/dev/null
}

for entry in "${skills[@]}"; do
  name="${entry%%|*}"; src="${entry#*|}"
  dst_agents="$AGENTS_DIR/$name"
  dst_claude="$CLAUDE_DIR/$name"

  if [ "$MODE" = uninstall ]; then
    # 只删指向本仓库的链接/本家族目录，别动别人的
    if [ -L "$dst_agents" ] || [ -d "$dst_agents" ]; then rm -rf "$dst_agents"; echo "- agents:$name"; fi
    if [ -L "$dst_claude" ] || [ -d "$dst_claude" ]; then rm -rf "$dst_claude"; echo "- claude:$name"; fi
    continue
  fi

  rm -rf "$dst_agents" "$dst_claude"
  if [ "$MODE" = copy ]; then
    cp -r "$src" "$dst_agents"
  else
    link_dir "$src" "$dst_agents" || { echo "! 链接失败，改用复制：$name"; cp -r "$src" "$dst_agents"; }
  fi
  link_dir "$dst_agents" "$dst_claude" || cp -r "$dst_agents" "$dst_claude"
  echo "+ $name"
done

echo "完成：${#skills[@]} 个 skill（模式：$MODE）"
