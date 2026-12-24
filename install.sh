#!/bin/bash
# Installs or updates the Crux command-line tool. It uses no sudo, edits no shell file and never touches ~/.crux.
# Everything is in main(), called on the last line: a download of this script that breaks off runs nothing.
set -euo pipefail

fail() {
  printf '%s\n' "$1" >&2
  exit 1
}

damaged() {
  fail "The download is damaged or incomplete. Nothing was changed. Please try again."
}

# $1: the folder of one version. An older one has no harness folder
starts() {
  # /dev/null: under curl | bash, standard input is this script. The braces also hide bash's own "Killed: 9" line
  { "$1/crux" --version </dev/null >/dev/null &&
    { [ ! -d "$1/harness" ] || "$1/harness/crux-harness" --version </dev/null >/dev/null; }; } 2>/dev/null
}

cleanup() {
  trap '' HUP INT TERM  # a second Ctrl-C must not leave half of this undone
  [ -z "$new_link" ] || rm -f "$new_link"
  [ -z "$work" ] || rm -rf "$work"
  # only the empty ones go, so after a successful install they all stay
  [ "${#made[@]}" -eq 0 ] || rmdir "${made[@]}" 2>/dev/null || true
}

main() {
  local url="https://github.com/Datnguynx110605/CruxHarness/releases/latest/download"
  local archive="crux-macos-arm64.tar.gz"
  local root="$HOME/.local/share/crux" bin="$HOME/.local/bin"
  local link="$HOME/.local/bin/crux"
  local macos target="" old="" expected="" actual name version folder present="" entries

  # hw.optional.arm64 is 1 under Rosetta too, where uname says x86_64
  macos=$(sw_vers -productVersion 2>/dev/null || true)
  if [ "$(uname -s)" != Darwin ] || ! [ "${macos%%.*}" -ge 14 ] 2>/dev/null ||
     { [ "$(uname -m)" != arm64 ] && [ "$(sysctl -n hw.optional.arm64 2>/dev/null || true)" != 1 ]; }; then
    fail "Crux needs a Mac with Apple silicon and macOS 14 or later."
  fi

  if [ -e "$link" ] || [ -L "$link" ]; then
    target=$(readlink "$link" || true)
    case "$target" in
      */../* | */..) target="" ;;
      "$root"/*) ;;
      *) target="" ;;
    esac
    [ -n "$target" ] ||
      fail "Something else is at ~/.local/bin/crux. Nothing was changed. Move it away, then run this command again."
    old=${target#"$root"/}
    old=${old%%/*}
  fi

  # global, because the trap also runs after main has returned
  # shortcut: kill -9 or a power cut leaves $work behind; sweep old .download.* folders if that shows up
  work="" new_link="" made=()
  trap cleanup EXIT
  trap 'exit 129' HUP
  trap 'exit 130' INT
  trap 'exit 143' TERM
  # deepest first, as rmdir needs them
  for folder in "$bin" "$root" "$HOME/.local/share" "$HOME/.local"; do
    [ -d "$folder" ] || made+=("$folder")
  done
  mkdir -p "$root" "$bin"

  # inside $root, so that the move below is on one disk and happens in one step
  work=$(mktemp -d "$root/.download.XXXXXX")
  echo "Downloading Crux..."
  curl -fsSL --proto-redir '=https' -o "$work/$archive" "$url/$archive" || damaged
  curl -fsSL --proto-redir '=https' -o "$work/$archive.sha256" "$url/$archive.sha256" || damaged
  IFS=' ' read -r expected _ < "$work/$archive.sha256" || true
  actual=$(shasum -a 256 < "$work/$archive")
  [ "$expected" = "${actual%% *}" ] || damaged

  mkdir "$work/unpacked"
  tar -xzf "$work/$archive" -C "$work/unpacked" || damaged
  shopt -s dotglob nullglob
  entries=("$work"/unpacked/*)
  [ "${#entries[@]}" -eq 1 ] || damaged
  name=${entries[0]##*/}
  [[ $name =~ ^crux-[0-9]+\.[0-9]+\.[0-9]+$ ]] || damaged
  version=${name#crux-}
  [ ! -L "${entries[0]}" ] && [ -f "${entries[0]}/crux" ] && [ -x "${entries[0]}/crux" ] || damaged

  # asked before the move below, which may create that very folder again
  [ -n "$old" ] && starts "$root/$old" || old=""  # a broken version is not one to keep in place of an older one

  if starts "$root/$version"; then
    present=yes  # kept as it is: a session may be running from it
  else
    starts "${entries[0]}" || fail "This version of Crux doesn't start on this Mac. Nothing was changed."
    if [ -d "$root/$version" ]; then
      mv "$root/$version" "$work/broken"  # one step; cleanup deletes it
    fi
    mv "${entries[0]}" "$root/$version"
  fi

  if [ -n "$present" ] && [ "$target" = "$root/$version/crux" ]; then
    echo "Crux $version is already installed."
  else
    new_link="$bin/.crux.$$"
    ln -s "$root/$version/crux" "$new_link"
    /bin/mv -fh "$new_link" "$link"  # -h: replace a link to a folder, don't move into it. A GNU mv in PATH has no -h
    # only when the replaced version is known to be there, since a session may be running from it
    if [ -n "$old" ]; then
      for folder in "$root"/*; do
        name=${folder##*/}
        if [[ $name =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] && [ "$name" != "$version" ] && [ "$name" != "$old" ]; then
          mv "$folder" "$work/old-$name" || true  # one step, so no half version stays behind; cleanup deletes it
        fi
      done
    fi
    echo "Crux $version is installed. Open a project folder and run: crux"
  fi

  case ":$PATH:" in
    *":$bin:"*) ;;
    *)
      echo '~/.local/bin is not in your PATH. Add this line to ~/.zshrc, then open a new terminal:'
      echo 'export PATH="$HOME/.local/bin:$PATH"'
      ;;
  esac
}

main "$@"
