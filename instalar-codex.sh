#!/usr/bin/env bash
# Instala no Codex (OpenAI) a parte do kit que funciona lá: skills, superpowers e o MCP do playwright.
# O plugin data e os conectores do claude.ai são só do Claude e ficam de fora.
# Uso: bash instalar-codex.sh
# Pode rodar de novo sem problema: o que já está instalado é pulado ou atualizado.
set -u

falhas=()

passo() { printf '\n\033[1m==> %s\033[0m\n' "$1"; }
rodar() {
  if ! "$@"; then
    falhas+=("$*")
  fi
}

for cmd in codex npx; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "Erro: '$cmd' não encontrado. Instale o Codex CLI e o Node.js antes." >&2
    exit 1
  fi
done

# ---------------------------------------------------------------- plugins
passo "Plugin superpowers (versão para Codex, de obra/superpowers)"
if codex plugin marketplace list 2>/dev/null | grep -q 'superpowers-dev'; then
  echo "Marketplace superpowers-dev já configurado, pulando."
else
  rodar codex plugin marketplace add obra/superpowers
fi
rodar codex plugin add superpowers@superpowers-dev

# ----------------------------------------------------------------- skills
# O Codex lê as skills do usuário em ~/.agents/skills.
passo "Skill de design (Leonxlnx/taste-skill)"
rodar npx -y skills add Leonxlnx/taste-skill -g -y -a codex -s design-taste-frontend

# As outras skills de design saíram do repositório original; vão copiadas da pasta skills/ (licença MIT).
passo "Skills de design incluídas no kit"
pasta_kit="$(cd "$(dirname "$0")" && pwd)/skills"
destino="$HOME/.agents/skills"
mkdir -p "$destino"
for dir in "$pasta_kit"/*/; do
  nome="$(basename "$dir")"
  rm -rf "$destino/$nome"
  if cp -R "$dir" "$destino/$nome"; then
    echo "  $nome"
  else
    falhas+=("copiar skill $nome")
  fi
done

passo "Skills da Vercel (vercel-labs/agent-skills)"
rodar npx -y skills add vercel-labs/agent-skills -g -y -a codex \
  -s deploy-to-vercel vercel-cli-with-tokens vercel-composition-patterns \
     vercel-optimize vercel-react-best-practices vercel-react-native-skills \
     vercel-react-view-transitions web-design-guidelines writing-guidelines

passo "Outras skills"
rodar npx -y skills add vercel-labs/skills -g -y -a codex -s find-skills
rodar npx -y skills add Kc1t/alethe-orchestrate-skill -g -y -a codex -s alethe
rodar npx -y skills add microsoft/playwright-cli -g -y -a codex -s playwright-cli

# ------------------------------------------------------------------- MCPs
passo "Servidores MCP"
if codex mcp get playwright >/dev/null 2>&1; then
  echo "playwright já configurado, pulando."
else
  rodar codex mcp add playwright -- npx @playwright/mcp@latest
fi

# ------------------------------------------------------------------ fim
passo "Resumo"
if [ ${#falhas[@]} -eq 0 ]; then
  echo "Tudo instalado. Reinicie o Codex para carregar."
else
  echo "Terminou com ${#falhas[@]} falha(s):"
  printf '  - %s\n' "${falhas[@]}"
  exit 1
fi
echo
echo "Ficaram de fora (só existem no Claude): o plugin data e os conectores do claude.ai."
echo "Para o n8n, veja o README."
