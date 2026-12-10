Nima o'zgardi (v2 dan v3 ga)

O'zgarish	Sabab
1	connect-client alpha11 → 1.0.0-rc01	alpha11 compileSdk 35 talab qiladi, lekin AGP 8.5.2 maksimal 34 ni qo'llaydi. rc01 compileSdk 34 bilan ishlaydi
2	compileSdk 35 urinishi olib tashlandi	Kerak emas, chunki kutubxona versiyasi tushirildi
3	HealthConnectKt.kt da getSdkStatus(ctx, HC_PKG) → getSdkStatus(ctx)	Ikkinchi parametr faqat alpha versiyalarda bor, rc01/1.0.0da yo'q

Qolgan hammasi (StepBridge, Manifest, index.html) o'zgarishsiz qoladi.

patch.py

#!/usr/bin/env python3
# Agent Lumen safe patch v3
# Maqsad:
# 1) Health Connect qoladi, versiyasi compileSdk 34 bilan mos qilib tushiriladi.
# 2) Soat bo'lmasa, telefon step counter sensoridan qadam olinadi.
# 3) MainActivity katta buzilmaydi: alohida StepBridge.java qo'shiladi.

import io
import os
import sys

ok = []
fail = []

def read(path):
    with io.open(path, "r", encoding="utf-8") as f:
        return f.read()

def write(path, text):
    with io.open(path, "w", encoding="utf-8") as f:
        f.write(text)

def replace_once(path, old, new, label, required=True):
    if not os.path.exists(path):
        msg = label + " -> fayl topilmadi: " + path
        (fail if required else ok).append(msg)
        return False

    s = read(path)
    if old not in s:
        msg = label + " -> anchor topilmadi"
        if required:
            fail.append(msg)
        else:
            ok.append(msg + " (o'tkazildi)")
        return False

    write(path, s.replace(old, new, 1))
    ok.append(label)
    return True

def add_if_missing(path, marker, anchor, block, label):
    if not os.path.exists(path):
        fail.append(label + " -> fayl topilmadi: " + path)
        return False
    s = read(path)
    if marker in s:
        ok.append(label + " (allaqachon bor)")
        return True
    if anchor not in s:
        fail.append(label + " -> anchor topilmadi")
        return False
    write(path, s.replace(anchor, block + anchor, 1))
    ok.append(label)
    return True

# ---------------------------------------------------------------------
# 1. Health Connect versiyasini compileSdk 34 bilan mos qilib tushirish
# alpha11 compileSdk 35 talab qiladi, AGP 8.5.2 maksimal 34 ni qo'llaydi.
# rc01 / 1.0.0 compileSdk 34 bilan ishlaydi.
# ---------------------------------------------------------------------
replace_once(
    "app/build.gradle",
    "connect-client:1.1.0-alpha11",
    "connect-client:1.0.0-rc01",
    "1. Health Connect 1.0.0-rc01 ga tushirildi"
)

# ---------------------------------------------------------------------
# 1b. getSdkStatus API: alpha versiyada 2 parametr, rc01/1.0.0 da 1 parametr
# ---------------------------------------------------------------------
replace_once(
    "app/src/main/java/uz/lumen/agent/HealthConnectKt.kt",
    "HealthConnectClient.getSdkStatus(ctx, HC_PKG)",
    "HealthConnectClient.getSdkStatus(ctx)",
    "1b. getSdkStatus API 1.0.0 bilan mos qilindi"
)

# ---------------------------------------------------------------------
# 2. Manifest: qadam sensori ruxsati
# ACTIVITY_RECOGNITION Android 10+ da kerak.
# uses-feature required=false: sensori yo'q telefonlarda ham APK o'rnatiladi.
# ---------------------------------------------------------------------
manifest_perm = '    <uses-permission android:name="android.permission.ACTIVITY_RECOGNITION" />'
manifest_feature = '    <uses-feature android:name="android.hardware.sensor.stepcounter" android:required="false" />'

if os.path.exists("app/src/main/AndroidManifest.xml"):
    man = read("app/src/main/AndroidManifest.xml")
    changed = False
    if manifest_perm not in man:
        if '    <uses-permission android:name="android.permission.VIBRATE" />' in man:
            man = man.replace(
                '    <uses-permission android:name="android.permission.VIBRATE" />',
                '    <uses-permission android:name="android.permission.VIBRATE" />\n' + manifest_perm,
                1
            )
            changed = True
        else:
            fail.append("2a. ACTIVITY_RECOGNITION qo'shilmadi -> VIBRATE anchor topilmadi")
    if manifest_feature not in man:
        if "<queries>" in man:
            man = man.replace("<queries>", manifest_feature + "\n\n    <queries>", 1)
            changed = True
        else:
            fail.append("2b. stepcounter uses-feature qo'shilmadi -> <queries> anchor topilmadi")
    if changed:
        write("app/src/main/AndroidManifest.xml", man)
        ok.append("2. Manifestga ACTIVITY_RECOGNITION va stepcounter qo'shildi")
    else:
        ok.append("2. Manifest o'zgarishsiz: qadam ruxsati allaqachon bor")
else:
    fail.append("2. Manifest topilmadi")

# ---------------------------------------------------------------------
# 3. StepBridge.java qo'shish
# MainActivity ichiga katta metodlar tiqmaymiz. Alohida sinf kamroq xavfli.
# ---------------------------------------------------------------------
step_bridge = r'''package uz.lumen.agent;

import android.Manifest;
import android.app.Activity;
import android.content.pm.PackageManager;
import android.hardware.Sensor;
import android.hardware.SensorEvent;
import android.hardware.SensorEventListener;
import android.hardware.SensorManager;
import android.os.Build;
import android.webkit.JavascriptInterface;
import android.webkit.WebView;

public class StepBridge {

    private final Activity activity;
    private final WebView web;
    private SensorManager sensorManager;
    private SensorEventListener listener;
    private boolean waiting = false;

    public StepBridge(Activity activity, WebView web) {
        this.activity = activity;
        this.web = web;
    }

    @JavascriptInterface
    public boolean hasStepSensor() {
        try {
            SensorManager sm = (SensorManager) activity.getSystemService(Activity.SENSOR_SERVICE);
            if (sm == null) return false;
            return sm.getDefaultSensor(Sensor.TYPE_STEP_COUNTER) != null;
        } catch (Throwable t) {
            return false;
        }
    }

    @JavascriptInterface
    public boolean canReadActivity() {
        try {
            if (Build.VERSION.SDK_INT < 29) return true;
            return activity.checkSelfPermission(Manifest.permission.ACTIVITY_RECOGNITION)
                    == PackageManager.PERMISSION_GRANTED;
        } catch (Throwable t) {
            return false;
        }
    }

    @JavascriptInterface
    public void requestActivity() {
        try {
            if (Build.VERSION.SDK_INT >= 29) {
                activity.requestPermissions(
                        new String[]{Manifest.permission.ACTIVITY_RECOGNITION},
                        105
                );
            }
        } catch (Throwable ignored) {
        }
    }

    @JavascriptInterface
    public void readPhoneSteps() {
        activity.runOnUiThread(new Runnable() {
            @Override
            public void run() {
                readNowOnUi();
            }
        });
    }

    private void readNowOnUi() {
        if (waiting) return;

        try {
            sensorManager = (SensorManager) activity.getSystemService(Activity.SENSOR_SERVICE);
            if (sensorManager == null) {
                send(-1);
                return;
            }

            Sensor sensor = sensorManager.getDefaultSensor(Sensor.TYPE_STEP_COUNTER);
            if (sensor == null) {
                send(-1);
                return;
            }

            waiting = true;

            listener = new SensorEventListener() {
                @Override
                public void onSensorChanged(SensorEvent event) {
                    if (!waiting) return;
                    waiting = false;

                    long value = -1;
                    try {
                        if (event.values != null && event.values.length > 0) {
                            value = (long) event.values[0];
                        }
                    } catch (Throwable ignored) {
                    }

                    cleanup();
                    send(value);
                }

                @Override
                public void onAccuracyChanged(Sensor sensor, int accuracy) {
                }
            };

            boolean ok = sensorManager.registerListener(
                    listener,
                    sensor,
                    SensorManager.SENSOR_DELAY_NORMAL
            );

            if (!ok) {
                waiting = false;
                cleanup();
                send(-1);
                return;
            }

            web.postDelayed(new Runnable() {
                @Override
                public void run() {
                    if (waiting) {
                        waiting = false;
                        cleanup();
                        send(-1);
                    }
                }
            }, 4000);

        } catch (Throwable t) {
            waiting = false;
            cleanup();
            send(-1);
        }
    }

    private void cleanup() {
        try {
            if (sensorManager != null && listener != null) {
                sensorManager.unregisterListener(listener);
            }
        } catch (Throwable ignored) {
        }
        listener = null;
    }

    private void send(final long steps) {
        try {
            activity.runOnUiThread(new Runnable() {
                @Override
                public void run() {
                    web.evaluateJavascript(
                            "window.onPhoneSteps && window.onPhoneSteps(" + steps + ")",
                            null
                    );
                }
            });
        } catch (Throwable ignored) {
        }
    }
}
'''

os.makedirs("app/src/main/java/uz/lumen/agent", exist_ok=True)
write("app/src/main/java/uz/lumen/agent/StepBridge.java", step_bridge)
ok.append("3. StepBridge.java qo'shildi")

# ---------------------------------------------------------------------
# 4. MainActivity: StepBridge ni WebView'ga ulash
# Faqat bitta qator qo'shiladi.
# ---------------------------------------------------------------------
bridge_marker = 'web.addJavascriptInterface(new StepBridge(this, web), "LumenSteps");'
bridge_anchor = '        web.addJavascriptInterface(new NativeBridge(), "LumenNative");'

add_if_missing(
    "app/src/main/java/uz/lumen/agent/MainActivity.java",
    bridge_marker,
    bridge_anchor + "\n",
    "        web.addJavascriptInterface(new StepBridge(this, web), \"LumenSteps\");\n",
    "4. MainActivity ga LumenSteps bridge qo'shildi"
)

# ---------------------------------------------------------------------
# 5. index.html: Health Connect tugmasi telefon sensorini ham ishga tushiradi
# Katta ACTIONS.hkSync blokini almashtirmaymiz. Faqat NAT.hcSync() dan keyin
# telefon qadamini 2.5 soniyada so'raymiz.
# ---------------------------------------------------------------------
replace_once(
    "app/src/main/assets/index.html",
    "    NAT.hcSync();\n    return;",
    "    NAT.hcSync();\n    setTimeout(function () { phoneSteps(); }, 2500);\n    return;",
    "5. hkSync Health Connect'dan keyin telefon qadamini ham so'raydi"
)

phone_js_marker = "function phoneSteps() {"
phone_js_anchor = "window.onHealthSync = function (e) {"

phone_js = r'''
function phoneSteps() {
  var S = window.LumenSteps || null;
  if (!S || !S.hasStepSensor || !S.readPhoneSteps) { return false; }

  var has = false;
  try { has = S.hasStepSensor(); } catch (e) { return false; }
  if (!has) { return false; }

  try {
    if (S.canReadActivity && !S.canReadActivity()) {
      if (S.requestActivity) { S.requestActivity(); }
      hkErr = 'Qadamni telefondan olish uchun \u201cJismoniy faollik\u201d ruxsatini bering, keyin tugmani yana bosing.';
      hkBusy = false;
      if (view === 'sec' && sec === 'hea') { buildSec(); }
      return true;
    }
    S.readPhoneSteps();
    return true;
  } catch (e) {
    return false;
  }
}

window.onPhoneSteps = function (steps) {
  steps = Number(steps);
  if (!steps || steps < 0) {
    hkBusy = false;
    if (!hkErr) { hkErr = 'Telefon qadam sensori javob bermadi.'; }
    if (view === 'sec' && sec === 'hea') { buildSec(); }
    return;
  }

  var today = dkey();
  settings.stepBase = settings.stepBase || {};

  // eski bazalarni ko'paytirib yubormaymiz
  var keys = Object.keys(settings.stepBase);
  if (keys.length > 7) {
    keys.sort();
    for (var i = 0; i < keys.length - 7; i++) {
      delete settings.stepBase[keys[i]];
    }
  }

  // TYPE_STEP_COUNTER telefon qayta yoqilgandan beri jami qadamni beradi.
  // Birinchi marta faqat bazani saqlaymiz.
  if (settings.stepBase[today] === undefined || settings.stepBase[today] > steps) {
    settings.stepBase[today] = steps;
    LS.set('lumen_settings', settings);
    hkBusy = false;
    hkErr = 'Telefon qadam sensori tayyor. Bugungi farqni ko\u2018rish uchun biroz yuring va yana bosing.';
    if (view === 'sec' && sec === 'hea') { buildSec(); }
    return;
  }

  var todaySteps = Math.max(0, Math.round(steps - settings.stepBase[today]));

  DATA.hk[today] = DATA.hk[today] || {};

  // Health Connect qadam bergan bo'lsa, uni ustidan yozmaymiz.
  if (DATA.hk[today].steps === undefined || DATA.hk[today].steps === 0) {
    DATA.hk[today].steps = todaySteps;
  }

  settings.hkSyncAt = Date.now();
  LS.set('lumen_settings', settings);
  saveData();

  hkBusy = false;
  if (!hkErr || hkErr.indexOf('Health Connect') >= 0) {
    hkErr = todaySteps === 0
      ? 'Telefon qadami ulandi. Hozircha yangi qadam yo\u2018q.'
      : 'Qadam telefondan olindi: ' + todaySteps;
  }

  if (view === 'sec' && sec === 'hea') { buildSec(); }
  else if (view === 'home') { buildHome(); }
};

'''

add_if_missing(
    "app/src/main/assets/index.html",
    phone_js_marker,
    phone_js_anchor,
    phone_js,
    "6. index.html ga phoneSteps va onPhoneSteps qo'shildi"
)

# ---------------------------------------------------------------------
# Natija
# ---------------------------------------------------------------------
print("")
print("=== Agent Lumen safe patch v3 natijasi ===")
for x in ok:
    print("OK   " + x)
for x in fail:
    print("XATO " + x)
print("")

if fail:
    print("Patch to'liq qo'llanmadi. Yuqoridagi XATO qatorini yuboring.")
    sys.exit(1)

print("Hammasi qo'llandi. Endi APK yig'ish davom etadi.")

Qanday joylash

1. GitHub’da patch.py faylini oching, qalam belgisini bosing.
2. Ichidagi hammasini o‘chirib, yuqoridagi kod blokini (`` dan `` gacha, ichidagi matnni) to‘liq joylang.
3. Commit nomiga Fix Health Connect version to match compileSdk 34 yozing.
4. Commit changes bosing.

Workflow’ga tegmang, u to‘g‘ri turibdi. Yangi build avtomatik boshlanadi.

Agar yana xato chiqsa

Tuzatishlarni qo‘llash bosqichida 6 ta OK chiqishi kerak. Agar 1. Health Connect 1.0.0-rc01 ga tushirildi -> anchor topilmadi chiqsa, demak setup.sh da kutubxona qatori boshqacha yozilgan — shuni menga ayting, v3ni moslashtiraman.

Agar APK yigish bosqichida yana qizil chiqsa, What went wrong ostidagi 5–10 qatorni yuboring. Endi xato Health Connect’dan bo‘lmasligi kerak, chunki rc01 versiyasi compileSdk 34 bilan rasmiy mos.
