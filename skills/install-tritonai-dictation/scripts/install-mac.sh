#!/bin/bash
# Install a verified, self-contained build with no privileged operations.
set -euo pipefail
umask 077
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
fail() { printf '%s\n' "$1" >&2; exit 1; }
usage='Expected install [--no-open] [--no-key], open [--no-key], or status.'
action=${1:-install}
[ "$#" -eq 0 ] || shift
flag=''
link=1
for option in "$@"; do
  case "$action:$option" in
    install:--no-open) [ -z "$flag" ] || fail "$usage"; flag=--no-open ;;
    install:--no-key|open:--no-key) [ "$link" = 1 ] || fail "$usage"; link=0 ;;
    *) fail "$usage" ;;
  esac
done
case "$action" in install|status|open) ;; *) fail "$usage" ;; esac
[ "$(uname -s)" = Darwin ] && [ "$(sysctl -n hw.optional.arm64 2>/dev/null)" = 1 ] || fail 'Requires an Apple silicon Mac.'
[ "$(sw_vers -productVersion | cut -d. -f1)" -ge 13 ] || fail 'Requires macOS 13 or newer.'
[ "$EUID" -ne 0 ] && [ -n "$HOME" ] && [ "$HOME" != / ] || fail 'Run as the signed-in user.'
root=$(cd "$(dirname "$0")/.." && pwd -P)
get() { plutil -extract "$1" raw -o - "$root/release.json"; }
version=$(get version)
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail 'Invalid release version.'
exeHash=$(get mac.executableSha256)
appName='TritonAI Dictation.app'
folder="$HOME/Applications"
app="$folder/$appName"
binary='Contents/MacOS/tritonai-dictation'
verify_app() {
  local bundle="$1" plist="$1/Contents/Info.plist" want="${2:-$version}" hash="${3:-$exeHash}"
  [ -d "$bundle" ] && [ ! -L "$bundle" ] && [ -x "$bundle/$binary" ] &&
    [ -z "$(find "$bundle" -type l -print -quit)" ] &&
    [ "$(plutil -extract CFBundleIdentifier raw -o - "$plist")" = 'edu.ucsd.tritonai.dictation.preview' ] &&
    [ "$(plutil -extract CFBundleShortVersionString raw -o - "$plist")" = "$want" ] &&
    [ "$(plutil -extract CFBundleExecutable raw -o - "$plist")" = tritonai-dictation ] &&
    [ "$(shasum -a 256 "$bundle/$binary" | cut -d' ' -f1)" = "$hash" ] &&
    codesign --verify --deep --strict "$bundle"
}
installed=''
oldHash=''
if [ -e "$app" ] || [ -L "$app" ]; then
  if verify_app "$app"; then
    installed=$version
  else
    # Only upgrade explicitly recognized, signed pilot executables.
    i=0
    while prior=$(get "mac.previous.$i.version" 2>/dev/null); do
      previousHash=$(get "mac.previous.$i.executableSha256")
      if verify_app "$app" "$prior" "$previousHash"; then
        installed=$prior
        oldHash=$previousHash
        break
      fi
      i=$((i+1))
    done
    [ -n "$installed" ] || fail 'Unrecognized app or version. Existing installation left untouched.'
  fi
  echo "Installed and verified TritonAI Dictation $installed in $folder."
elif [ "$action" != install ]; then
  fail 'TritonAI Dictation is not installed for this user.'
fi
ensure_closed() {
  local pid
  for pid in $(pgrep -x tritonai-dictation || true); do
    if [ "$(ps -p "$pid" -o comm= 2>/dev/null || true)" = "$app/$binary" ]; then
      fail 'Quit TritonAI Dictation from its menu bar icon, then run the installer again.'
    fi
  done
}
if [ "$action" = install ] && [ "$installed" != "$version" ]; then
  if [ -n "$installed" ]; then ensure_closed; fi
  archive='TritonAI Dictation - Mac arm64.zip'
  expected=$(get mac.sha256)
  src=''
  for candidate in "$root/../packages/$archive" "$HOME/Library/Application Support/TritonAI Dictation Installer/$version/$archive"; do
    if [ -f "$candidate" ] && [ ! -L "$candidate" ]; then src=$candidate; break; fi
  done
  [[ "$expected" =~ ^[0-9a-f]{64}$ ]] || fail 'Invalid package fingerprint.'
  if [ -z "$src" ] && [ "${TRITONAI_INSTALL_OFFLINE:-0}" = 1 ]; then
    fail "Missing verified local package. Network installation is disabled."
  fi
  [ ! -L "$folder" ] || fail 'The Applications folder is a link. Nothing installed.'
  mkdir -p "$folder"
  stage=$(mktemp -d "$folder/.tritonai-install.XXXXXXXX")
  rollback=''
  cleanup() {
    if [ -n "$rollback" ] && [ -d "$rollback/previous.app" ] && [ ! -e "$app" ] && [ ! -L "$app" ]; then
      mv -n "$rollback/previous.app" "$app" || echo "Previous build retained at $rollback/previous.app" >&2
    fi
    if [ -d "$stage" ]; then find "$stage" -depth -delete; fi
  }
  trap cleanup EXIT
  trap 'exit 1' INT TERM HUP
  if [ -n "$src" ]; then
    ditto "$src" "$stage/payload.zip"
  else
    echo "Downloading the Apple silicon package for v$version from GitHub."
    url="https://github.com/bpollak/tritonai-dictation/releases/download/v$version/TritonAI-Dictation-macOS-arm64.zip"
    curl -q --fail --silent --show-error --location --max-redirs 5 \
      --proto '=https' --proto-redir '=https' --max-filesize 52428800 \
      --connect-timeout 15 --max-time 180 --retry 2 --output "$stage/payload.zip" "$url" ||
      fail 'Could not download the GitHub release. Check your connection and try again.'
  fi
  [ "$(shasum -a 256 "$stage/payload.zip" | cut -d' ' -f1)" = "$expected" ] || fail 'Package checksum mismatch. Nothing installed.'
  ditto -x -k "$stage/payload.zip" "$stage/expanded"
  sourceApp="$stage/expanded/$appName"
  verify_app "$sourceApp" || fail 'Bundle verification failed. Nothing installed.'
  if [ -n "$installed" ]; then
    verify_app "$app" "$installed" "$oldHash" || fail 'The existing app changed. Nothing installed.'
    ensure_closed
    rollback=$(mktemp -d "$folder/.tritonai-backup-$installed.XXXXXXXX")
    mv -n "$app" "$rollback/previous.app"
    verify_app "$rollback/previous.app" "$installed" "$oldHash" || fail 'Backup verification failed.'
    echo "Previous build retained at $rollback/previous.app"
  fi
  [ ! -e "$app" ] && [ ! -L "$app" ] || fail 'The destination changed. Run the status check.'
  mv -n "$sourceApp" "$app"
  if ! verify_app "$app"; then
    if [ ! -e "$sourceApp" ] && [ ! -L "$app" ]; then mv -n "$app" "$sourceApp"; fi
    fail 'Installation could not be verified.'
  fi
  echo "Installed and verified TritonAI Dictation $version in $folder."
elif [ "$installed" != "$version" ]; then
  echo "Version $version is available. Run install to upgrade."
fi
# Reuse the signed-in user's own TritonAI key from the Harness environment so
# Dictation connects without a prompt. The key is read only from this
# process's environment. It is never printed, logged or passed as an argument,
# and an existing key file is never replaced. A problem here never fails the
# install: the user can still connect inside Dictation.
link_key() {
  # Harness sessions name the user's key TRITONAI_API_KEY or TRITONAI_ONPREM_API_KEY.
  local LC_ALL=C dir="$HOME/.config/tritonai" file tmp key=${TRITONAI_API_KEY:-${TRITONAI_ONPREM_API_KEY:-}}
  file="$dir/onprem-key"
  if [ -e "$file" ] || [ -L "$file" ]; then
    echo 'A TritonAI key file already exists on this Mac. Left unchanged.'
    return 0
  fi
  if [ -z "$key" ]; then
    echo 'No Harness TritonAI key in this session. Connect inside Dictation if it asks.'
    return 0
  fi
  case "$key" in *[![:graph:]]*) key='' ;; esac
  if [ -z "$key" ] || [ "${#key}" -gt 1024 ] || [ -L "$HOME/.config" ] || [ -L "$dir" ]; then
    echo 'The Harness TritonAI key could not be reused. Connect inside Dictation.'
    return 0
  fi
  mkdir -p "$dir" && tmp=$(mktemp "$dir/.onprem-key.XXXXXXXX") || {
    echo 'The Harness TritonAI key could not be saved. Connect inside Dictation.'
    return 0
  }
  # A hard link fails if the name appeared meanwhile, so nothing is overwritten.
  if printf '%s' "$key" > "$tmp" && chmod 600 "$tmp" && ln "$tmp" "$file" 2>/dev/null; then
    echo 'Dictation will connect with your own TritonAI key from Harness. It is saved in an owner-only file on this Mac.'
    if pgrep -x tritonai-dictation >/dev/null 2>&1; then
      echo 'Dictation is already running. Quit and reopen it to connect.'
    fi
  else
    echo 'The Harness TritonAI key could not be saved. Connect inside Dictation.'
  fi
  rm -f "$tmp"
}
if [ "$action" != status ] && [ "$link" = 1 ]; then link_key; fi
if [ "$action" != status ] && [ "$flag" != --no-open ]; then
  open "$app" || fail 'Installed. macOS did not open Dictation. Check with the app distributor.'
  echo 'Requested launch of the standalone app.'
fi
