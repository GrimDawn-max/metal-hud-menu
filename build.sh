#!/bin/zsh
# Build MetalHUDmenu.app (Release) without an Apple developer account.
# - Uses the Xcode that xcode-select points at, or the one in DEVELOPER_DIR.
# - Signs ad hoc by default. To sign with your own certificate (so macOS permissions survive rebuilds), set
#   MHUD_SIGN_IDENTITY to its name, and MHUD_KEYCHAIN to its keychain if that isn't on your search list.
# - Machine-specific settings can go in build.local.sh beside this script (not tracked by git); it is read first.
# - User-script sandboxing is turned off: the NativeHUD build phase compiles sources outside the declared inputs,
#   which Xcode 27's sandbox refuses.
set -euo pipefail
cd "${0:A:h}"
[[ -f build.local.sh ]] && source ./build.local.sh
SIGN=(CODE_SIGN_STYLE=Manual DEVELOPMENT_TEAM= "CODE_SIGN_IDENTITY=${MHUD_SIGN_IDENTITY:--}")
[[ -n "${MHUD_KEYCHAIN:-}" ]] && SIGN+=("OTHER_CODE_SIGN_FLAGS=--keychain $MHUD_KEYCHAIN")
xcodebuild -project MetalHUDmenu.xcodeproj -scheme MetalHUDmenu -configuration Release -derivedDataPath build -quiet \
  ENABLE_USER_SCRIPT_SANDBOXING=NO "${SIGN[@]}"
print "built $PWD/build/Build/Products/Release/MetalHUDmenu.app"
