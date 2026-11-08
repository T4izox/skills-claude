# Provenance

Les skills de `skills/` sont des copies relues, figées au commit indiqué.
Pour mettre à jour : re-cloner la source, relire le diff, recopier.

| Dossier(s) dans `skills/` | Source | Commit relu | Licence |
|---|---|---|---|
| `find-skills` | [vercel-labs/skills](https://github.com/vercel-labs/skills) | `d3701c1` | MIT |
| `claude-automation-recommender` | [anthropics/claude-plugins-official](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/claude-code-setup) (plugin *claude-code-setup*) | `0412be7` | Apache-2.0 |
| `task-observer` | [rebelytics/one-skill-to-rule-them-all](https://github.com/rebelytics/one-skill-to-rule-them-all) — © Eoghan Henn | `046b8f2` | CC BY 4.0 |
| `penetration-testing-with-strix`, `web-app-penetration-testing`, `api-security-testing`, `application-security-testing`, `owasp-top-10-testing`, `find-security-vulnerabilities-in-code`, `fix-security-vulnerabilities-with-strix`, `ci-security-scanning-with-strix`, `managed-pentesting-with-strix` | [usestrix/strix](https://github.com/usestrix/strix) | `215482e` | Apache-2.0 |

Installés par `install.sh` depuis leur source (pas copiés ici) :

| Outil | Source | Méthode |
|---|---|---|
| claude-mem | [thedotmack/claude-mem](https://github.com/thedotmack/claude-mem) | plugin Claude Code |
| Agent Reach | [Panniantong/Agent-Reach](https://github.com/Panniantong/Agent-Reach) | `uv tool install` depuis GitHub (**pas** le paquet PyPI du même nom) |
| Headroom | [chopratejas/headroom](https://github.com/chopratejas/headroom) | `headroom-ai[mcp]` + `headroom mcp install` (option) |
| Strix CLI | [usestrix/strix](https://github.com/usestrix/strix) | `strix-agent` via pipx/uv (option) |
| OmniRoute | [diegosouzapw/OmniRoute](https://github.com/diegosouzapw/OmniRoute) | npm (option, non activé) |
| MCP Playwright | [microsoft/playwright-mcp](https://github.com/microsoft/playwright-mcp) | `@playwright/mcp` |
| MCP Perplexity | [perplexityai/modelcontextprotocol](https://github.com/perplexityai/modelcontextprotocol) | `@perplexity-ai/mcp-server` |
| MCP Firecrawl | [firecrawl/firecrawl-mcp-server](https://github.com/firecrawl/firecrawl-mcp-server) | `firecrawl-mcp` |
| MCP Composio | [composio.dev](https://composio.dev) | URL MCP HTTP de ton compte |
