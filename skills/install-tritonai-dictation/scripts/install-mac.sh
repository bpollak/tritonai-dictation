#!/bin/bash
# Install a verified, self-contained build with no privileged operations.
set -euo pipefail
umask 077
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
fail() { printf '%s\n' "$1" >&2; exit 1; }
action=${1:-install}
flag=${2:-}
case "$action:$flag" in install:|install:--no-open|status:|open:) ;; *) fail 'Expected install [--no-open], status, or open.' ;; esac
[ "$#" -le 2 ] || fail 'Unexpected arguments.'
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
  local bundle="$1" plist="$1/Contents/Info.plist"
  [ -d "$bundle" ] && [ ! -L "$bundle" ] && [ -x "$bundle/$binary" ] &&
    [ -z "$(find "$bundle" -type l -print -quit)" ] &&
    [ "$(plutil -extract CFBundleIdentifier raw -o - "$plist")" = 'edu.ucsd.tritonai.dictation.preview' ] &&
    [ "$(plutil -extract CFBundleShortVersionString raw -o - "$plist")" = "$version" ] &&
    [ "$(plutil -extract CFBundleExecutable raw -o - "$plist")" = tritonai-dictation ] &&
    [ "$(shasum -a 256 "$bundle/$binary" | cut -d' ' -f1)" = "$exeHash" ] &&
    codesign --verify --deep --strict "$bundle"
}
if [ -e "$app" ] || [ -L "$app" ]; then
  # Preserve an earlier local pilot with an exact, reviewed executable.
  if ! verify_app "$app"; then
    version=0.2.0
    exeHash=d75f67da6832cec7a63f1bd70d8af293e554659376962d8e93ab91c66708b885
    verify_app "$app" || fail 'An existing app differs from both verified builds. Left it untouched.'
  fi
  echo "Already installed and verified TritonAI Dictation $version in $folder."
else
  [ "$action" = install ] || fail 'TritonAI Dictation is not installed for this user.'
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
  mkdir -p "$folder"
  stage=$(mktemp -d "$folder/.tritonai-install.XXXXXXXX")
  cleanup() { if [ -d "$stage" ]; then find "$stage" -depth -delete; fi; }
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
  [ ! -e "$app" ] && [ ! -L "$app" ] || fail 'The destination changed. Run the status check.'
  mv -n "$sourceApp" "$app"
  verify_app "$app" || fail 'Installation could not be verified.'
  echo "Installed and verified TritonAI Dictation $version in $folder."
fi
if [ "$action" != status ] && [ "$flag" != --no-open ]; then
  open "$app" || fail 'Installed. macOS did not open Dictation. Check with the app distributor.'
  echo 'Requested launch of the standalone app.'
fi
