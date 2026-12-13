#!/bin/sh
# SPDX-FileCopyrightText: 2026 ybblab
# SPDX-License-Identifier: Apache-2.0
#
# Installs jos for this user: the app into ~/.local/share/Jos/app, with a menu entry and icon.
# Run it from the unpacked folder. Run it with --remove to take the app away again (your sign-in stays in
# ~/.local/share/Jos/tailnet until you sign out in the app).
set -eu
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
case "${XDG_DATA_HOME:-}" in
  /*) data=$XDG_DATA_HOME ;;
  *)  data="$HOME/.local/share" ;;
esac
app="$data/Jos/app"
id=io.github.m101033.jos.controller
if [ "${1:-}" = "--remove" ]; then
  rm -rf "$app" "$data/applications/$id.desktop" "$data/icons/hicolor/scalable/apps/$id.svg"
  command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "$data/applications" >/dev/null 2>&1 || true
  echo "Removed jos."
  exit 0
fi
for required in jos jos-core licenses "$id.svg" "$id.desktop"; do
  if [ ! -e "$here/$required" ]; then
    echo "Missing $required in $here; run install.sh from the unpacked release folder." >&2
    exit 1
  fi
done
mkdir -p "$data/Jos" "$data/applications" "$data/icons/hicolor/scalable/apps"
stage="$app.new.$$"
rm -rf "$stage"
mkdir -p "$stage"
cp -R "$here/jos" "$here/jos-core" "$here/licenses" "$stage/"
chmod +x "$stage/jos" "$stage/jos-core"
rm -rf "$app"
mv "$stage" "$app"
cp "$here/$id.svg" "$data/icons/hicolor/scalable/apps/$id.svg"
# Quote and escape Exec= safely per the Freedesktop Desktop Entry Spec without sed delimiter issues.
JOS_EXEC="$app/jos" awk '
  BEGIN {
    e = ENVIRON["JOS_EXEC"]
    gsub(/\\/, "\\\\", e)
    gsub(/"/, "\\\"", e)
    gsub(/\$/, "\\$", e)
    gsub(/`/, "\\`", e)
    if (e ~ /[ \t"'\''\\><~|&;$*?#()`]/) e = "\"" e "\""
  }
  {
    idx = index($0, "@EXEC@")
    if (idx > 0) $0 = substr($0, 1, idx - 1) e substr($0, idx + 6)
    print
  }
' "$here/$id.desktop" > "$data/applications/$id.desktop"
command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "$data/applications" >/dev/null 2>&1 || true
command -v gtk-update-icon-cache >/dev/null 2>&1 && gtk-update-icon-cache -f -t "$data/icons/hicolor" >/dev/null 2>&1 || true
if command -v ldd >/dev/null 2>&1; then
  missing=$(ldd "$app/jos" 2>&1 | grep "not found" || true)
  if [ -n "$missing" ]; then
    echo "Warning: missing runtime libraries for jos:" >&2
    printf '%s\n' "$missing" >&2
    echo "Install GTK 3 and WebKitGTK 4.1 (e.g. sudo apt install libwebkit2gtk-4.1-0 or sudo dnf install webkit2gtk4.1)." >&2
  fi
fi
echo "Installed jos. Open it from your applications menu, or run $app/jos"
