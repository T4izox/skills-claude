#!/usr/bin/env bash
# Installe mes skills, plugins et connecteurs MCP pour Claude Code.
# Usage : ./install.sh [options]   (./install.sh --help pour la liste)
set -uo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
SKILLS_DST="$CLAUDE_DIR/skills"
ENV_FILE="${MSC_ENV_FILE:-$HOME/.config/mes-skills-claude/.env}"

MODE="link"        # link = symlinks (git pull met tout à jour) | copy
DRY=0
DO_SKILLS=1 DO_PLUGINS=1 DO_MCP=1 DO_AGENT_REACH=1
WITH_STRIX_CLI=0 WITH_HEADROOM=0 WITH_OMNIROUTE=0

usage() {
cat <<'EOF'
Usage : ./install.sh [options]

Par défaut : skills + plugin claude-mem + Agent Reach + connecteurs MCP.

  --copy              Copier les skills au lieu de faire des liens symboliques
  --dry-run           Afficher ce qui serait fait, sans rien modifier
  --no-skills         Ne pas installer les skills
  --no-plugins        Ne pas installer claude-mem
  --no-mcp            Ne pas configurer les connecteurs MCP
  --no-agent-reach    Ne pas installer Agent Reach
  --with-strix-cli    Installer aussi le CLI Strix (pentest, nécessite Docker)
  --with-headroom     Installer Headroom en mode MCP (compression de contexte)
  --with-omniroute    Installer OmniRoute (passerelle LLM) - lire le README avant !
  --all-tools         = --with-strix-cli --with-headroom
  -h, --help          Cette aide
EOF
}

for a in "$@"; do
  case "$a" in
    --copy) MODE="copy" ;;
    --dry-run) DRY=1 ;;
    --no-skills) DO_SKILLS=0 ;;
    --no-plugins) DO_PLUGINS=0 ;;
    --no-mcp) DO_MCP=0 ;;
    --no-agent-reach) DO_AGENT_REACH=0 ;;
    --with-strix-cli) WITH_STRIX_CLI=1 ;;
    --with-headroom) WITH_HEADROOM=1 ;;
    --with-omniroute) WITH_OMNIROUTE=1 ;;
    --all-tools) WITH_STRIX_CLI=1; WITH_HEADROOM=1 ;;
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

# Clés d'API (jamais commitées : fichier hors du repo)
if [ -f "$ENV_FILE" ]; then
  set -a; # shellcheck disable=SC1090
  . "$ENV_FILE"; set +a
  ok "Clés chargées depuis $ENV_FILE"
fi

# ---------------------------------------------------------------- skills
install_skills() {
  step "Skills -> $SKILLS_DST ($MODE)"
  run mkdir -p "$SKILLS_DST"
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
  if run uv tool install https://github.com/Panniantong/Agent-Reach/releases/latest/download/agent-reach.zip \
     && run agent-reach setup >/dev/null; then
    [ -e "$SKILLS_DST/agent-reach" ] || run agent-reach skill link "$SKILLS_DST" >/dev/null
    ok "Agent Reach installé (skill lié dans $SKILLS_DST)"; note "Agent Reach installé"
  else
    err "Échec Agent Reach"; note "Agent Reach : ÉCHEC"
  fi
}

# ---------------------------------------------------------------- MCP
mcp_has() { claude mcp get "$1" >/dev/null 2>&1; }
mcp_add() { # nom, puis la commande après "claude mcp add -s user"
  local name="$1"; shift
  if mcp_has "$name"; then ok "$name (déjà configuré)"; note "MCP $name : déjà là"; return; fi
  run claude mcp add -s user "$@" && ok "$name" && note "MCP $name ajouté" || { err "$name"; note "MCP $name : ÉCHEC"; }
}
install_mcp() {
  step "Connecteurs MCP (scope user = tous tes projets)"
  if ! have claude; then warn "CLI 'claude' introuvable, MCP ignorés"; note "MCP : CLI claude absent"; return; fi
  if ! have npx; then warn "npx (Node.js) introuvable, MCP ignorés"; note "MCP : Node.js absent"; return; fi

  # Playwright : aucune clé nécessaire
  mcp_add playwright playwright -- npx -y @playwright/mcp@latest

  if [ -n "${PERPLEXITY_API_KEY:-}" ]; then
    mcp_add perplexity perplexity -e PERPLEXITY_API_KEY="$PERPLEXITY_API_KEY" -- npx -y @perplexity-ai/mcp-server
  else warn "perplexity ignoré : PERPLEXITY_API_KEY absent de $ENV_FILE"; note "MCP perplexity : clé manquante"; fi

  if [ -n "${FIRECRAWL_API_KEY:-}" ]; then
    mcp_add firecrawl firecrawl -e FIRECRAWL_API_KEY="$FIRECRAWL_API_KEY" -- npx -y firecrawl-mcp
  else warn "firecrawl ignoré : FIRECRAWL_API_KEY absent"; note "MCP firecrawl : clé manquante"; fi

  # Composio fournit une URL MCP propre à ton compte (dashboard Composio)
  if [ -n "${COMPOSIO_MCP_URL:-}" ]; then
    if [ -n "${COMPOSIO_API_KEY:-}" ]; then
      mcp_add composio --transport http composio "$COMPOSIO_MCP_URL" --header "X-API-Key: $COMPOSIO_API_KEY"
    else
      mcp_add composio --transport http composio "$COMPOSIO_MCP_URL"
    fi
  else warn "composio ignoré : COMPOSIO_MCP_URL absent"; note "MCP composio : URL manquante"; fi
}

# ---------------------------------------------------------------- outils optionnels
install_strix_cli() {
  step "CLI Strix"
  have strix && { ok "déjà installé"; return; }
  have docker || warn "Docker absent : Strix en a besoin pour ses sandboxes"
  if have pipx; then run pipx install strix-agent; elif have uv; then run uv tool install strix-agent;
  else err "ni pipx ni uv : installe-en un"; note "Strix : ÉCHEC"; return; fi
  ok "Strix installé. Configure STRIX_LLM et LLM_API_KEY avant usage."
  note "Strix CLI installé (ne teste QUE des apps à toi)"
}
install_headroom() {
  step "Headroom (mode MCP)"
  if ! have headroom; then
    if have pipx; then run pipx install "headroom-ai[mcp]"; elif have uv; then run uv tool install "headroom-ai[mcp]";
    else err "ni pipx ni uv"; note "Headroom : ÉCHEC"; return; fi
  fi
  run headroom mcp install && ok "Headroom branché en MCP" && note "Headroom (MCP) installé" \
    || { err "headroom mcp install a échoué"; note "Headroom : ÉCHEC"; }
  echo "    Mode proxy (plus agressif) : lance 'headroom wrap claude' à la main si tu le veux."
}
install_omniroute() {
  step "OmniRoute"
  warn "OmniRoute a eu des failles critiques en 2026 (dont une RCE). Version récente obligatoire,"
  warn "ne l'expose jamais hors de localhost. N'y branche pas ton abonnement Claude (voir README)."
  have npm || { err "npm absent"; note "OmniRoute : ÉCHEC"; return; }
  run npm install -g omniroute@latest && ok "OmniRoute installé (non branché à Claude Code)" \
    && note "OmniRoute installé, NON activé (voir README)" || note "OmniRoute : ÉCHEC"
}

# ---------------------------------------------------------------- main
echo "${c_b}mes-skills-claude${c_0} -> $CLAUDE_DIR"
[ "$DRY" = 1 ] && warn "Mode dry-run : rien ne sera modifié"
[ "$DO_SKILLS" = 1 ] && install_skills
[ "$DO_PLUGINS" = 1 ] && install_plugins
[ "$DO_AGENT_REACH" = 1 ] && install_agent_reach
[ "$DO_MCP" = 1 ] && install_mcp
[ "$WITH_STRIX_CLI" = 1 ] && install_strix_cli
[ "$WITH_HEADROOM" = 1 ] && install_headroom
[ "$WITH_OMNIROUTE" = 1 ] && install_omniroute

step "Résumé"
for l in "${SUMMARY[@]}"; do echo "  - $l"; done
echo
echo "Redémarre Claude Code, puis vérifie avec /skills, /plugin et /mcp."
