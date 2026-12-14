#!/bin/zsh
# SnowTale.app dosyasını macOS 13.0+ için Apple Silicon ve Intel destekli evrensel uygulama olarak derler.
# SnowTale.app dosyasını açarak kar yağışını başlatın; kontrol paneli menü çubuğundaki ❄︎ simgesindedir.
set -euo pipefail
cd "$(dirname "$0")"

DEST="${1:-$HOME/Applications}"
APP="$DEST/SnowTale.app"

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources/Music"

ARCHS="${ARCHS:-universal}"
case "$ARCHS" in
    intel|x86_64)
        swiftc -O -target x86_64-apple-macos13.0 -Xlinker -dead_strip Sources/*.swift -o "$APP/Contents/MacOS/WinterIsComing"
        ;;
    arm64)
        swiftc -O -target arm64-apple-macos13.0 -Xlinker -dead_strip Sources/*.swift -o "$APP/Contents/MacOS/WinterIsComing"
        ;;
    universal)
        swiftc -O -target arm64-apple-macos13.0 -Xlinker -dead_strip Sources/*.swift -o "$APP/Contents/MacOS/WinterIsComing_arm64"
        swiftc -O -target x86_64-apple-macos13.0 -Xlinker -dead_strip Sources/*.swift -o "$APP/Contents/MacOS/WinterIsComing_x86_64"
        lipo -create -output "$APP/Contents/MacOS/WinterIsComing" \
            "$APP/Contents/MacOS/WinterIsComing_arm64" \
            "$APP/Contents/MacOS/WinterIsComing_x86_64"
        rm -f "$APP/Contents/MacOS/WinterIsComing_arm64" "$APP/Contents/MacOS/WinterIsComing_x86_64"
        ;;
    *)
        echo "ARCHS değeri universal, intel/x86_64 veya arm64 olmalı." >&2
        exit 2
        ;;
esac
strip -x "$APP/Contents/MacOS/WinterIsComing"

if [ -d "assets/music" ]; then
    cp -f assets/music/*.mp3 "$APP/Contents/Resources/Music/"
fi
if [ -f "assets/AppIcon.icns" ]; then
    cp -f "assets/AppIcon.icns" "$APP/Contents/Resources/AppIcon.icns"
fi
if [ -f "assets/screensaver_bg.jpg" ]; then
    cp -f "assets/screensaver_bg.jpg" "$APP/Contents/Resources/screensaver_bg.jpg"
fi

cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>CFBundleName</key>
	<string>SnowTale</string>
	<key>CFBundleDisplayName</key>
	<string>SnowTale</string>
	<key>CFBundleExecutable</key>
	<string>WinterIsComing</string>
	<key>CFBundleIdentifier</key>
	<string>com.snowtale.desktop</string>
	<key>CFBundleIconFile</key>
	<string>AppIcon</string>
	<key>CFBundleShortVersionString</key>
	<string>1.8.0</string>
	<key>CFBundleVersion</key>
	<string>1.7.0</string>
	<key>CFBundleDevelopmentRegion</key>
	<string>tr</string>
	<key>CFBundleLocalizations</key>
	<array>
		<string>tr</string>
	</array>
	<key>CFBundlePackageType</key>
	<string>APPL</string>
	<key>LSMinimumSystemVersion</key>
	<string>13.0</string>
	<key>LSUIElement</key>
	<true/>
	<key>NSHighResolutionCapable</key>
	<true/>
</dict>
</plist>
PLIST

xattr -cr "$APP" >/dev/null 2>&1 || true
codesign --force --deep --sign - --identifier "com.snowtale.desktop" "$APP" >/dev/null 2>&1 || true

echo "❄︎ Uygulama oluşturuldu (macOS 13.0+ · $ARCHS): $APP"
echo "   Uygulamayı çift tıklayın veya open \"$APP\" komutuyla başlatın."
