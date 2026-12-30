#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
: "${APKTOOL:?ruta de apktool.jar}" "${ECJ:?ruta de ecj.jar}" "${ANDROID_JAR:?ruta de android.jar}"
mkdir -p build
if [[ ! -f build/base.apk ]]; then
  curl -fL https://github.com/Masterpet22/xuper-ff/releases/download/v2.1.0/Xuper-FF-2.1-FireTV.apk -o build/base.apk
fi
echo "6a1a717bbcfdba79dbd1b20021c2ccf2171d18760bdd639729bc9b5cd6810795  build/base.apk" | sha256sum -c -
java -jar "$APKTOOL" d -r -f build/base.apk -o build/base
rm -rf build/base/smali_classes4 build/out build/dex
cp -R player/. build/base/smali_classes2/
cp -R channels/. build/base/smali_classes3/
rm -f build/base/smali_classes3/rd/Feeds.smali build/base/smali_classes3/rd/Feeds\$*.smali
cp -R ui build/base/smali_classes4
cat src/ffTitles.smali >>build/base/smali/com/xupertv/plus/tv/NativeTvController.smali
java -jar "$APKTOOL" b build/base -o build/assembled.apk
mkdir -p build/out build/dex
java -jar "$ECJ" -8 -warn:none -encoding UTF-8 -bootclasspath "$ANDROID_JAR" -d build/out src/*.java
d8 --min-api 26 --lib "$ANDROID_JAR" --classpath build/out --output build/dex build/out/com/xupertv/plus/tv/Panels*.class build/out/com/xupertv/plus/tv/Guide*.class build/out/com/xupertv/plus/tv/FilmStrip*.class build/out/rd/Feeds*.class
python3 tests/check.py
python3 tests/navigation.py
python3 tests/unit_perf.py
python3 package.py
zipalign -p -f 4 build/unsigned.apk build/aligned.apk
if [[ -n "${KEYSTORE:-}" ]]; then
  apksigner sign --ks "$KEYSTORE" --ks-pass "file:${PASSWORD_FILE:?ruta al archivo de contraseña}" --v4-signing-enabled false --out build/Xuper-FF-2.2-FireTV.apk build/aligned.apk
  apksigner verify --verbose build/Xuper-FF-2.2-FireTV.apk
  zipalign -c -p 4 build/Xuper-FF-2.2-FireTV.apk
  sha256sum build/Xuper-FF-2.2-FireTV.apk
fi
