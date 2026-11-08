# mes-skills-claude

Ma config Claude Code portable : skills, plugins et connecteurs MCP, réinstallables
sur n'importe quelle machine (poste 42, PC perso…) en deux commandes.

```bash
git clone https://github.com/<ton-user>/mes-skills-claude.git ~/mes-skills-claude
cd ~/mes-skills-claude && ./install.sh
```

Les skills sont installés en **liens symboliques** dans `~/.claude/skills/`, donc un
`git pull` suffit pour mettre à jour. `./install.sh --dry-run` montre tout sans rien toucher.

## Ce qui est installé

| Nom | Type | Rôle | Par défaut |
|---|---|---|---|
| **find-skills** | skill | Cherche et installe d'autres skills (`npx skills find …`) | ✅ |
| **claude-code-setup** (`claude-automation-recommender`) | skill officiel Anthropic | Analyse un projet et recommande hooks, MCP, skills, sous-agents | ✅ |
| **task-observer** | skill | Observe tes sessions et améliore tes skills au fil du temps | ✅ |
| **Strix** (9 skills) | skills | Pentest, OWASP Top 10, revue de sécu du code, CI | ✅ |
| **claude-mem** | plugin | Mémoire persistante entre sessions Claude Code | ✅ |
| **Agent Reach** | CLI + skill | Lecture de Twitter/X, Reddit, YouTube, GitHub… (lecture seule) | ✅ |
| **Playwright** | MCP | Pilotage d'un navigateur | ✅ |
| **Perplexity** | MCP | Recherche web avec sources | ✅ si clé |
| **Firecrawl** | MCP | Scraping / extraction de pages | ✅ si clé |
| **Composio** | MCP | Accès à des centaines d'apps (Gmail, Notion, Slack…) | ✅ si URL |
| **Strix CLI** | outil | Le moteur de pentest lui-même (Docker requis) | `--with-strix-cli` |
| **Headroom** | MCP / proxy | Compresse le contexte pour économiser des tokens | `--with-headroom` |
| **OmniRoute** | passerelle LLM | Routeur multi-fournisseurs | `--with-omniroute` (⚠️ lire plus bas) |

## Clés d'API

Elles ne sont **jamais** dans le repo. Elles vivent dans `~/.config/mes-skills-claude/.env` :

```bash
mkdir -p ~/.config/mes-skills-claude
cp config/.env.example ~/.config/mes-skills-claude/.env
chmod 600 ~/.config/mes-skills-claude/.env
# remplis les valeurs, puis relance ./install.sh
```

Un connecteur sans clé est simplement ignoré, et ajouté dès que tu relances le script.

## Activer task-observer

Le skill marche mieux s'il est chargé au début de chaque session. Ajoute cette ligne à ton
`~/.claude/CLAUDE.md` :

> At the start of any task-oriented session — any interaction where you will use tools and
> produce deliverables — invoke the task-observer skill before beginning work.

## ⚠️ À lire avant les options

- **Strix** est un outil de pentest offensif. Ne l'utilise que sur **tes** projets ou avec une
  autorisation écrite. Scanner un site tiers sans permission est illégal (art. 323-1 du Code pénal).
- **OmniRoute** a eu plusieurs failles en 2026, dont une exécution de code à distance critique
  (CVE-2026-88062). Prends toujours la dernière version et laisse-le sur `localhost`. Évite d'y
  faire passer ton abonnement Claude : les conditions d'Anthropic encadrent l'usage des
  identifiants d'abonnement dans des outils tiers, et tu risques une suspension de compte.
  Le script l'installe mais **ne le branche pas** à Claude Code.
- **Headroom** (en mode proxy) et **OmniRoute** se placent tous deux entre Claude Code et l'API :
  n'active pas les deux en même temps. Le script installe Headroom en mode MCP, le moins invasif.
- **Agent Reach** : installe-le uniquement depuis GitHub. Le paquet PyPI `agent-reach` n'est pas
  ce projet.

## Mettre à jour

```bash
cd ~/mes-skills-claude && git pull     # skills (liens symboliques)
agent-reach update                     # Agent Reach
claude plugin update claude-mem        # claude-mem
```

Provenance, licences et commits relus : voir [UPSTREAM.md](UPSTREAM.md).
