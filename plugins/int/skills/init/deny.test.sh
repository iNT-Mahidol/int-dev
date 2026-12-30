#!/usr/bin/env bash
# Self-check for the git and docker rules in permissions.deny. Run: bash plugins/int/skills/init/deny.test.sh
# Matches the way Claude Code documents it: '*' is any text, everything else is literal, and a trailing ' *' that is the
# rule's only wildcard also matches the bare command. shortcut: tests the patterns only, not a live Claude Code session.
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
settings="$here/../../templates/base/.claude/settings.json"
rules=()
while IFS= read -r r; do rules+=("$r"); done < <(jq -r '.permissions.deny[] | select(startswith("Bash(git ") or startswith("Bash(docker")) | .[5:-1]' "$settings")
[ ${#rules[@]} -gt 0 ] || { echo "FAIL no git or docker deny rules found"; exit 1; }
fail=0

denied() {
  local r
  for r in "${rules[@]}"; do
    # shellcheck disable=SC2053  # the right side is a glob on purpose
    [[ $1 == $r ]] && return 0
    [[ $r == *" *" && ${r%" *"} != *"*"* && $1 == "${r%" *"}" ]] && return 0
  done
  return 1
}
block() { if denied "$1"; then echo "ok   denied: $1"; else echo "FAIL not denied: $1"; fail=1; fi; }
allow() { if denied "$1"; then echo "FAIL denied: $1"; fail=1; else echo "ok   free: $1"; fi; }

block 'git push origin main'
block 'git push -u origin main'
block 'git push origin main --tags'
block 'git push origin HEAD:main'
block 'git push origin feat/x:main'
block 'git push origin HEAD:main --tags'
block 'git push origin HEAD:refs/heads/main'
block 'git push origin refs/heads/main --tags'
block 'git push origin :main'
block 'git push origin --delete main'
block 'git push --all origin'
block 'git push --mirror'
block 'git push --no-verify'
block 'git push -u origin feat/x --no-verify'
block 'git push --force'
block 'git push origin feat/x --force-with-lease'
block 'git push origin +feat/x'
block 'git commit --no-verify -m "feat: x"'
block 'git commit -m "feat: x" --no-verify'
block 'git commit -n'
block 'git commit -m "feat: x" -n'
block 'git commit -a -n -m "feat: x"'
block 'git commit -nm "feat: x"'
block 'git commit -anm "feat: x"'
block 'git reset --hard'

allow 'git push'
allow 'git push -u origin feat/x'
allow 'git push -u origin HEAD'
allow 'git push origin feat/main-menu'
allow 'git push origin fix/domain'
allow 'git push origin feat/x:feat/main'
allow 'git push origin main-menu'
allow 'git push origin feat/x --tags'
allow 'git commit -m "feat: S3 main menu"'
allow 'git commit -am "fix: S1 no-verify wording"'
allow 'git commit -F /tmp/message.txt'
allow 'git reset --soft HEAD~1'

# volume removal is blocked, stopping and starting the one compose set is not
block 'docker compose down -v'
block 'docker compose down --volumes'
block 'docker compose down --remove-orphans -v'
block 'docker compose --profile test down -v'
block 'docker compose -f compose.yaml down --volumes'
block 'docker-compose down -v'
block 'docker-compose --profile test down -v'
block 'docker volume rm myapp_db-data'
block 'docker volume remove myapp_db-data'
block 'docker volume prune'
block 'docker volume prune -f'
block 'docker system prune --volumes'
block 'docker system prune -a --volumes -f'

allow 'docker compose down'
allow 'docker compose down --remove-orphans'
allow 'docker compose --profile test down'
allow 'docker compose stop'
allow 'docker compose --profile test stop'
allow 'docker compose up -d --build --wait --remove-orphans'
allow 'docker compose --profile test up -d --wait db-test'
allow 'docker volume ls'
allow 'git push origin v1.4.2'

exit $fail
