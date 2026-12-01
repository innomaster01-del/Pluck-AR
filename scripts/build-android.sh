#!/usr/bin/env bash
# Builds android/app/build/outputs/apk/debug/app-debug.apk
set -euo pipefail
cd "$(dirname "$0")/.."
npm install --no-audit --no-fund
bash scripts/vendor.sh
[ -d android ] || npx cap add android
MAN=android/app/src/main/AndroidManifest.xml
# camera + audio permissions (the WebView asks the user at runtime)
grep -q 'android.permission.CAMERA' "$MAN" || sed -i 's|<application|<uses-permission android:name="android.permission.CAMERA" />\n    <uses-permission android:name="android.permission.MODIFY_AUDIO_SETTINGS" />\n    <uses-permission android:name="android.permission.VIBRATE" />\n    <uses-feature android:name="android.hardware.camera" android:required="false" />\n    <uses-feature android:name="android.hardware.camera.front" android:required="false" />\n\n    <application|' "$MAN"
# keep the screen awake while playing
ACT=$(find android/app/src/main/java -name MainActivity.java)
if ! grep -q FLAG_KEEP_SCREEN_ON "$ACT"; then
  python3 - "$ACT" <<'PY'
import sys,re
p=sys.argv[1]; s=open(p).read()
s=s.replace('import com.getcapacitor.BridgeActivity;','import android.os.Bundle;\nimport android.view.WindowManager;\nimport com.getcapacitor.BridgeActivity;')
s=re.sub(r'public class MainActivity extends BridgeActivity \{\s*\}',
 'public class MainActivity extends BridgeActivity {\n    @Override\n    public void onCreate(Bundle savedInstanceState) {\n        super.onCreate(savedInstanceState);\n        getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);\n    }\n}',s)
open(p,'w').write(s)
PY
fi
# app icon
RES=android/app/src/main/res
rm -rf "$RES/mipmap-anydpi-v26"
cp -r assets/android/* "$RES/"
npx cap sync android
cd android && chmod +x gradlew && ./gradlew --no-daemon assembleDebug
ls -la app/build/outputs/apk/debug/
