#!/usr/bin/env bash
# Exposes the global agent skills (~/.agents/skills, read by Codex, Junie and
# the skills CLI) to Claude Code, which only reads ~/.claude/skills/<name>.
# Each skill gets its own relative symlink, so ~/.agents/skills stays the single
# source of truth while Claude Code keeps its own entries (synced/, .trash/).
# chezmoi runs this after every apply, because skills are installed outside it.
set -euo pipefail

src="$HOME/.agents/skills"
dst="$HOME/.claude/skills"
rel="../../.agents/skills"

# Provided to Claude Code by the crit@crit plugin; linking them would duplicate it.
exclude=" crit crit-cli crit-story "

[ -d "$src" ] || exit 0
mkdir -p "$dst"

for dir in "$src"/*/; do
  name="$(basename "$dir")"
  [ -f "$dir/SKILL.md" ] || continue
  case "$exclude" in *" $name "*) continue ;; esac

  link="$dst/$name"
  target="$rel/$name"

  if [ -L "$link" ]; then
    if [ "$(readlink "$link")" != "$target" ]; then
      echo "claude skills: $link points to $(readlink "$link"), leaving it" >&2
    fi
  elif [ -e "$link" ]; then
    if diff -rq "$link" "$dir" >/dev/null 2>&1; then
      rm -rf "$link"
      ln -s "$target" "$link"
      echo "claude skills: replaced duplicate copy of $name with a link"
    else
      echo "claude skills: $link differs from $dir, leaving it" >&2
    fi
  else
    ln -s "$target" "$link"
    echo "claude skills: linked $name"
  fi
done

# Remove links to skills that were uninstalled from ~/.agents/skills.
for link in "$dst"/*; do
  [ -L "$link" ] || continue
  case "$(readlink "$link")" in
    "$rel"/*)
      if [ ! -e "$link" ]; then
        rm "$link"
        echo "claude skills: removed stale link $(basename "$link")"
      fi
      ;;
  esac
done
