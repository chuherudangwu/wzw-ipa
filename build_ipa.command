#!/bin/bash
# 在 macOS 上本地出包：双击运行，或 bash build_ipa.command
set -euo pipefail
cd "$(dirname "$0")"

if ! command -v xcodegen >/dev/null 2>&1; then
  echo "缺少 xcodegen，先执行: brew install xcodegen"
  exit 1
fi

xcodegen generate --spec project.yml --project .

xcodebuild \
  -project WZW.xcodeproj \
  -scheme WZW \
  -configuration Release \
  -sdk iphoneos \
  -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  CODE_SIGN_ENTITLEMENTS="" \
  ONLY_ACTIVE_ARCH=NO \
  ARCHS=arm64 \
  build

APP="build/Build/Products/Release-iphoneos/WZW.app"
test -d "$APP"

rm -rf out
mkdir -p out/Payload
cp -R "$APP" out/Payload/
find out/Payload -name "*.dSYM" -prune -exec rm -rf {} +

cd out
zip -qry "王中王.ipa" Payload
cd ..

echo "--------------------------------------------------"
echo "IPA: $(pwd)/out/王中王.ipa"
echo "大小: $(du -h out/王中王.ipa | cut -f1)"
echo "--------------------------------------------------"
