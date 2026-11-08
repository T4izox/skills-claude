#!/usr/bin/env bash
# Installe mes skills et plugins (gratuits) pour Claude Code.
# Usage : ./install.sh [options]   (./install.sh --help pour la liste)
set -uo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
SKILLS_DST="$CLAUDE_DIR/skills"

MODE="link"        # link = symlinks (git pull met tout à jour) | copy
DRY=0
DO_SKILLS=1 DO_PLUGINS=1 DO_AGENT_REACH=1

usage() {
cat <<'EOF'
Usage : ./install.sh [options]

Installe : skills + plugin claude-mem + Agent Reach.

  --copy              Copier les skills au lieu de faire des liens symboliques
  --dry-run           Afficher ce qui serait fait, sans rien modifier
  --no-skills         Ne pas installer les skills
  --no-plugins        Ne pas installer claude-mem
  --no-agent-reach    Ne pas installer Agent Reach
  -h, --help          Cette aide
EOF
}

for a in "$@"; do
  case "$a" in
    --copy) MODE="copy" ;;
    --dry-run) DRY=1 ;;
    --no-skills) DO_SKILLS=0 ;;
    --no-plugins) DO_PLUGINS=0 ;;
    --no-agent-reach) DO_AGENT_REACH=0 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Option inconnue : $a"; usage; exit 1 ;;
  esac
done

c_ok=$'\e[32m'; c_warn=$'\e[33m'; c_err=$'\e[31m'; c_b=$'\e[1m'; c_0=$'\e[0m'
ok()   { echo "${c_ok}✔${c_0} $*"; }
warn() { echo "${c_warn}⚠${c_0} $*"; }
err()  { echo "${c_err}✘${c_0} $*"; }
step() { echo; echo "${c_b}== $* ==${c_0}"; }
run()  { if [ "$DRY" = 1 ]; then echo "  [dry-run] $*"; else "$@"; fi; }
have() { command -v "$1" >/dev/null 2>&1; }

# Trouver la CLI claude même si elle n'est pas dans le PATH
# (installeur natif -> ~/.local/bin, ancien installeur -> ~/.claude/local, npm -> ~/.npm-global/bin)
if ! have claude; then
  for d in "$HOME/.local/bin" "$HOME/.claude/local" "$HOME/.npm-global/bin" "$HOME/.local/share/npm/bin"; do
    if [ -x "$d/claude" ]; then export PATH="$d:$PATH"; echo "ℹ CLI claude trouvée dans $d (absente du PATH)"; break; fi
  done
fi

SUMMARY=()
note() { if [ "$DRY" = 1 ]; then SUMMARY+=("(simulation) $*"); else SUMMARY+=("$*"); fi; }

# ---------------------------------------------------------------- skills
install_skills() {
  step "Skills -> $SKILLS_DST ($MODE)"
  run mkdir -p "$SKILLS_DST"
  # Retirer les liens qui pointent vers des skills supprimés du repo
  for l in "$SKILLS_DST"/*; do
    if [ -L "$l" ] && [ ! -e "$l" ] && case "$(readlink "$l")" in "$REPO_DIR"/skills/*) true;; *) false;; esac; then
      run rm "$l"; ok "$(basename "$l") retiré (n'est plus dans le repo)"
    fi
  done
  for src in "$REPO_DIR"/skills/*/; do
    name="$(basename "$src")"; dst="$SKILLS_DST/$name"; src="${src%/}"
    if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
      ok "$name (déjà lié)"; continue
    fi
    if [ -e "$dst" ] || [ -L "$dst" ]; then
      bak="$dst.bak.$(date +%Y%m%d%H%M%S)"
      warn "$name existe déjà -> sauvegardé en $(basename "$bak")"
      run mv "$dst" "$bak"
    fi
    if [ "$MODE" = "copy" ]; then run cp -R "$src" "$dst"; else run ln -s "$src" "$dst"; fi
    ok "$name"
  done
  # Les scripts de task-observer doivent être exécutables
  run chmod +x "$REPO_DIR"/skills/task-observer/scripts/*.sh 2>/dev/null || true
  note "Skills installés dans $SKILLS_DST"
}

# ---------------------------------------------------------------- plugins
install_plugins() {
  step "Plugin claude-mem"
  if ! have claude; then
    warn "CLI 'claude' introuvable : dans Claude Code, tape plutôt"
    echo "    /plugin marketplace add thedotmack/claude-mem"
    echo "    /plugin install claude-mem"
    note "claude-mem : à installer à la main (CLI claude absent)"; return
  fi
  if claude plugin list 2>/dev/null | grep -q "claude-mem"; then
    ok "claude-mem déjà installé"; return
  fi
  run claude plugin marketplace add thedotmack/claude-mem \
    && run claude plugin install claude-mem@thedotmack \
    && ok "claude-mem installé (redémarre Claude Code)" && note "claude-mem installé" \
    || { err "Échec claude-mem : essaie /plugin dans Claude Code"; note "claude-mem : ÉCHEC"; }
}

# ---------------------------------------------------------------- Agent Reach
install_agent_reach() {
  step "Agent Reach"
  if have agent-reach; then ok "déjà installé -> agent-reach update"; run agent-reach update >/dev/null; note "Agent Reach mis à jour"; return; fi
  if ! have uv; then
    warn "uv absent. Installe-le puis relance : curl -LsSf https://astral.sh/uv/install.sh | sh"
    note "Agent Reach : uv manquant"; return
  fi
  # ATTENTION : le paquet PyPI 'agent-reach' n'est PAS ce projet. On installe depuis GitHub.
  run mkdir -p "$SKILLS_DST"   # setup ne lie le skill à Claude Code que si ce dossier existe
  # uv met le binaire dans son dossier bin (souvent ~/.local/bin), pas forcément dans le PATH
  uv_bin="$(uv tool dir --bin 2>/dev/null)"; [ -n "$uv_bin" ] && export PATH="$uv_bin:$PATH"
  if run uv tool install https://github.com/Panniantong/Agent-Reach/releases/latest/download/agent-reach.zip \
     && run agent-reach setup >/dev/null; then
    [ -e "$SKILLS_DST/agent-reach" ] || run agent-reach skill link "$SKILLS_DST" >/dev/null
    ok "Agent Reach installé (skill lié dans $SKILLS_DST)"; note "Agent Reach installé"
  else
    err "Échec Agent Reach"; note "Agent Reach : ÉCHEC"
  fi
}

# ---------------------------------------------------------------- main
echo "${c_b}mes-skills-claude${c_0} -> $CLAUDE_DIR"
[ "$DRY" = 1 ] && warn "Mode dry-run : rien ne sera modifié"
[ "$DO_SKILLS" = 1 ] && install_skills
[ "$DO_PLUGINS" = 1 ] && install_plugins
[ "$DO_AGENT_REACH" = 1 ] && install_agent_reach

step "Résumé"
for l in "${SUMMARY[@]}"; do echo "  - $l"; done
echo
echo "Redémarre Claude Code, puis vérifie avec /skills et /plugin."
