#!/usr/bin/env bash
# Installs the skills in skills/ for an agent runtime: keeps a checkout of the release branch and links
# every skill, and every subagent role a skill ships in its agents/ folder, where the runtime looks.
# Idempotent and quiet; safe to run at the start of every session. Never fails the caller: offline,
# it keeps the version it has.
#
#   install.sh                  clone or update the release branch, then link
#   install.sh --dev <path>     from now on link that working copy instead (edits apply at once)
#   install.sh --release        back to the release branch
#
# Settings (environment variables, defaults for Claude Code):
#   SKILLS_REPO     https://github.com/chrisdejager/skills.git
#   SKILLS_BRANCH   stable
#   SKILLS_HOME     ~/.local/share/agent-skills   where the checkout lives
#   SKILLS_TARGET   ~/.claude/skills              where skills are linked
#   AGENTS_TARGET   ~/.claude/agents              where subagent roles are linked

repo=${SKILLS_REPO:-https://github.com/chrisdejager/skills.git}
branch=${SKILLS_BRANCH:-stable}
home=${SKILLS_HOME:-$HOME/.local/share/agent-skills}
skills_target=${SKILLS_TARGET:-$HOME/.claude/skills}
agents_target=${AGENTS_TARGET:-$HOME/.claude/agents}

log() { echo "skills: $*" >&2; }

# The dev choice is remembered next to the checkout, so the session hook does not undo it.
dev_file=$home.dev
case "${1:-}" in
  --dev) mkdir -p "$(dirname "$dev_file")"; (cd "${2:?--dev needs a path}" && pwd) > "$dev_file" ;;
  --release) rm -f "$dev_file" ;;
esac
dev=$(cat "$dev_file" 2>/dev/null)

if [ -n "$dev" ]; then
  source_dir=$dev
elif [ -d "$home/.git" ]; then
  # The checkout is managed by this script: it follows the release branch, local changes are dropped.
  git -C "$home" fetch --quiet --depth 1 origin "$branch" 2>/dev/null \
    && git -C "$home" checkout --quiet --force -B "$branch" FETCH_HEAD \
    || log "update failed, keeping $(git -C "$home" rev-parse --short HEAD 2>/dev/null)"
  source_dir=$home
else
  mkdir -p "$(dirname "$home")"
  git clone --quiet --depth 1 --branch "$branch" "$repo" "$home" 2>/dev/null \
    || { log "clone of $repo ($branch) failed"; exit 0; }
  source_dir=$home
fi

# link <source> <target>: only replaces a missing path or a symlink, never a real file or folder.
link() {
  if [ -e "$2" ] && [ ! -L "$2" ]; then log "skipped $2: exists and is not a link"; return; fi
  [ "$(readlink "$2")" = "$1" ] || ln -sfn "$1" "$2"
}

mkdir -p "$skills_target" "$agents_target"
for skill in "$source_dir"/skills/*/; do
  skill=${skill%/}
  link "$skill" "$skills_target/$(basename "$skill")"
  for role in "$skill"/agents/*.md; do
    [ -e "$role" ] && link "$role" "$agents_target/$(basename "$role")"
  done
done

# Drop links into a checkout of this repo whose skill or role no longer exists.
for target in "$skills_target"/* "$agents_target"/*; do
  [ -L "$target" ] && [ ! -e "$target" ] || continue
  case "$(readlink "$target")" in "$home"/*|"${dev:-/nonexistent}"/*) rm "$target" ;; esac
done
exit 0
