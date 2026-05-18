#!/usr/bin/env bash
# Instala o boilerplate Rails SaaS como um novo projeto.
#
# Uso rápido (curl):
#   curl -fsSL https://raw.githubusercontent.com/diegovrocha/rails-saas-boilerplate/main/install.sh | bash
#
# Passando o nome direto (evita prompt interativo):
#   curl -fsSL https://raw.githubusercontent.com/diegovrocha/rails-saas-boilerplate/main/install.sh | bash -s -- MeuNovoSaas
#
# Requisitos: git, ruby >= 3.4, bundler

set -euo pipefail

REPO_HTTPS="https://github.com/diegovrocha/rails-saas-boilerplate.git"
TMP_DIR="_rails-saas-install-$$"
INSTALL_BASE="$PWD"

cleanup() {
  cd "$INSTALL_BASE"
  [[ -d "$TMP_DIR" ]] && rm -rf "$TMP_DIR"
}
trap cleanup ERR

# ── Dependências ──────────────────────────────────────────────────────────────
for cmd in git ruby bundle; do
  if ! command -v "$cmd" &>/dev/null; then
    echo "error: '$cmd' não encontrado — instale antes de continuar." >&2
    exit 1
  fi
done

RUBY_MAJOR=$(ruby -e 'puts RUBY_VERSION.split(".")[0..1].join(".")')
if [[ "$(printf '%s\n' 3.2 "$RUBY_MAJOR" | sort -V | head -1)" != "3.2" ]]; then
  echo "error: Ruby >= 3.2 necessário (encontrado: $RUBY_MAJOR)" >&2
  exit 1
fi

# ── Nome do app ───────────────────────────────────────────────────────────────
if [[ $# -ge 1 ]]; then
  NEW_PASCAL="$1"
else
  printf "Nome do novo app (PascalCase, ex: MeuSaaS): " >&2
  read -r NEW_PASCAL </dev/tty
fi

if ! [[ "$NEW_PASCAL" =~ ^[A-Z][A-Za-z0-9]+$ ]]; then
  echo "error: nome precisa estar em PascalCase (recebido: $NEW_PASCAL)" >&2
  exit 1
fi

to_snake() { echo "$1" | sed -E 's/([A-Z])/_\1/g' | sed -E 's/^_//' | tr '[:upper:]' '[:lower:]'; }
NEW_KEBAB="$(to_snake "$NEW_PASCAL" | tr '_' '-')"
TARGET="${INSTALL_BASE}/${NEW_KEBAB}"

if [[ -e "$TARGET" ]]; then
  echo "error: destino já existe: $TARGET" >&2
  exit 1
fi

# ── Clone ─────────────────────────────────────────────────────────────────────
echo ""
echo "==> Clonando boilerplate..."
git clone --quiet "$REPO_HTTPS" "$TMP_DIR"
cd "$TMP_DIR"

# ── Bootstrap ─────────────────────────────────────────────────────────────────
echo "==> Bootstrap: $NEW_PASCAL"
bin/spawn-saas "$NEW_PASCAL"
# spawn-saas imprime os próximos passos e renomeia a pasta para $NEW_KEBAB
