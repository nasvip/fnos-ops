#!/usr/bin/env bash
# 台账自动同步：刷新 inventory/ 并在有变化时提交推送
#
# 用法：bash scripts/sync-inventory.sh [--dry-run]
# 由 cron 每日调用；无变化时静默退出（不产生空提交）。
#
# 设计要点：
# - 台账必须从实机生成，禁止手写（RULES-06 / RULES-08 §7）
# - 只有内容真的变了才提交，避免 commit 噪音
# - 生成脚本在技能目录（单一真源），仓库不重复维护一份

set -euo pipefail

REPO_DIR="/root/fnos-ops"
GEN="/root/.hermes/skills/fnos/fnos-ops-handbook/scripts/gen-inventory.py"
LOG_DIR="$REPO_DIR/logs"
STAMP="$(date '+%Y-%m-%d %H:%M:%S')"
DRY_RUN="${1:-}"

mkdir -p "$LOG_DIR"

cd "$REPO_DIR" || { echo "[$STAMP] 找不到仓库目录 $REPO_DIR"; exit 1; }

# ---- 1. 生成台账 ----
if [ ! -f "$GEN" ]; then
  echo "[$STAMP] 台账生成脚本缺失：$GEN"
  exit 1
fi
if ! python3 "$GEN" --out "$REPO_DIR" >>"$LOG_DIR/sync.log" 2>&1; then
  echo "[$STAMP] 台账生成失败，详见 $LOG_DIR/sync.log"
  exit 1
fi

# ---- 2. 判断是否有变化（含新增文件）----
if [ -z "$(git status --porcelain)" ]; then
  echo "[$STAMP] 台账无变化，跳过"
  exit 0
fi

CHANGED="$(git status --porcelain | awk '{print $2}' | tr '\n' ' ')"

if [ "$DRY_RUN" = "--dry-run" ]; then
  echo "[$STAMP] [dry-run] 检测到变化：$CHANGED"
  git --no-pager diff --stat
  exit 0
fi

# ---- 3. 提交并推送 ----
git add -A
git commit -q -F - <<EOF
台账自动同步：$(date +%F)

由 cron 每日刷新 inventory/（容器 / 端口 / 数据服务），仅在有变化时提交。
变更文件：$CHANGED
EOF

if git push -q 2>>"$LOG_DIR/sync.log"; then
  echo "[$STAMP] 已推送 $(git rev-parse --short HEAD) | 变更：$CHANGED"
else
  echo "[$STAMP] 提交成功但推送失败，详见 $LOG_DIR/sync.log"
  exit 1
fi
