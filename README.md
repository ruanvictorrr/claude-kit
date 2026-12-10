# claude-kit

Os plugins, skills e servidores MCP que eu uso no Claude Code, num lugar só.
Nada aqui é cópia: o script instala tudo direto dos repositórios originais.

## Instalar

Precisa ter o [Claude Code](https://docs.claude.com/claude-code) e o Node.js (para o `npx`).

```bash
git clone https://github.com/ruanvictorrr/claude-kit.git
cd claude-kit
bash instalar.sh
```

Depois, reinicie o Claude Code. Dá para rodar o script de novo quando quiser: o que já está instalado é pulado.

### No Codex (OpenAI)

Quase tudo funciona no Codex também. Precisa ter o Codex CLI e o Node.js:

```bash
bash instalar-codex.sh
```

| Item | No Codex |
|---|---|
| Skills (todas as 25) | Sim, instaladas em `~/.agents/skills` |
| `superpowers` | Sim, pela versão para Codex do próprio autor |
| MCP `playwright` | Sim |
| MCP `n8n` | Sim, à mão (veja abaixo) |
| Plugin `data` | Não, só existe para o Claude |
| Conectores do claude.ai | Não; o Codex tem os conectores próprios, pelo ChatGPT |

Algumas skills citam ferramentas que só o Claude tem (como a `alethe` e partes das de imagem).
Elas carregam no Codex, mas podem render menos lá.

## O que vem no kit

### Plugins

| Plugin | O que faz | Fonte |
|---|---|---|
| `superpowers` | Fluxos de trabalho: brainstorming, planos, TDD, debug sistemático, code review | [obra/superpowers](https://github.com/obra/superpowers) |
| `data` | Análise de dados, SQL, dashboards e gráficos; traz conectores para Amplitude, BigQuery, Hex e outros | [anthropics/knowledge-work-plugins](https://github.com/anthropics/knowledge-work-plugins) |

### Skills

**Design de front-end** ([Leonxlnx/taste-skill](https://github.com/Leonxlnx/taste-skill)):
`design-taste-frontend` vem do repositório original. As outras saíram de lá, então vão copiadas
na pasta [`skills/`](skills/) (licença MIT, em [`skills/LICENSE-taste-skill`](skills/LICENSE-taste-skill)):
`design-taste-frontend-v1`, `high-end-visual-design`, `minimalist-ui`, `industrial-brutalist-ui`,
`redesign-existing-projects`, `gpt-taste`, `stitch-design-taste`, `image-to-code`,
`imagegen-frontend-web`, `imagegen-frontend-mobile`, `brandkit`, `full-output-enforcement`.

**Vercel e React** ([vercel-labs/agent-skills](https://github.com/vercel-labs/agent-skills)):
`deploy-to-vercel`, `vercel-cli-with-tokens`, `vercel-optimize`, `vercel-react-best-practices`,
`vercel-react-native-skills`, `vercel-react-view-transitions`, `vercel-composition-patterns`,
`web-design-guidelines`, `writing-guidelines`.

**Outras:**
- `find-skills`: acha e instala novas skills ([vercel-labs/skills](https://github.com/vercel-labs/skills))
- `alethe`: orquestra vários agentes de código (Codex, Claude Code etc.) para economizar uso ([Kc1t/alethe-orchestrate-skill](https://github.com/Kc1t/alethe-orchestrate-skill))
- `playwright-cli`: automação de navegador pela linha de comando ([microsoft/playwright-cli](https://github.com/microsoft/playwright-cli))

### Servidores MCP

- **playwright**: controla um navegador. O script já configura.
- **n8n** (opcional): só serve se você tiver um n8n rodando. Gere um token em
  *Settings → n8n API / MCP* no seu n8n e rode:

  ```bash
  claude mcp add --scope user --transport http n8n http://localhost:5678/mcp-server/http --header "Authorization: Bearer SEU_TOKEN"
  ```

  No Codex, guarde o token numa variável de ambiente (ex.: `N8N_MCP_TOKEN` no seu `~/.zshrc`) e rode:

  ```bash
  codex mcp add n8n --url http://localhost:5678/mcp-server/http --bearer-token-env-var N8N_MCP_TOKEN
  ```

## O que precisa ser feito à mão

### Conectores do claude.ai

Ficam presos à conta de cada um, então não dá para instalar por script. Em
**claude.ai → Settings → Connectors**, ative os que fizerem sentido e entre com a sua conta:

- Gmail, Google Calendar, Google Drive, Google Sheets
- Microsoft 365 (Outlook e SharePoint)
- Notion
- Firecrawl (busca e raspagem na web)
- ElevenLabs (voz, imagem e vídeo)

Eles aparecem automaticamente no Claude Code quando você entra com a mesma conta.

### Skills que já vêm com o Claude

`docx`, `xlsx`, `pptx`, `pdf`, `skill-creator`, `deep-research` e outras já vêm na conta do
claude.ai. Se não aparecerem, ative em **claude.ai → Settings → Capabilities → Skills**.

## Desinstalar

```bash
claude plugin uninstall superpowers@claude-plugins-official
claude plugin uninstall data@knowledge-work-plugins
npx skills remove -g <nome-da-skill>
claude mcp remove playwright --scope user
```

No Codex:

```bash
codex plugin remove superpowers@superpowers-dev
npx skills remove -g <nome-da-skill>
codex mcp remove playwright
```
