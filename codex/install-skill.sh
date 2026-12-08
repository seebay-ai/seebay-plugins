#!/usr/bin/env bash
# 将仓库内的 SeeBay 画布与版权 Skill 安装到本机 Codex Skill 目录
# 用法：
#   ./codex/install-skill.sh                   # 默认复制安装三个 Skill 到 ~/.codex/skills
#   ./codex/install-skill.sh --symlink         # 软链接安装（随 git pull 自动更新）
#   ./codex/install-skill.sh --force           # 覆盖已存在的同名目录
#   ./codex/install-skill.sh --target <目录>   # 指定目标父目录
#   ./codex/install-skill.sh --skill <分组>    # 仅安装 seebay-canvas 或 seebay-rights

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
TARGET_BASE="${HOME}/.codex/skills"
MODE="copy"
FORCE=0
SKILL_GROUP="all"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --symlink)
      MODE="symlink"
      shift
      ;;
    --copy)
      MODE="copy"
      shift
      ;;
    --force)
      FORCE=1
      shift
      ;;
    --target)
      if [[ $# -lt 2 ]]; then
        echo "错误：--target 需要指定目录路径" >&2
        exit 2
      fi
      TARGET_BASE="$2"
      shift 2
      ;;
    --skill)
      if [[ $# -lt 2 ]]; then
        echo "错误：--skill 需要指定 seebay-canvas 或 seebay-rights" >&2
        exit 2
      fi
      SKILL_GROUP="$2"
      shift 2
      ;;
    -h|--help)
      sed -n '2,9p' "$0" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *)
      echo "未知参数：$1" >&2
      exit 2
      ;;
  esac
done

SOURCES=()
case "${SKILL_GROUP}" in
  all|seebay-canvas|seebay-rights) ;;
  *) echo "未知 Skill 分组：${SKILL_GROUP}" >&2; exit 2 ;;
esac
if [[ "${SKILL_GROUP}" == "all" || "${SKILL_GROUP}" == "seebay-canvas" ]]; then
  SOURCES+=("${REPO_ROOT}/skills/seebay-canvas")
fi
if [[ "${SKILL_GROUP}" == "all" || "${SKILL_GROUP}" == "seebay-rights" ]]; then
  SOURCES+=("${REPO_ROOT}/skills/seebay-rights/seebay-rights-batch-precheck"
            "${REPO_ROOT}/skills/seebay-rights/seebay-rights-publish")
fi

# 先检查全部目标，避免后面的同名冲突造成只安装了一部分。
for SOURCE_DIR in "${SOURCES[@]}"; do
  if [[ ! -f "${SOURCE_DIR}/SKILL.md" ]]; then
    echo "错误：未找到源 Skill 文件 ${SOURCE_DIR}/SKILL.md" >&2
    exit 1
  fi
  DEST_DIR="${TARGET_BASE}/$(basename "${SOURCE_DIR}")"
  if [[ ! -L "${DEST_DIR}" && "${SOURCE_DIR}" -ef "${DEST_DIR}" ]]; then
    echo "目标指向源 Skill 目录，不能覆盖：${DEST_DIR}" >&2
    exit 1
  fi
  if [[ ( -e "${DEST_DIR}" || -L "${DEST_DIR}" ) && "${FORCE}" -ne 1 ]]; then
    echo "目标已存在：${DEST_DIR}（如需替换，请加 --force）" >&2
    exit 1
  fi
done

mkdir -p "${TARGET_BASE}"
for SOURCE_DIR in "${SOURCES[@]}"; do
  DEST_DIR="${TARGET_BASE}/$(basename "${SOURCE_DIR}")"
  if [[ -e "${DEST_DIR}" || -L "${DEST_DIR}" ]]; then
  python3 -c '
import os, shutil, sys
p = sys.argv[1]
if os.path.islink(p) or os.path.isfile(p):
    os.unlink(p)
elif os.path.isdir(p):
    shutil.rmtree(p)
' "${DEST_DIR}"
  fi

  if [[ "${MODE}" == "symlink" ]]; then
    ln -s "${SOURCE_DIR}" "${DEST_DIR}"
    echo "已软链接安装 SeeBay Skill：${DEST_DIR} -> ${SOURCE_DIR}"
  else
    cp -R "${SOURCE_DIR}" "${DEST_DIR}"
    echo "已复制安装 SeeBay Skill：${DEST_DIR}/SKILL.md"
  fi
done

echo "请重启 Codex 会话使 Skill 生效。"
