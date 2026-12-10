#!/usr/bin/env python3
# Agent Lumen safe patch v4
# Health Connect qoladi, telefon qadam sensori qo'shiladi,
# Gemini invalid argument xatosi uchun thinkingConfig olib tashlanadi.

import io
import os
import re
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
        if required:
            fail.append(msg)
        else:
            ok.append(msg + " (o'tkazildi)")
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


def add_if_missing(path, marker, anchor, block, label, required=True):
    if not os.path.exists(path):
        msg = label + " -> fayl topilmadi: " + path
        if required:
            fail.append(msg)
        else:
            ok.append(msg + " (o'tkazildi)")
        return False

    s = read(path)
    if marker in s:
        ok.append(label + " (allaqachon bor)")
        return True

    if anchor not in s:
        msg = label + " -> anchor topilmadi"
        if required:
            fail.append(msg)
        else:
            ok.append(msg + " (o'tkazildi)")
        return False

    write(path, s.replace(anchor, block + anchor, 1))
    ok.append(label)
    return True


def replace_all_soft(path, replacements, label):
    if not os.path.exists(path):
        ok.append(label + " -> fayl yo'q, o'tkazildi")
        return False

    s = read(path)
    old_s = s
    for old, new in replacements:
        s = s.replace(old, new)

    if s != old_s:
        write(path, s)
        ok.append(label)
        return True

    ok.append(label + " (o'zgarish kerak emas)")
    return False


# ---------------------------------------------------------------------
# 1. Health Connect versiyasini compileSdk 34 bilan mos qilish
# alpha11 compileSdk 35 talab qilgan edi. alpha07 compileSdk 34 bilan mosroq.
# ---------------------------------------------------------------------
replace_once(
    "app/build.gradle",
    "connect-client:1.1.0-alpha11",
    "connect-client:1.1.0-alpha07",
    "1. Health Connect 1.1.0-alpha07 ga tushirildi"
)

# ---------------------------------------------------------------------
# 1b. getSdkStatus API mosligi
# Agar alpha07 bu shaklni ishlatsa, yaxshi. Anchor topilmasa ham buildni to'xtatmaymiz.
# ---------------------------------------------------------------------
replace_once(
    "app/src/main/java/uz/lumen/agent/HealthConnectKt.kt",
    "HealthConnectClient.getSdkStatus(ctx, HC_PKG)",
    "HealthConnectClient.getSdkStatus(ctx)",
    "1b. getSdkStatus API mos qilindi",
    required=False
)

# ---------------------------------------------------------------------
# 2. Manifest: qadam sensori ruxsati
# ---------------------------------------------------------------------
manifest_path = "app/src/main/AndroidManifest.xml"
manifest_perm = '    <uses-permission android:name="android.permission.ACTIVITY_RECOGNITION" />'
manifest_feature = '    <uses-feature android:name="android.hardware.sensor.stepcounter" android:required="false" />'

if os.path.exists(manifest_path):
    man = read(manifest_path)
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
        write(manifest_path, man)
        ok.append("2. Manifestga ACTIVITY_RECOGNITION va stepcounter qo'shildi")
    else:
        ok.append("2. Manifest o'zgarishsiz: qadam ruxsati allaqachon bor")
else:
    fail.append("2. Manifest topilmadi")


# ---------------------------------------------------------------------
# 3. StepBridge.java qo'shish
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

            boolean registered = sensorManager.registerListener(
                    listener,
                    sensor,
                    SensorManager.SENSOR_DELAY_NORMAL
            );

            if (!registered) {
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
# 5. index.html: Health Connect'dan keyin telefon qadamini ham so'rash
# ---------------------------------------------------------------------
replace_once(
    "app/src/main/assets/index.html",
    "    NAT.hcSync();\n    return;",
    "    NAT.hcSync();\n    setTimeout(function () { phoneSteps(); }, 2500);\n    return;",
    "5. hkSync Health Connect'dan keyin telefon qadamini ham so'raydi",
    required=False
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
      hkErr = 'Qadamni telefondan olish uchun “Jismoniy faollik” ruxsatini bering, keyin tugmani yana bosing.';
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

  var keys = Object.keys(settings.stepBase);
  if (keys.length > 7) {
    keys.sort();
    for (var i = 0; i < keys.length - 7; i++) {
      delete settings.stepBase[keys[i]];
    }
  }

  if (settings.stepBase[today] === undefined || settings.stepBase[today] > steps) {
    settings.stepBase[today] = steps;
    LS.set('lumen_settings', settings);
    hkBusy = false;
    hkErr = 'Telefon qadam sensori tayyor. Bugungi farqni ko‘rish uchun biroz yuring va yana bosing.';
    if (view === 'sec' && sec === 'hea') { buildSec(); }
    return;
  }

  var todaySteps = Math.max(0, Math.round(steps - settings.stepBase[today]));
  DATA.hk[today] = DATA.hk[today] || {};

  if (DATA.hk[today].steps === undefined || DATA.hk[today].steps === 0) {
    DATA.hk[today].steps = todaySteps;
  }

  settings.hkSyncAt = Date.now();
  LS.set('lumen_settings', settings);
  saveData();

  hkBusy = false;
  if (!hkErr || hkErr.indexOf('Health Connect') >= 0) {
    hkErr = todaySteps === 0
      ? 'Telefon qadami ulandi. Hozircha yangi qadam yo‘q.'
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
    "6. index.html ga phoneSteps va onPhoneSteps qo'shildi",
    required=False
)


# ---------------------------------------------------------------------
# 6b. Health Connect butunlay yo'q bo'lsa ham telefon qadamini ishlatish
# Agar ACTIONS.hkSync ichida 'Bu qurilmada mavjud emas.' qatori bo'lsa,
# undan oldin phoneSteps zaxirasini qo'shamiz.
# ---------------------------------------------------------------------
replace_once(
    "app/src/main/assets/index.html",
    "  hkErr = 'Bu qurilmada mavjud emas.';\n  buildSec();",
    "  if (phoneSteps()) {\n    hkErr = 'Health Connect yoq, telefon qadam sensoridan olinmoqda.';\n    buildSec();\n    return;\n  }\n  hkErr = 'Bu qurilmada mavjud emas.';\n  buildSec();",
    "6b. Health Connect yo'q bo'lsa telefon sensoriga o'tish qo'shildi",
    required=False
)


# ---------------------------------------------------------------------
# 7. Gemini invalid argument xatosini tuzatish
# Sabab: ayrim modellarda thinkingConfig qabul qilinmaydi.
# Uni index.html'dan olib tashlaymiz va default modelni gemini-1.5-flash qilamiz.
# ---------------------------------------------------------------------
config_replacements = [
    ("gemini-flash-latest", "gemini-1.5-flash"),
    ("gemini-2.5-flash", "gemini-1.5-flash"),
    ("gemini-2.5-flash-latest", "gemini-1.5-flash"),
    ("gemini-flash-lite-latest", "gemini-1.5-flash")
]

replace_all_soft(
    "app/src/main/assets/config.js",
    config_replacements,
    "7a. config.js default model gemini-1.5-flash qilindi"
)

index_path = "app/src/main/assets/index.html"
if os.path.exists(index_path):
    html = read(index_path)
    old_html = html

    for old, new in config_replacements:
        html = html.replace(old, new)

    # thinkingConfig obyektini olib tashlash: JS obyekt va JSON shakllari uchun.
    html = re.sub(r',\s*thinkingConfig\s*:\s*\{[^{}]*\}', '', html, flags=re.S)
    html = re.sub(r'thinkingConfig\s*:\s*\{[^{}]*\}\s*,?', '', html, flags=re.S)
    html = re.sub(r',\s*"thinkingConfig"\s*:\s*\{[^{}]*\}', '', html, flags=re.S)
    html = re.sub(r'"thinkingConfig"\s*:\s*\{[^{}]*\}\s*,?', '', html, flags=re.S)

    # Agar thinkingBudget alohida qolib ketgan bo'lsa, uni ham olib tashlaymiz.
    html = re.sub(r',\s*thinkingBudget\s*:\s*-?\d+', '', html, flags=re.S)
    html = re.sub(r'thinkingBudget\s*:\s*-?\d+\s*,?', '', html, flags=re.S)
    html = re.sub(r',\s*"thinkingBudget"\s*:\s*-?\d+', '', html, flags=re.S)
    html = re.sub(r'"thinkingBudget"\s*:\s*-?\d+\s*,?', '', html, flags=re.S)

    # Javobni tezlatish: juda uzun output bo'lsa, 512 token bilan cheklaymiz.
    html = re.sub(
        r'(maxOutputTokens\s*:\s*)\d+',
        lambda m: m.group(1) + '512',
        html
    )
    html = re.sub(
        r'("maxOutputTokens"\s*:\s*)\d+',
        lambda m: m.group(1) + '512',
        html
    )

    # Eski localStorage'da gemini-flash-latest yoki 2.5 qolgan bo'lsa,
    # yangi APK birinchi ochilganda modelni gemini-1.5-flash ga qaytaradi.
    migration_marker = "lumen_model_migration_v4"
    migration_anchor = "const CFG = window.LUMEN_CONFIG || {};"

    migration_js = r'''
try {
  // lumen_model_migration_v4
  var __lm_s = JSON.parse(localStorage.getItem('lumen_settings') || '{}');
  if (__lm_s && __lm_s.model) {
    var __lm_m = String(__lm_s.model || '');
    if (__lm_m.indexOf('2.5') >= 0 || __lm_m.indexOf('latest') >= 0 || __lm_m.indexOf('lite') >= 0) {
      __lm_s.model = 'gemini-1.5-flash';
      localStorage.setItem('lumen_settings', JSON.stringify(__lm_s));
    }
  }
} catch (e) {}
'''

    if migration_marker not in html and migration_anchor in html:
        html = html.replace(migration_anchor, migration_js + "\n" + migration_anchor, 1)

    if html != old_html:
        write(index_path, html)
        ok.append("7b. index.html Gemini request soddalashtirildi: thinkingConfig olib tashlandi")
    else:
        ok.append("7b. index.html Gemini request o'zgarishsiz")
else:
    fail.append("7b. index.html topilmadi")


# ---------------------------------------------------------------------
# Natija
# ---------------------------------------------------------------------
print("")
print("=== Agent Lumen safe patch v4 natijasi ===")
for x in ok:
    print("OK   " + x)
for x in fail:
    print("XATO " + x)
print("")

if fail:
    print("Patch to'liq qo'llanmadi. Yuqoridagi XATO qatorini yuboring.")
    sys.exit(1)

print("Hammasi qo'llandi. Endi APK yig'ish davom etadi.")
