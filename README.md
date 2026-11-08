# skills-claude

Ma config Claude Code portable : skills et plugins **gratuits**, réinstallables sur
n'importe quelle machine (poste 42, PC perso…) en deux commandes.

```bash
git clone https://github.com/T4izox/skills-claude.git ~/skills-claude
cd ~/skills-claude && ./install.sh
```

Les skills sont installés en **liens symboliques** dans `~/.claude/skills/`, donc un
`git pull` suffit pour mettre à jour. `./install.sh --dry-run` montre tout sans rien toucher.

Prérequis : [Claude Code](https://claude.ai/install.sh) (`curl -fsSL https://claude.ai/install.sh | bash`)
et [uv](https://docs.astral.sh/uv/) pour Agent Reach (sinon : `./install.sh --no-agent-reach`).

## Ce qui est installé

| Nom | Type | Rôle |
|---|---|---|
| **find-skills** | skill | Cherche et installe d'autres skills (`npx skills find …`) |
| **claude-code-setup** (`claude-automation-recommender`) | skill officiel Anthropic | Analyse un projet et recommande hooks, skills, sous-agents |
| **task-observer** | skill | Observe tes sessions et améliore tes skills au fil du temps |
| **Agent Reach** | skill + petit CLI | Lecture de Twitter/X, Reddit, YouTube, GitHub… (lecture seule) |
| **claude-mem** | plugin | Mémoire persistante entre sessions Claude Code |

## Activer task-observer

Le skill marche mieux s'il est chargé au début de chaque session. Ajoute cette ligne à ton
`~/.claude/CLAUDE.md` :

> At the start of any task-oriented session — any interaction where you will use tools and
> produce deliverables — invoke the task-observer skill before beginning work.

## À savoir

- **Agent Reach** : installe-le uniquement depuis GitHub (c'est ce que fait le script). Le paquet
  PyPI `agent-reach` n'est pas ce projet.
- Si un skill disparaît du repo, `./install.sh` retire son lien de `~/.claude/skills/`. Il ne
  touche jamais aux skills que tu as ajoutés toi-même.

## Mettre à jour

```bash
cd ~/skills-claude && git pull && ./install.sh
```

Provenance, licences et commits relus : voir [UPSTREAM.md](UPSTREAM.md).
