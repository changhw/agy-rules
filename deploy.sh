#!/usr/bin/env bash
set -euo pipefail

# Deploy Antigravity CLI (agy) global rules, skills, and plugins into ~/.gemini/config.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_CONFIG_DIR="${SCRIPT_DIR}/config"

TARGET_GEMINI_DIR="${HOME}/.gemini"
MODE="copy"
DRY_RUN=0
NO_BACKUP=0

BACKUP_DIR=""
ANNOUNCED_DIRS=()
DEPLOYED_COUNT=0
UP_TO_DATE_COUNT=0
BACKED_UP_COUNT=0

usage() {
  cat <<'EOF'
Usage: ./deploy.sh [OPTIONS]

Deploy agy CLI global rules, skills, and plugins from this repo's config/
directory into ~/.gemini/config/ (without touching tokens, settings, or
machine-local files).

Options:
  -t, --target DIR   Target .gemini directory (default: ~/.gemini)
  -s, --symlink      Symlink items into target instead of copying
  -n, --dry-run      Preview changes without modifying anything
      --no-backup    Overwrite differing existing files without backing them up
  -h, --help         Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -t|--target)
      if [[ $# -lt 2 ]]; then
        echo "Error: $1 requires a directory argument." >&2
        exit 1
      fi
      TARGET_GEMINI_DIR="$2"
      shift 2
      ;;
    -s|--symlink)
      MODE="symlink"
      shift
      ;;
    -n|--dry-run)
      DRY_RUN=1
      shift
      ;;
    --no-backup)
      NO_BACKUP=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Error: Unknown option '$1'" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if [[ ! -d "$SRC_CONFIG_DIR" ]]; then
  echo "Error: Source directory not found: $SRC_CONFIG_DIR" >&2
  exit 1
fi

if [[ "$TARGET_GEMINI_DIR" != "/" ]]; then
  TARGET_GEMINI_DIR="${TARGET_GEMINI_DIR%/}"
fi
DST_CONFIG_DIR="${TARGET_GEMINI_DIR}/config"

should_skip_name() {
  local name="$1"
  case "$name" in
    .|..|.gitkeep|.DS_Store) return 0 ;;
    *) return 1 ;;
  esac
}

ensure_dir() {
  local dir="$1"
  if [[ -d "$dir" ]]; then
    return 0
  fi
  if [[ "$DRY_RUN" -eq 1 ]]; then
    local seen
    for seen in "${ANNOUNCED_DIRS[@]+"${ANNOUNCED_DIRS[@]}"}"; do
      if [[ "$seen" == "$dir" ]]; then
        return 0
      fi
    done
    ANNOUNCED_DIRS+=("$dir")
    echo "[dry-run] Would create directory: $dir"
  else
    mkdir -p "$dir"
  fi
}

init_backup_dir() {
  if [[ -n "$BACKUP_DIR" ]]; then
    return 0
  fi
  local stamp
  stamp="$(date +%Y%m%d-%H%M%S)"
  BACKUP_DIR="${DST_CONFIG_DIR}/.backup-${stamp}"
  if [[ -e "$BACKUP_DIR" ]]; then
    BACKUP_DIR="${BACKUP_DIR}-$$"
  fi
}

backup_or_remove() {
  local dst="$1"
  local rel_path="$2"

  if [[ "$NO_BACKUP" -eq 1 ]]; then
    if [[ "$DRY_RUN" -eq 1 ]]; then
      echo "[dry-run] Would remove existing: $dst"
    else
      rm -rf "$dst"
    fi
    return 0
  fi

  init_backup_dir
  local backup_dst="${BACKUP_DIR}/${rel_path}"
  BACKED_UP_COUNT=$((BACKED_UP_COUNT + 1))

  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "[dry-run] Would back up: $dst -> $backup_dst"
  else
    mkdir -p "$(dirname "$backup_dst")"
    mv "$dst" "$backup_dst"
    echo "Backed up: $dst -> $backup_dst"
  fi
}

deploy_file() {
  local src="$1"
  local dst="$2"
  local rel_path="$3"

  ensure_dir "$(dirname "$dst")"

  if [[ "$MODE" == "symlink" ]]; then
    if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
      echo "Up to date (symlink): $dst"
      UP_TO_DATE_COUNT=$((UP_TO_DATE_COUNT + 1))
      return 0
    fi
    if [[ -e "$dst" || -L "$dst" ]]; then
      backup_or_remove "$dst" "$rel_path"
    fi
    DEPLOYED_COUNT=$((DEPLOYED_COUNT + 1))
    if [[ "$DRY_RUN" -eq 1 ]]; then
      echo "[dry-run] Would symlink: $dst -> $src"
    else
      ln -s "$src" "$dst"
      echo "Symlinked: $dst -> $src"
    fi
  else
    if [[ -f "$dst" && ! -L "$dst" ]] && cmp -s "$src" "$dst"; then
      echo "Up to date: $dst"
      UP_TO_DATE_COUNT=$((UP_TO_DATE_COUNT + 1))
      return 0
    fi
    if [[ -e "$dst" || -L "$dst" ]]; then
      backup_or_remove "$dst" "$rel_path"
    fi
    DEPLOYED_COUNT=$((DEPLOYED_COUNT + 1))
    if [[ "$DRY_RUN" -eq 1 ]]; then
      echo "[dry-run] Would copy: $src -> $dst"
    else
      cp -p "$src" "$dst"
      echo "Copied: $src -> $dst"
    fi
  fi
}

deploy_dir() {
  local src="$1"
  local dst="$2"
  local rel_path="$3"

  ensure_dir "$(dirname "$dst")"

  if [[ "$MODE" == "symlink" ]]; then
    if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
      echo "Up to date (symlink): $dst"
      UP_TO_DATE_COUNT=$((UP_TO_DATE_COUNT + 1))
      return 0
    fi
    if [[ -e "$dst" || -L "$dst" ]]; then
      backup_or_remove "$dst" "$rel_path"
    fi
    DEPLOYED_COUNT=$((DEPLOYED_COUNT + 1))
    if [[ "$DRY_RUN" -eq 1 ]]; then
      echo "[dry-run] Would symlink: $dst -> $src"
    else
      ln -s "$src" "$dst"
      echo "Symlinked: $dst -> $src"
    fi
  else
    if [[ -d "$dst" && ! -L "$dst" ]] && diff -rq "$src" "$dst" >/dev/null 2>&1; then
      echo "Up to date: $dst"
      UP_TO_DATE_COUNT=$((UP_TO_DATE_COUNT + 1))
      return 0
    fi
    if [[ -e "$dst" || -L "$dst" ]]; then
      backup_or_remove "$dst" "$rel_path"
    fi
    DEPLOYED_COUNT=$((DEPLOYED_COUNT + 1))
    if [[ "$DRY_RUN" -eq 1 ]]; then
      echo "[dry-run] Would copy dir: $src -> $dst"
    else
      cp -Rp "$src" "$dst"
      echo "Copied dir: $src -> $dst"
    fi
  fi
}

deploy_collection() {
  local subdir="$1"
  local src_sub="${SRC_CONFIG_DIR}/${subdir}"
  local dst_sub="${DST_CONFIG_DIR}/${subdir}"

  if [[ ! -d "$src_sub" ]]; then
    return 0
  fi

  ensure_dir "$dst_sub"

  local entry base
  shopt -s nullglob dotglob
  local entries=("${src_sub}"/*)
  shopt -u nullglob dotglob

  for entry in "${entries[@]+"${entries[@]}"}"; do
    base="$(basename "$entry")"
    if should_skip_name "$base"; then
      continue
    fi
    if [[ -d "$entry" ]]; then
      deploy_dir "$entry" "${dst_sub}/${base}" "${subdir}/${base}"
    elif [[ -f "$entry" ]]; then
      deploy_file "$entry" "${dst_sub}/${base}" "${subdir}/${base}"
    fi
  done
}

echo "Deploying agy customizations (${MODE} mode) to ${DST_CONFIG_DIR}"
ensure_dir "$DST_CONFIG_DIR"

# Top-level global instruction and manifest files
for top_file in GEMINI.md AGENTS.md skills.json plugins.json; do
  if [[ -f "${SRC_CONFIG_DIR}/${top_file}" ]]; then
    deploy_file "${SRC_CONFIG_DIR}/${top_file}" "${DST_CONFIG_DIR}/${top_file}" "${top_file}"
  fi
done

# Global customization collections
for collection in rules skills plugins; do
  deploy_collection "$collection"
done

echo ""
if [[ "$DRY_RUN" -eq 1 ]]; then
  echo "Dry run complete: ${DEPLOYED_COUNT} to deploy, ${UP_TO_DATE_COUNT} up to date, ${BACKED_UP_COUNT} to back up."
else
  echo "Deployment complete: ${DEPLOYED_COUNT} deployed, ${UP_TO_DATE_COUNT} up to date, ${BACKED_UP_COUNT} backed up."
  if [[ -n "$BACKUP_DIR" ]]; then
    echo "Backups saved to: ${BACKUP_DIR}"
  fi
fi
