#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
: "${APKTOOL:?ruta de apktool.jar}" "${ECJ:?ruta de ecj.jar}" "${ANDROID_JAR:?ruta de android.jar}"

BUILD_FLAVOR="${BUILD_FLAVOR:-oficial}"
case "$BUILD_FLAVOR" in
  oficial)
    VERSION_NAME="${VERSION_NAME:-2.2.0}"
    VERSION_CODE="${VERSION_CODE:-20}"
    ;;
  pruebas)
    VERSION_NAME="${VERSION_NAME:-2.2p1}"
    VERSION_CODE="${VERSION_CODE:-20}"
    ;;
  *)
    echo "BUILD_FLAVOR inválido: '$BUILD_FLAVOR' (usa 'oficial' o 'pruebas')" >&2
    exit 1
    ;;
esac
export BUILD_FLAVOR VERSION_NAME VERSION_CODE

mkdir -p build
if [[ ! -f build/base.apk ]]; then
  curl -fL https://github.com/Masterpet22/xuper-ff/releases/download/v2.1.0/Xuper-FF-2.1-FireTV.apk -o build/base.apk
fi
echo "6a1a717bbcfdba79dbd1b20021c2ccf2171d18760bdd639729bc9b5cd6810795  build/base.apk" | sha256sum -c -
java -jar "$APKTOOL" d -r -f build/base.apk -o build/base
rm -rf build/base/smali_classes4 build/out build/dex build/gen
if [[ -d player ]]; then cp -R player/. build/base/smali_classes2/; fi
rm -f build/base/smali_classes2/com/xupertv/plus/tv/Timeline.smali build/base/smali_classes2/com/xupertv/plus/tv/FastTV.smali build/base/smali_classes2/com/xupertv/plus/tv/FastTV\$*.smali
rm -f build/base/smali_classes3/rd/Data.smali build/base/smali_classes3/rd/Feeds.smali build/base/smali_classes3/rd/Feeds\$*.smali
cp -R ui build/base/smali_classes4
cat src/ffTitles.smali >>build/base/smali/com/xupertv/plus/tv/NativeTvController.smali
python3 scripts/patch_native_slot.py
mkdir -p build/out build/dex build/gen
python3 scripts/check_rd_streams.py
python3 scripts/gen_rd_data.py build/gen/rd/Data.java --asset build/base/assets/rd.json
java -jar "$APKTOOL" b build/base -o build/assembled.apk
java -jar "$ECJ" -8 -warn:none -encoding UTF-8 -bootclasspath "$ANDROID_JAR" -d build/out src/*.java build/gen/rd/Data.java
d8 --min-api 26 --lib "$ANDROID_JAR" --classpath build/out --output build/dex build/out/com/xupertv/plus/tv/Panels*.class build/out/com/xupertv/plus/tv/Modals*.class build/out/com/xupertv/plus/tv/Tmdb*.class build/out/com/xupertv/plus/tv/DetailMeta*.class build/out/com/xupertv/plus/tv/SearchHistory*.class build/out/com/xupertv/plus/tv/Backup*.class build/out/com/xupertv/plus/tv/Timeline*.class build/out/com/xupertv/plus/tv/FastTV*.class build/out/com/xupertv/plus/tv/PlayerFix*.class build/out/com/xupertv/plus/tv/PlayerControls*.class build/out/com/xupertv/plus/tv/MemoryGuard*.class build/out/com/xupertv/plus/tv/PosterLoader*.class build/out/com/xupertv/plus/tv/Guide*.class build/out/com/xupertv/plus/tv/FilmStrip*.class build/out/rd/Data.class build/out/rd/Feeds*.class
python3 tests/check.py
python3 tests/navigation.py
python3 tests/unit_perf.py
python3 package.py
zipalign -p -f 4 build/unsigned.apk build/aligned.apk
if [[ -n "${KEYSTORE:-}" ]]; then
  OUT_APK="build/Xuper-FF-${VERSION_NAME}-FireTV-${BUILD_FLAVOR}.apk"
  SIGN_ARGS=(sign --ks "$KEYSTORE" --ks-pass "file:${PASSWORD_FILE:?ruta al archivo de contraseña}" --v4-signing-enabled false)
  if [[ -n "${KEY_ALIAS:-}" ]]; then
    SIGN_ARGS+=(--ks-key-alias "$KEY_ALIAS")
  fi
  if [[ -n "${KEY_PASSWORD_FILE:-}" ]]; then
    SIGN_ARGS+=(--key-pass "file:$KEY_PASSWORD_FILE")
  fi
  apksigner "${SIGN_ARGS[@]}" --out "$OUT_APK" build/aligned.apk
  apksigner verify --verbose "$OUT_APK"
  zipalign -c -p 4 "$OUT_APK"
  if command -v aapt2 >/dev/null 2>&1; then
    aapt2 dump badging "$OUT_APK" | grep -E "package:|application-label"
  fi
  sha256sum "$OUT_APK"
fi
