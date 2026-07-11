#!/bin/bash
# App Store'a yüklenecek .ipa üretir.
#
# Neden düz `flutter build ipa` değil: takımda kayıtlı iOS cihazı olmadığı için
# Xcode arşiv adımında development profili oluşturamıyor ("Your team has no
# devices" hatası). Bu betik arşivi imzasız alır, imzalamayı export adımına
# bırakır; orada Xcode cihaz gerektirmeyen App Store dağıtım profilini
# -allowProvisioningUpdates ile kendisi oluşturur/yeniler (Xcode'da Apple
# hesabının oturum açık olması gerekir).
#
# Çıktı: build/ios/ipa/Minans.ipa
set -euo pipefail
cd "$(dirname "$0")/.."

flutter build ios --config-only --release

xcodebuild -workspace ios/Runner.xcworkspace -scheme Runner -configuration Release \
  -destination 'generic/platform=iOS' \
  archive -archivePath build/ios/archive/Runner.xcarchive \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY=

xcodebuild -exportArchive \
  -archivePath build/ios/archive/Runner.xcarchive \
  -exportOptionsPlist ios/ExportOptions.plist \
  -exportPath build/ios/ipa \
  -allowProvisioningUpdates

echo "✅ IPA hazır: build/ios/ipa/Minans.ipa"
