#!/usr/bin/env bash
# Checks the rules from AGENTS.md that a script can check, in every skill under skills/:
#   - no skill names another skill (way-of-working may: it combines them)
#   - no `make` commands and no "(user, <date>)" notes (claude-cloud-docker shows real commands)
#   - every SKILL.md has a license and stays under the word limit
# Prints every problem and exits 1 if there is one.
#
#   check.sh [<repo path>]    default: the repo this script is in

max_words=1400

cd "${1:-$(dirname "$0")}" || exit 2
[ -d skills ] || { echo "check: no skills/ folder in $PWD" >&2; exit 2; }
problems=0

# report <message> <grep output>: counts and prints the lines found, if any.
report() {
  [ -n "$2" ] || return 0
  problems=$((problems + 1))
  printf '%s\n%s\n\n' "$1" "$(cut -c1-160 <<<"$2" | sed 's/^/  /')"
}

for dir in skills/*/; do
  dir=${dir%/}
  skill=${dir##*/}

  if [ "$skill" != way-of-working ]; then
    for path in skills/*/; do
      other=$(basename "$path")
      [ "$other" = "$skill" ] && continue
      # A one-word name (debuggability) is also ordinary English: only count it when marked up as a name.
      case $other in
        *-*) pattern="(^|[^[:alnum:]-])$other([^[:alnum:]-]|\$)" ;;
        *) pattern="[\`*[]$other[]\`*]|$other skill" ;;
      esac
      report "$skill names another skill, $other:" "$(grep -rnoE --include='*.md' ".{0,40}($pattern).{0,20}" "$dir")"
    done
  fi

  if [ "$skill" != claude-cloud-docker ]; then
    report "$skill names a make command (belongs in a project's AGENTS.md):" "$(grep -rnoE --include='*.md' '.{0,40}`make [a-z].{0,20}' "$dir")"
    report "$skill has a (user, date) note (keep the reason, drop the note):" "$(grep -rnoE --include='*.md' '.{0,40}\(user, [0-9]{4}-.{0,20}' "$dir")"
  fi

  if [ ! -f "$dir/SKILL.md" ]; then
    report "$skill has no SKILL.md" "$dir"
    continue
  fi
  grep -q '^license: ' "$dir/SKILL.md" || report "$skill has no license in its frontmatter:" "$dir/SKILL.md"
  words=$(wc -w < "$dir/SKILL.md")
  [ "$words" -le "$max_words" ] || report "$skill is too long, move detail to references/:" "$words words, the limit is $max_words"
done

if [ "$problems" -gt 0 ]; then echo "check: $problems problem(s)"; exit 1; fi
echo "check: ok"
