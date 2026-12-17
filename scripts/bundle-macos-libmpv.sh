#!/usr/bin/env bash
# Bundles Homebrew's libmpv and every library it needs into $1 (the app's macOS runtime folder), pointed at
# @loader_path and ad-hoc signed, so the app runs on Macs without Homebrew.
#
# Homebrew builds FFmpeg without libxml2, which leaves out the DASH demuxer, so no DASH source could play on
# a Mac. FFmpeg is rebuilt here from Homebrew's own formula with --enable-libxml2 added (same version, so
# libmpv's links stay valid; libxml2 comes from macOS itself).
set -euo pipefail
dir=${1:?usage: bundle-macos-libmpv.sh <runtime dir>}

brew install mpv dylibbundler

if ! "$(brew --prefix ffmpeg)/bin/ffmpeg" -hide_banner -demuxers 2>/dev/null | grep -qw dash; then
  brew tap-new --no-git nolvio/local >/dev/null
  formula="$(brew --repository nolvio/local)/Formula/ffmpeg.rb"
  # The exact formula source of the installed bottle, from the commit Homebrew's API names.
  head=$(curl -fsSL https://formulae.brew.sh/api/formula/ffmpeg.json | jq -r .tap_git_head)
  curl -fsSL "https://raw.githubusercontent.com/Homebrew/homebrew-core/${head}/Formula/f/ffmpeg.rb" -o "$formula"
  grep -q -- '--enable-openssl' "$formula" ||
    { echo "Homebrew's ffmpeg formula changed; update this script" >&2; head -n 20 "$formula" >&2; exit 1; }
  sed -i '' 's/--enable-openssl/--enable-openssl --enable-libxml2/' "$formula"
  brew uninstall --ignore-dependencies ffmpeg
  brew install --build-from-source nolvio/local/ffmpeg
fi
"$(brew --prefix ffmpeg)/bin/ffmpeg" -hide_banner -demuxers | grep -qw dash ||
  { echo "FFmpeg still has no DASH demuxer" >&2; exit 1; }

mkdir -p "$dir"
cp "$(brew --prefix mpv)/lib/libmpv.2.dylib" "$dir/"
chmod u+w "$dir/libmpv.2.dylib"
dylibbundler -of -b -x "$dir/libmpv.2.dylib" -d "$dir" -p @loader_path/
install_name_tool -id @rpath/libmpv.2.dylib "$dir/libmpv.2.dylib"
# dylibbundler can add @loader_path/ twice, and Xcode's linker refuses a duplicate LC_RPATH.
for lib in "$dir"/*.dylib; do
  while [ "$(otool -l "$lib" | grep -A2 LC_RPATH | grep -c 'path @loader_path/ ')" -gt 1 ]; do
    install_name_tool -delete_rpath @loader_path/ "$lib"
  done
done
# Editing a library breaks its signature, and Apple silicon refuses unsigned code: sign ad hoc.
for lib in "$dir"/*.dylib; do codesign --force --sign - "$lib"; done
if otool -L "$dir"/*.dylib | grep -E '/(opt/homebrew|usr/local)/'; then
  echo "A bundled library still points into Homebrew" >&2
  exit 1
fi
