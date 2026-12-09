#!/usr/bin/env bash
set -euo pipefail

TARGETS="gemini,codex,claude"
CUSTOM_ROOT=""
REMOVE_DEPRECATED=0
SKIP_UPSTREAM=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --targets) TARGETS="$2"; shift 2 ;;
    --custom-root) CUSTOM_ROOT="$2"; shift 2 ;;
    --remove-deprecated) REMOVE_DEPRECATED=1; shift ;;
    --skip-upstream) SKIP_UPSTREAM=1; shift ;;
    *) echo "Unknown option: $1"; exit 1 ;;
  esac
done

command -v git >/dev/null 2>&1 || { echo "git is required."; exit 1; }

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOCAL_SKILLS_DIR="$SCRIPT_DIR/skills"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

sparse_clone() {
  local url="$1"; shift
  local dest="$1"; shift
  echo "Fetching $url ..."
  git clone --quiet --depth 1 --filter=blob:none --sparse "$url" "$dest"
  git -C "$dest" sparse-checkout set "$@"
}

if [[ "$SKIP_UPSTREAM" -eq 0 ]]; then
  sparse_clone "https://github.com/pbakaus/impeccable.git" "$TMP_DIR/impeccable" \
    .gemini/skills .agents/skills .claude/skills
  sparse_clone "https://github.com/Nutlope/hallmark.git" "$TMP_DIR/hallmark" \
    skills/hallmark
  sparse_clone "https://github.com/jakubkrehel/skills.git" "$TMP_DIR/jakubkrehel" \
    skills/better-accessibility skills/better-colors skills/better-interface \
    skills/better-layout skills/better-typography skills/better-ui \
    skills/better-writing skills/interface-review
  sparse_clone "https://github.com/emilkowalski/skills.git" "$TMP_DIR/emilkowalski" \
    skills/emil-design-eng
  sparse_clone "https://github.com/mattpocock/skills.git" "$TMP_DIR/mattpocock" \
    skills/productivity/grill-me skills/productivity/grilling \
    skills/engineering/grill-with-docs skills/engineering/domain-modeling \
    skills/engineering/to-spec skills/engineering/to-tickets \
    skills/engineering/implement skills/engineering/tdd \
    skills/engineering/code-review skills/engineering/retro
fi

install_into() {
  local key="$1"
  local dest_root="$2"
  local imp_variant="$3"
  mkdir -p "$dest_root"
  local count=0

  for dir in "$LOCAL_SKILLS_DIR"/*/; do
    local name; name="$(basename "$dir")"
    rm -rf "$dest_root/$name"
    cp -R "$dir" "$dest_root/$name"
    count=$((count + 1))
  done

  if [[ "$SKIP_UPSTREAM" -eq 0 ]]; then
    # Impeccable
    rm -rf "$dest_root/impeccable"
    cp -R "$TMP_DIR/impeccable/$imp_variant" "$dest_root/impeccable"
    for meta in LICENSE NOTICE.md; do
      [[ -f "$TMP_DIR/impeccable/$meta" ]] && cp "$TMP_DIR/impeccable/$meta" "$dest_root/impeccable/$meta"
    done
    if [[ -f "$dest_root/impeccable/SKILL.md" ]]; then
      python3 - "$dest_root/impeccable/SKILL.md" "$imp_variant" "$dest_root/impeccable" <<'PY'
import sys
p, old, new = sys.argv[1], sys.argv[2], sys.argv[3]
with open(p, "r", encoding="utf-8") as f:
    s = f.read()
with open(p, "w", encoding="utf-8") as f:
    f.write(s.replace(old, new))
PY
    fi
    count=$((count + 1))

    # Hallmark
    rm -rf "$dest_root/hallmark"
    cp -R "$TMP_DIR/hallmark/skills/hallmark" "$dest_root/hallmark"
    count=$((count + 1))

    # Jakub Krehel
    for sk in better-accessibility better-colors better-interface better-layout better-typography better-ui better-writing interface-review; do
      rm -rf "$dest_root/$sk"
      cp -R "$TMP_DIR/jakubkrehel/skills/$sk" "$dest_root/$sk"
      count=$((count + 1))
    done

    # Emil Kowalski
    rm -rf "$dest_root/emil-design-eng"
    cp -R "$TMP_DIR/emilkowalski/skills/emil-design-eng" "$dest_root/emil-design-eng"
    count=$((count + 1))

    # Matt Pocock
    for pair in \
      "grill-me:skills/productivity/grill-me" \
      "grilling:skills/productivity/grilling" \
      "grill-with-docs:skills/engineering/grill-with-docs" \
      "domain-modeling:skills/engineering/domain-modeling" \
      "to-spec:skills/engineering/to-spec" \
      "to-tickets:skills/engineering/to-tickets" \
      "implement:skills/engineering/implement" \
      "tdd:skills/engineering/tdd" \
      "code-review:skills/engineering/code-review" \
      "retro:skills/engineering/retro"; do
      local sk="${pair%%:*}"
      local rel="${pair#*:}"
      rm -rf "$dest_root/$sk"
      cp -R "$TMP_DIR/mattpocock/$rel" "$dest_root/$sk"
      count=$((count + 1))
    done
  fi

  if [[ "$REMOVE_DEPRECATED" -eq 1 ]]; then
    local stamp; stamp="$(date +%Y%m%d_%H%M%S)"
    local bk="$HOME/dong-flow-deprecated-backup-$stamp/$key"
    for old in pocock-flow ui-ux-pro-max; do
      if [[ -d "$dest_root/$old" ]]; then
        mkdir -p "$bk"
        cp -R "$dest_root/$old" "$bk/$old"
        rm -rf "$dest_root/$old"
        echo "[$key] Backed up & removed deprecated skill: $old"
      fi
    done
  fi

  echo "[$key] Installed $count skills -> $dest_root"
}

if [[ -n "$CUSTOM_ROOT" ]]; then
  install_into "custom" "$CUSTOM_ROOT" ".gemini/skills/impeccable"
else
  IFS=',' read -ra TARGET_ARR <<< "$TARGETS"
  for t in "${TARGET_ARR[@]}"; do
    case "$t" in
      gemini) install_into "gemini" "$HOME/.gemini/config/skills" ".gemini/skills/impeccable" ;;
      codex)  install_into "codex"  "$HOME/.codex/skills"         ".agents/skills/impeccable" ;;
      claude) install_into "claude" "$HOME/.claude/skills"        ".claude/skills/impeccable" ;;
      *) echo "Unknown target: $t (use gemini,codex,claude)"; exit 1 ;;
    esac
  done
fi

echo "All done! Start a new chat and say '동플로우로 해줘' (dong-flow)."
