#!/usr/bin/env bash
# Quick, read-only inventory of a repository to size up exploration.
# Usage: inventory.sh [path]   (defaults to current directory)
set -u
ROOT="${1:-.}"
cd "$ROOT" || exit 1

echo "== Root: $(pwd)"
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "== Git: branch $(git branch --show-current 2>/dev/null), $(git rev-list --count HEAD 2>/dev/null) commits"
  echo "== Recent commits:"; git log --oneline -8 2>/dev/null
  echo "== Most-changed files (last 200 commits):"
  git log -200 --name-only --pretty=format: 2>/dev/null | grep -v '^$' | sort | uniq -c | sort -rn | head -12
  FILES_CMD="git ls-files"
else
  echo "== Git: not a repository"
  FILES_CMD="find . -type f -not -path '*/node_modules/*' -not -path '*/.git/*' -not -path '*/.venv/*' -not -path '*/venv/*' -not -path '*/dist/*' -not -path '*/build/*' -not -path '*/target/*'"
fi

echo "== Tracked file count: $(eval "$FILES_CMD" | wc -l | tr -d ' ')"
echo "== Files by extension (top 12):"
eval "$FILES_CMD" | sed -n 's/.*\.\([A-Za-z0-9]*\)$/\1/p' | sort | uniq -c | sort -rn | head -12

echo "== Manifests, configs, and docs found:"
for f in package.json pnpm-workspace.yaml lerna.json nx.json turbo.json \
         pyproject.toml setup.py setup.cfg requirements.txt requirements*.txt Pipfile environment.yml \
         go.mod Cargo.toml Gemfile composer.json pom.xml build.gradle build.gradle.kts \
         CMakeLists.txt Makefile justfile Taskfile.yml Dockerfile docker-compose.yml compose.yaml \
         tsconfig.json .eslintrc* eslint.config.* .prettierrc* ruff.toml .pre-commit-config.yaml tox.ini noxfile.py \
         README* CONTRIBUTING* ARCHITECTURE* CLAUDE.md AGENTS.md docs; do
  for m in $f; do [ -e "$m" ] && echo "  $m"; done
done
for m in *.md; do [ -e "$m" ] && case "$m" in README*|CONTRIBUTING*|ARCHITECTURE*|CLAUDE.md|AGENTS.md) ;; *) echo "  $m";; esac; done
[ -d .github/workflows ] && { echo "  .github/workflows/:"; ls .github/workflows | sed 's/^/    /'; }

echo "== Nested manifests (possible monorepo packages):"
eval "$FILES_CMD" | grep -E '(^|/)(package\.json|pyproject\.toml|go\.mod|Cargo\.toml)$' | grep '/' | head -20

echo "== Top-level layout (2 levels):"
eval "$FILES_CMD" | awk -F/ 'NF>1{print $1"/"(NF>2?$2"/":$2)} NF==1{print $1}' | sort -u | head -60
