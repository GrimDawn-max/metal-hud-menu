#!/bin/zsh
# Build MetalHUDmenu.app (Release) without an Apple developer account (2026-12-13):
# - Xcode 27.2 on the GamesDrive, without changing xcode-select
# - signed with the local "CODiagTool Local Signing" certificate from its own keychain (no password prompts),
#   so macOS permissions survive rebuilds; ad hoc if that keychain isn't on this Mac
# - user-script sandboxing off: the NativeHUD build phase compiles sources outside the declared inputs
set -euo pipefail
cd "${0:A:h}"
XC=/Volumes/GamesDrive/Xcode/Xcode-27.2.app/Contents/Developer
[[ -z "${DEVELOPER_DIR:-}" && -d "$XC" ]] && export DEVELOPER_DIR="$XC"
KC="$HOME/Library/Keychains/cotools-signing.keychain-db"; KP="$HOME/Library/Application Support/COTools/signing-keychain.pass"
if [[ -f "$KC" && -f "$KP" ]]; then
  security unlock-keychain -p "$(cat "$KP")" "$KC"
  SIGN=(CODE_SIGN_STYLE=Manual DEVELOPMENT_TEAM= "CODE_SIGN_IDENTITY=CODiagTool Local Signing" "OTHER_CODE_SIGN_FLAGS=--keychain $KC")
else
  SIGN=(CODE_SIGN_STYLE=Manual DEVELOPMENT_TEAM= CODE_SIGN_IDENTITY=-)
fi
xcodebuild -project MetalHUDmenu.xcodeproj -scheme MetalHUDmenu -configuration Release -derivedDataPath build -quiet \
  ENABLE_USER_SCRIPT_SANDBOXING=NO "${SIGN[@]}"
print "built $PWD/build/Build/Products/Release/MetalHUDmenu.app"
