#!/bin/sh
# Invoked only after the app verifies the signed feed, ZIP digest and app bundle.
set -eu
staged=$1
target=$2
parent_pid=$3
parent_dir=$(dirname "$target")
work_dir=$(dirname "$staged")
new_app="$parent_dir/.Zap-update-$$.app"
backup="$parent_dir/.Zap-previous-$$.app"

cleanup() {
  rm -rf "$new_app"
  if [ -d "$backup" ] && [ ! -d "$target" ]; then
    mv "$backup" "$target"
  fi
}
trap cleanup EXIT HUP INT TERM

# Never replace files while the original process still owns its transfers.
attempt=0
while kill -0 "$parent_pid" 2>/dev/null; do
  attempt=$((attempt + 1))
  [ "$attempt" -le 60 ] || exit 1
  sleep 1
done

/usr/bin/ditto "$staged" "$new_app"
/usr/bin/codesign --verify --deep --strict "$new_app"
mv "$target" "$backup"
if ! mv "$new_app" "$target"; then
  mv "$backup" "$target"
  exit 1
fi
if ! /usr/bin/open -n -- "$target"; then
  rm -rf "$target"
  mv "$backup" "$target"
  /usr/bin/open -n -- "$target"
  exit 1
fi
rm -rf "$backup" "$work_dir"
