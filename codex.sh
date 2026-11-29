#!/usr/bin/env bash
#
# codex.sh — manage symlinks from this repo's src/ into Codex locations.
#
# What gets linked (one symlink per item, so skills can coexist with yours):
#
#   src/CLAUDE.md      ->  AGENTS.md
#   src/skills/<name>  ->  .agents/skills/<name>
#
# With no PROJECT_DIR, install for this user:
#   instructions -> ${CODEX_HOME:-$HOME/.codex}/AGENTS.md
#   skills       -> $HOME/.agents/skills/<name>
#
# With PROJECT_DIR, install for that project:
#   instructions -> $PROJECT_DIR/AGENTS.md
#   skills       -> $PROJECT_DIR/.agents/skills/<name>
#
# Usage:
#   ./codex.sh [install] [PROJECT_DIR] [--force]
#   ./codex.sh uninstall [PROJECT_DIR]
#   ./codex.sh --help

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
SRC_DIR="$(cd "$SCRIPT_DIR/src" 2>/dev/null && pwd -P)" || {
    echo "fatal: could not find '$SCRIPT_DIR/src' — is the script inside the repo?" >&2
    exit 1
}

if [[ -t 1 ]]; then
    C_OK=$'\033[32m'; C_WARN=$'\033[33m'; C_ERR=$'\033[31m'; C_DIM=$'\033[2m'; C_RST=$'\033[0m'
else
    C_OK=""; C_WARN=""; C_ERR=""; C_DIM=""; C_RST=""
fi
ok()   { printf '%s==>%s %s\n'  "$C_OK"   "$C_RST" "$*"; }
warn() { printf '%s!!%s  %s\n' "$C_WARN" "$C_RST" "$*" >&2; }
err()  { printf '%sxx%s  %s\n' "$C_ERR"  "$C_RST" "$*" >&2; }
die()  { err "$*"; exit 1; }

COUNT_LINKED=0
COUNT_REMOVED=0

usage() {
    cat <<'EOF'
codex.sh — symlink this repo's src/ into Codex locations.

Usage:
  codex.sh [install] [PROJECT_DIR] [--force]
  codex.sh uninstall [PROJECT_DIR]
  codex.sh --help

Arguments:
  PROJECT_DIR   Install into a project root: AGENTS.md and .agents/skills/.
                If omitted, install for this user: $CODEX_HOME/AGENTS.md
                (default $HOME/.codex) and $HOME/.agents/skills/.
  install       Link src/ items into the target (default action).
  uninstall     Remove links pointing back into this repo's src/.
  --force, -f   Overwrite existing files/symlinks (never deletes real dirs).
EOF
}

ACTION="install"
FORCE=0
PROJECT_DIR=""
PROJECT_DIR_SET=0

while [[ $# -gt 0 ]]; do
    case "$1" in
        install|uninstall) ACTION="$1"; shift ;;
        -f|--force)        FORCE=1; shift ;;
        -h|--help)         usage; exit 0 ;;
        --)                shift; [[ $# -gt 0 ]] && { PROJECT_DIR="$1"; PROJECT_DIR_SET=1; shift; } ;;
        -*)                die "unknown option: $1 (see --help)" ;;
        *)                 PROJECT_DIR="$1"; PROJECT_DIR_SET=1; shift ;;
    esac
done

if [[ "$PROJECT_DIR_SET" -eq 1 ]]; then
    PROJECT_DIR="$(cd "$PROJECT_DIR" 2>/dev/null && pwd -P)" || die "project directory does not exist: $PROJECT_DIR"
    INSTRUCTIONS_DIR="$PROJECT_DIR"
    SKILLS_DIR="$PROJECT_DIR/.agents/skills"
    SCOPE_LABEL="project $PROJECT_DIR"
else
    CODEX_HOME="${CODEX_HOME:-$HOME/.codex}"
    mkdir -p "$CODEX_HOME" 2>/dev/null || die "cannot create Codex home: $CODEX_HOME"
    CODEX_HOME="$(cd "$CODEX_HOME" && pwd -P)"
    mkdir -p "$HOME/.agents" 2>/dev/null || die "cannot create user skills dir: $HOME/.agents"
    USER_AGENTS_DIR="$(cd "$HOME/.agents" && pwd -P)"
    INSTRUCTIONS_DIR="$CODEX_HOME"
    SKILLS_DIR="$USER_AGENTS_DIR/skills"
    SCOPE_LABEL="user"
fi

INSTRUCTIONS_DEST="$INSTRUCTIONS_DIR/AGENTS.md"

if [[ "$ACTION" == "install" ]]; then
    mkdir -p "$SKILLS_DIR" || die "cannot create skills dir: $SKILLS_DIR"
    SKILLS_DIR="$(cd "$SKILLS_DIR" && pwd -P)"
elif [[ ! -d "$INSTRUCTIONS_DIR" && ! -d "$SKILLS_DIR" ]]; then
    ok "target does not exist, nothing to uninstall ($SCOPE_LABEL)"
    exit 0
fi

rel() {
    case "$1" in
        "$INSTRUCTIONS_DIR"/*) printf '%s' "${1#"$INSTRUCTIONS_DIR"/}" ;;
        "$SKILLS_DIR"/*)       printf '.agents/skills/%s' "${1#"$SKILLS_DIR"/}" ;;
        *)                      printf '%s' "$1" ;;
    esac
}

link_one() {
    local src="$1" dest="$2"
    if [[ -L "$dest" ]]; then
        if [[ "$(readlink "$dest")" == "$src" ]]; then
            ok "already linked: $(rel "$dest")"
            return 0
        fi
        if [[ "$FORCE" -eq 1 ]]; then
            rm -f "$dest"
        else
            warn "skip (symlink exists, not ours): $(rel "$dest")"
            return 0
        fi
    elif [[ -e "$dest" ]]; then
        if [[ "$FORCE" -eq 1 ]]; then
            if [[ -d "$dest" ]]; then
                warn "refusing to overwrite real directory: $(rel "$dest")"
                return 0
            fi
            rm -f "$dest"
        else
            warn "skip (exists, not a symlink): $(rel "$dest")"
            return 0
        fi
    fi

    mkdir -p "$(dirname "$dest")"
    ln -s "$src" "$dest"
    ok "linked: $(rel "$dest") ${C_DIM}-> $src${C_RST}"
    COUNT_LINKED=$((COUNT_LINKED + 1))
}

unlink_if_ours() {
    local dest="$1"
    [[ -L "$dest" ]] || return 0
    local raw
    raw="$(readlink "$dest")"
    case "$raw/" in "$SRC_DIR/"*) ;; *)
        warn "keep (not ours): $(rel "$dest")"
        return 0
    esac
    rm -f "$dest"
    ok "removed: $(rel "$dest")"
    COUNT_REMOVED=$((COUNT_REMOVED + 1))
}

handle_unlink() {
    local dest="$1"
    [[ -L "$dest" ]] || return 0
    if [[ ! -e "$dest" ]]; then
        local raw
        raw="$(readlink "$dest")"
        case "$raw/" in "$SRC_DIR/"*) ;; *)
            warn "keep broken symlink (not ours): $(rel "$dest")"
            return 0
        esac
        rm -f "$dest"
        ok "removed broken symlink: $(rel "$dest")"
        COUNT_REMOVED=$((COUNT_REMOVED + 1))
        return 0
    fi
    unlink_if_ours "$dest"
}

do_install() {
    ok "install $SRC_DIR -> $SCOPE_LABEL"
    [[ -f "$SRC_DIR/CLAUDE.md" ]] && link_one "$SRC_DIR/CLAUDE.md" "$INSTRUCTIONS_DEST"
    local src_skills="$SRC_DIR/skills"
    [[ -d "$src_skills" ]] || return 0
    while IFS= read -r -d '' item; do
        local name
        name="$(basename "$item")"
        [[ "$name" == .* ]] && continue
        link_one "$item" "$SKILLS_DIR/$name"
    done < <(find "$src_skills" -mindepth 1 -maxdepth 1 -print0)
}

do_uninstall() {
    ok "uninstall from $SCOPE_LABEL"
    handle_unlink "$INSTRUCTIONS_DEST"
    if [[ -d "$SKILLS_DIR" ]]; then
        while IFS= read -r -d '' entry; do
            handle_unlink "$entry"
        done < <(find "$SKILLS_DIR" -mindepth 1 -maxdepth 1 -type l -print0)
    fi
}

case "$ACTION" in
    install)   do_install ;;
    uninstall) do_uninstall ;;
    *)         die "unknown action: $ACTION" ;;
esac

if [[ "$ACTION" == "install" ]]; then
    ok "done — $COUNT_LINKED linked."
else
    ok "done — $COUNT_REMOVED removed."
fi
