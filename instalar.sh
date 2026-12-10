#!/usr/bin/env bash
# Instala no Claude Code os plugins, skills e servidores MCP deste kit.
# Uso: bash instalar.sh
# Pode rodar de novo sem problema: o que já está instalado é pulado ou atualizado.
set -u

falhas=()

passo() { printf '\n\033[1m==> %s\033[0m\n' "$1"; }
rodar() {
  if ! "$@"; then
    falhas+=("$*")
  fi
}

for cmd in claude npx; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "Erro: '$cmd' não encontrado. Instale o Claude Code e o Node.js antes." >&2
    exit 1
  fi
done

# ---------------------------------------------------------------- plugins
passo "Marketplaces de plugins"
rodar claude plugin marketplace add anthropics/claude-plugins-official
rodar claude plugin marketplace add anthropics/knowledge-work-plugins

passo "Plugins"
rodar claude plugin install superpowers@claude-plugins-official
rodar claude plugin install data@knowledge-work-plugins

# ----------------------------------------------------------------- skills
# Cada skill vem do repositório original (via skills.sh), instalada no nível do usuário.
passo "Skill de design (Leonxlnx/taste-skill)"
rodar npx -y skills add Leonxlnx/taste-skill -g -y -a claude-code -s design-taste-frontend

# As outras skills de design saíram do repositório original; vão copiadas da pasta skills/ (licença MIT).
passo "Skills de design incluídas no kit"
pasta_kit="$(cd "$(dirname "$0")" && pwd)/skills"
mkdir -p "$HOME/.claude/skills"
for dir in "$pasta_kit"/*/; do
  nome="$(basename "$dir")"
  rm -rf "$HOME/.claude/skills/$nome"
  if cp -R "$dir" "$HOME/.claude/skills/$nome"; then
    echo "  $nome"
  else
    falhas+=("copiar skill $nome")
  fi
done

passo "Skills da Vercel (vercel-labs/agent-skills)"
rodar npx -y skills add vercel-labs/agent-skills -g -y -a claude-code \
  -s deploy-to-vercel vercel-cli-with-tokens vercel-composition-patterns \
     vercel-optimize vercel-react-best-practices vercel-react-native-skills \
     vercel-react-view-transitions web-design-guidelines writing-guidelines

passo "Outras skills"
rodar npx -y skills add vercel-labs/skills -g -y -a claude-code -s find-skills
rodar npx -y skills add Kc1t/alethe-orchestrate-skill -g -y -a claude-code -s alethe
rodar npx -y skills add microsoft/playwright-cli -g -y -a claude-code -s playwright-cli

# ------------------------------------------------------------------- MCPs
passo "Servidores MCP"
if claude mcp get playwright >/dev/null 2>&1; then
  echo "playwright já configurado, pulando."
else
  rodar claude mcp add --scope user playwright -- npx @playwright/mcp@latest
fi

# ------------------------------------------------------------------ fim
passo "Resumo"
if [ ${#falhas[@]} -eq 0 ]; then
  echo "Tudo instalado. Reinicie o Claude Code para carregar."
else
  echo "Terminou com ${#falhas[@]} falha(s):"
  printf '  - %s\n' "${falhas[@]}"
  exit 1
fi
echo
echo "Falta fazer à mão (veja o README): conectores do claude.ai e o MCP do n8n."
