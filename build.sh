#!/bin/zsh
# SnowTale'i derle ve çalıştır (macOS 13.0+)
set -e
cd "$(dirname "$0")"
ARCH="$(uname -m)"
swiftc -O -target "${ARCH}-apple-macos13.0" -Xlinker -dead_strip Sources/*.swift -o WinterIsComing || exit 1
echo "Derleme tamamlandı ❄︎ Menü çubuğundaki ❄︎ simgesinden ayarları açabilir veya uygulamadan çıkabilirsiniz."
./WinterIsComing
