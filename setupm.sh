v5 da nima bor

Bu setup.sh ning to'liq, qisqartirilmagan versiyasi. v4 dagi hamma narsa va ustiga Health Connect ning haqiqiy Kotlin kodi.

Funksiya	v4	v5
Dori va vazifa eslatmalari (bildirishnoma)	bor	bor
«Ichdim» / «+10 daq.» tugmalari	bor	bor
Telefon qayta yonganda eslatmalar tiklanadi	bor	bor
Bank SMS avtomatik o'qish (Humo, Uzcard va b.)	bor	bor
Click / Payme bildirishnomalarini o'qish	bor	bor
7 kunlik sinov, paywall, promo-kod	bor	bor
Ovoz tuzatish (Samsung Bixby muammosi)	bor	bor
Health Connect (qadam, puls, uyqu, vazn)	yo'q edi	bor, Kotlin bilan
Tez yozuv, tejash tahlili, zaxira nusxa	bor	bor

Tuzatilgan jiddiy xato: v4 da ACTIONS_LATE.push(...) degan qator bor edi, u aniqlanmagan o'zgaruvchiga murojaat qilardi va butun JavaScript ishlamay qolardi (ilova oq ekran bo'lardi). v5 da o'chirilgan.

Qanday ishlatish

1. Pastdagi setup.sh ni butunligicha nusxa oling.
2. Telefoningizda matn faylga saqlang, nomi aniq setup.sh bo'lsin.
3. GitHub repository bosh sahifasida (papka ichida emas) → + → Upload files → eski setup.sh ustiga yuklang → Commit changes.
4. Actions'da yig'ish 8–14 daqiqa (Kotlin birinchi marta sekinroq).
5. Artifacts → AgentLumen-apk → ichidagi app-debug.apk.
6. Eski ilovani o'chiring, keyin yangisini o'rnating. Profil qayta kiritiladi.

Eski ma'lumotni saqlamoqchi bo'lsangiz, o'chirishdan oldin ⚙ → Nusxa olish ni bosing va matnni biror joyga saqlang.

setup.sh

#!/usr/bin/env bash
set -e

echo "=== Agent Lumen v5 loyiha fayllari yaratilmoqda ==="

# =====================================================================
# 1. ILDIZ GRADLE FAYLLARI
# =====================================================================

cat > settings.gradle << 'LUMEN_EOF'
pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
    }
}
rootProject.name = 'LumenAgent'
include ':app'
LUMEN_EOF

cat > build.gradle << 'LUMEN_EOF'
plugins {
    id 'com.android.application' version '8.5.2' apply false
    id 'org.jetbrains.kotlin.android' version '1.9.24' apply false
}
LUMEN_EOF

cat > gradle.properties << 'LUMEN_EOF'
org.gradle.jvmargs=-Xmx3072m -Dfile.encoding=UTF-8
android.useAndroidX=true
android.nonTransitiveRClass=true
kotlin.code.style=official
LUMEN_EOF

cat > .gitignore << 'LUMEN_EOF'
.gradle/
build/
local.properties
.idea/
*.iml
LUMEN_EOF

# =====================================================================
# 2. APP BUILD.GRADLE
# =====================================================================

mkdir -p app

cat > app/build.gradle << 'LUMEN_EOF'
plugins {
    id 'com.android.application'
    id 'org.jetbrains.kotlin.android'
}

android {
    namespace 'uz.lumen.agent'
    compileSdk 34

    defaultConfig {
        applicationId 'uz.lumen.agent'
        minSdk 26
        targetSdk 34
        versionCode 3
        versionName '2.1'
    }

    buildTypes {
        release {
            minifyEnabled false
        }
    }

    compileOptions {
        sourceCompatibility JavaVersion.VERSION_17
        targetCompatibility JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = '17'
    }

    buildFeatures {
        buildConfig true
    }

    lint {
        abortOnError false
        checkReleaseBuilds false
    }
}

dependencies {
    implementation 'androidx.core:core:1.13.1'
    implementation 'androidx.health.connect:connect-client:1.1.0-alpha11'
    implementation 'com.android.billingclient:billing:7.1.1'
    implementation 'org.jetbrains.kotlinx:kotlinx-coroutines-android:1.8.1'
}
LUMEN_EOF

# =====================================================================
# 3. ANDROIDMANIFEST.XML
# =====================================================================

mkdir -p app/src/main

cat > app/src/main/AndroidManifest.xml << 'LUMEN_EOF'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">

    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.RECORD_AUDIO" />
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
    <uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM" />
    <uses-permission android:name="android.permission.USE_EXACT_ALARM" />
    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />
    <uses-permission android:name="android.permission.VIBRATE" />
    <uses-permission android:name="android.permission.RECEIVE_SMS" />
    <uses-permission android:name="android.permission.READ_SMS" />
    <uses-permission android:name="com.android.vending.BILLING" />

    <uses-permission android:name="android.permission.health.READ_STEPS" />
    <uses-permission android:name="android.permission.health.READ_HEART_RATE" />
    <uses-permission android:name="android.permission.health.READ_SLEEP" />
    <uses-permission android:name="android.permission.health.READ_WEIGHT" />

    <queries>
        <intent>
            <action android:name="android.speech.RecognitionService" />
        </intent>
        <intent>
            <action android:name="android.intent.action.TTS_SERVICE" />
        </intent>
        <intent>
            <action android:name="android.speech.action.RECOGNIZE_SPEECH" />
        </intent>
        <package android:name="com.google.android.googlequicksearchbox" />
        <package android:name="com.google.android.apps.healthdata" />
        <package android:name="uz.click.evo" />
        <package android:name="com.payme.app" />
    </queries>

    <application
        android:allowBackup="true"
        android:icon="@drawable/ic_launcher"
        android:label="@string/app_name"
        android:theme="@android:style/Theme.Material.NoActionBar">

        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:configChanges="orientation|screenSize|keyboardHidden"
            android:windowSoftInputMode="adjustResize">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
            <intent-filter>
                <action android:name="androidx.health.ACTION_SHOW_PERMISSIONS_RATIONALE" />
            </intent-filter>
        </activity>

        <activity-alias
            android:name="ViewPermissionUsageActivity"
            android:exported="true"
            android:targetActivity=".MainActivity"
            android:permission="android.permission.START_VIEW_PERMISSION_USAGE">
            <intent-filter>
                <action android:name="android.intent.action.VIEW_PERMISSION_USAGE" />
                <category android:name="android.intent.category.HEALTH_PERMISSIONS" />
            </intent-filter>
        </activity-alias>

        <receiver
            android:name=".ReminderReceiver"
            android:exported="false" />

        <receiver
            android:name=".ReminderActionReceiver"
            android:exported="false" />

        <receiver
            android:name=".BootReceiver"
            android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED" />
                <action android:name="android.intent.action.MY_PACKAGE_REPLACED" />
            </intent-filter>
        </receiver>

        <receiver
            android:name=".SmsReceiver"
            android:exported="true"
            android:permission="android.permission.BROADCAST_SMS">
            <intent-filter android:priority="999">
                <action android:name="android.provider.Telephony.SMS_RECEIVED" />
            </intent-filter>
        </receiver>

        <service
            android:name=".NotifListener"
            android:label="Agent Lumen bank"
            android:exported="true"
            android:permission="android.permission.BIND_NOTIFICATION_LISTENER_SERVICE">
            <intent-filter>
                <action android:name="android.service.notification.NotificationListenerService" />
            </intent-filter>
        </service>

    </application>
</manifest>
LUMEN_EOF

# =====================================================================
# 4. MAINACTIVITY.JAVA
# =====================================================================

mkdir -p app/src/main/java/uz/lumen/agent

cat > app/src/main/java/uz/lumen/agent/MainActivity.java << 'LUMEN_EOF'
package uz.lumen.agent;

import android.Manifest;
import android.app.Activity;
import android.app.AlarmManager;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.content.ComponentName;
import android.content.Intent;
import android.content.SharedPreferences;
import android.content.pm.PackageManager;
import android.graphics.Color;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.provider.Settings;
import android.speech.RecognitionListener;
import android.speech.RecognizerIntent;
import android.speech.SpeechRecognizer;
import android.speech.tts.TextToSpeech;
import android.speech.tts.UtteranceProgressListener;
import android.webkit.JavascriptInterface;
import android.webkit.ValueCallback;
import android.webkit.WebResourceRequest;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;

import org.json.JSONException;
import org.json.JSONObject;

import java.util.ArrayList;
import java.util.Locale;

public class MainActivity extends Activity {

    public static final String CH_REMIND = "lumen_reminders";
    public static final String CH_BANK = "lumen_bank";
    public static final String PREFS = "lumen_native";

    private static final int REQ_AUDIO = 101;
    private static final int REQ_SPEECH = 102;
    private static final int REQ_NOTIF = 103;
    private static final int REQ_SMS = 104;

    private WebView web;
    private SpeechRecognizer recognizer;
    private TextToSpeech tts;
    private boolean ttsReady = false;
    private String pendingLang = "uz-UZ";
    private long lastRms = 0;
    private boolean speakStarted = false;
    private boolean ttsOk = false;
    private boolean finalized = true;
    private int pending = 0;
    private int utt = 0;
    private final Object lock = new Object();

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        getWindow().setStatusBarColor(Color.parseColor("#050A22"));
        getWindow().setNavigationBarColor(Color.parseColor("#050A22"));
        createChannels();

        web = new WebView(this);
        web.setBackgroundColor(Color.parseColor("#050A22"));
        setContentView(web);

        WebSettings s = web.getSettings();
        s.setJavaScriptEnabled(true);
        s.setDomStorageEnabled(true);
        s.setMediaPlaybackRequiresUserGesture(false);

        web.addJavascriptInterface(new Bridge(), "LumenVoice");
        web.addJavascriptInterface(new NativeBridge(), "LumenNative");

        web.setWebViewClient(new WebViewClient() {
            @Override
            public boolean shouldOverrideUrlLoading(WebView view, WebResourceRequest request) {
                Uri u = request.getUrl();
                if ("file".equals(u.getScheme())) {
                    return false;
                }
                try {
                    startActivity(new Intent(Intent.ACTION_VIEW, u));
                } catch (Exception e) {
                    // brauzer topilmadi
                }
                return true;
            }
        });

        tts = new TextToSpeech(this, new TextToSpeech.OnInitListener() {
            @Override
            public void onInit(int status) {
                ttsReady = (status == TextToSpeech.SUCCESS);
                if (ttsReady) {
                    tts.setOnUtteranceProgressListener(new UtteranceProgressListener() {
                        @Override
                        public void onStart(String utteranceId) {
                            if (!speakStarted) {
                                speakStarted = true;
                                ev("tts-start", null, null);
                            }
                        }

                        @Override
                        public void onDone(String utteranceId) {
                            finishOne();
                        }

                        @Override
                        public void onError(String utteranceId) {
                            finishOne();
                        }
                    });
                }
            }
        });

        web.loadUrl("file:///android_asset/index.html");
        handleNotifIntent(getIntent());
    }

    @Override
    protected void onNewIntent(Intent i) {
        super.onNewIntent(i);
        handleNotifIntent(i);
    }

    private void handleNotifIntent(Intent i) {
        if (i == null || web == null) {
            return;
        }
        final String go = i.getStringExtra("lumen_go");
        if (go == null) {
            return;
        }
        web.postDelayed(new Runnable() {
            @Override
            public void run() {
                web.evaluateJavascript("window.onNativeGo && window.onNativeGo(" + JSONObject.quote(go) + ")", null);
            }
        }, 600);
    }

    private void createChannels() {
        NotificationManager nm = (NotificationManager) getSystemService(NOTIFICATION_SERVICE);
        if (nm == null) {
            return;
        }
        NotificationChannel c1 = new NotificationChannel(CH_REMIND, "Eslatmalar", NotificationManager.IMPORTANCE_HIGH);
        c1.setDescription("Dori va vazifa eslatmalari");
        c1.enableVibration(true);
        nm.createNotificationChannel(c1);

        NotificationChannel c2 = new NotificationChannel(CH_BANK, "Bank xabarlari", NotificationManager.IMPORTANCE_LOW);
        c2.setDescription("Bank operatsiyalarini avtomatik qayd etish");
        nm.createNotificationChannel(c2);
    }

    // =================================================================
    // NATIVE BRIDGE: eslatmalar, SMS, ruxsatlar, Health Connect
    // =================================================================
    private class NativeBridge {

        @JavascriptInterface
        public void syncReminders(String json) {
            try {
                getSharedPreferences(PREFS, MODE_PRIVATE).edit().putString("reminders", json).apply();
                ReminderScheduler.rescheduleAll(MainActivity.this);
            } catch (Exception e) {
                // eslatmalarni qo'yib bo'lmadi
            }
        }

        @JavascriptInterface
        public boolean canSchedule() {
            if (Build.VERSION.SDK_INT >= 31) {
                AlarmManager am = (AlarmManager) getSystemService(ALARM_SERVICE);
                return am != null && am.canScheduleExactAlarms();
            }
            return true;
        }

        @JavascriptInterface
        public void requestScheduleExact() {
            if (Build.VERSION.SDK_INT >= 31) {
                try {
                    Intent i = new Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM);
                    i.setData(Uri.parse("package:" + getPackageName()));
                    startActivity(i);
                } catch (Exception e) {
                    openAppSettings();
                }
            }
        }

        @JavascriptInterface
        public boolean canPostNotifications() {
            if (Build.VERSION.SDK_INT >= 33) {
                return checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED;
            }
            return true;
        }

        @JavascriptInterface
        public void requestNotifications() {
            if (Build.VERSION.SDK_INT >= 33) {
                requestPermissions(new String[]{Manifest.permission.POST_NOTIFICATIONS}, REQ_NOTIF);
            }
        }

        @JavascriptInterface
        public boolean canReadSms() {
            return checkSelfPermission(Manifest.permission.RECEIVE_SMS) == PackageManager.PERMISSION_GRANTED
                    && checkSelfPermission(Manifest.permission.READ_SMS) == PackageManager.PERMISSION_GRANTED;
        }

        @JavascriptInterface
        public void requestSms() {
            requestPermissions(new String[]{
                    Manifest.permission.RECEIVE_SMS,
                    Manifest.permission.READ_SMS
            }, REQ_SMS);
        }

        @JavascriptInterface
        public boolean notifListenerOn() {
            String flat = Settings.Secure.getString(getContentResolver(), "enabled_notification_listeners");
            if (flat == null) {
                return false;
            }
            return flat.contains(getPackageName() + "/");
        }

        @JavascriptInterface
        public void openNotifListenerSettings() {
            try {
                startActivity(new Intent("android.settings.ACTION_NOTIFICATION_LISTENER_SETTINGS"));
            } catch (Exception e) {
                openAppSettings();
            }
        }

        @JavascriptInterface
        public String pullBankEvents() {
            SharedPreferences p = getSharedPreferences(PREFS, MODE_PRIVATE);
            String j = p.getString("bank_queue", "[]");
            p.edit().putString("bank_queue", "[]").apply();
            return j;
        }

        @JavascriptInterface
        public String pullActions() {
            SharedPreferences p = getSharedPreferences(PREFS, MODE_PRIVATE);
            String j = p.getString("action_queue", "[]");
            p.edit().putString("action_queue", "[]").apply();
            return j;
        }

        @JavascriptInterface
        public void hcSync() {
            HealthConnectKt.sync(MainActivity.this, new HealthConnectHelper.Callback() {
                @Override
                public void onResult(final String json) {
                    runOnUiThread(new Runnable() {
                        @Override
                        public void run() {
                            if (web != null) {
                                web.evaluateJavascript("window.onHealthSync && window.onHealthSync(" + json + ")", null);
                            }
                        }
                    });
                }
            });
        }

        @JavascriptInterface
        public void hcRequest() {
            HealthConnectKt.requestPermissions(MainActivity.this);
        }

        @JavascriptInterface
        public int hcStatus() {
            return HealthConnectKt.status(MainActivity.this);
        }

        @JavascriptInterface
        public void openSettings() {
            openAppSettings();
        }

        @JavascriptInterface
        public void openUrl(String url) {
            try {
                startActivity(new Intent(Intent.ACTION_VIEW, Uri.parse(url)));
            } catch (Exception e) {
                // brauzer yo'q
            }
        }

        @JavascriptInterface
        public int sdkInt() {
            return Build.VERSION.SDK_INT;
        }

        @JavascriptInterface
        public String deviceInfo() {
            return Build.MANUFACTURER + " " + Build.MODEL;
        }
    }

    private void openAppSettings() {
        try {
            Intent i = new Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS);
            i.setData(Uri.parse("package:" + getPackageName()));
            startActivity(i);
        } catch (Exception e) {
            // ochib bo'lmadi
        }
    }

    // =================================================================
    // VOICE BRIDGE
    // =================================================================
    private class Bridge {

        @JavascriptInterface
        public void listen(String lang) {
            startListen(lang);
        }

        @JavascriptInterface
        public void stopListen() {
            runOnUiThread(new Runnable() {
                @Override
                public void run() {
                    if (recognizer != null) {
                        recognizer.stopListening();
                    }
                }
            });
        }

        @JavascriptInterface
        public void cancelListen() {
            runOnUiThread(new Runnable() {
                @Override
                public void run() {
                    if (recognizer != null) {
                        recognizer.cancel();
                    }
                }
            });
        }

        @JavascriptInterface
        public void speak(String text, String lang) {
            startSpeak(text, lang, true);
            endSpeak();
        }

        @JavascriptInterface
        public void speakStream(String text, String lang, boolean first) {
            startSpeak(text, lang, first);
        }

        @JavascriptInterface
        public void speakEnd() {
            endSpeak();
        }

        @JavascriptInterface
        public void stopSpeak() {
            runOnUiThread(new Runnable() {
                @Override
                public void run() {
                    haltSpeech();
                }
            });
        }

        @JavascriptInterface
        public void listenDialog(String lang) {
            startDialog(lang);
        }

        @JavascriptInterface
        public String diag() {
            return buildDiag();
        }

        @JavascriptInterface
        public boolean available() {
            return SpeechRecognizer.isRecognitionAvailable(MainActivity.this);
        }
    }

    private void ev(String type, String key, String value) {
        try {
            JSONObject o = new JSONObject();
            o.put("t", type);
            if (key != null) {
                o.put(key, value);
            }
            final String js = "window.onVoice && window.onVoice(" + o.toString() + ")";
            web.post(new Runnable() {
                @Override
                public void run() {
                    web.evaluateJavascript(js, null);
                }
            });
        } catch (JSONException ignored) {
        }
    }

    private void startListen(final String lang) {
        runOnUiThread(new Runnable() {
            @Override
            public void run() {
                if (checkSelfPermission(Manifest.permission.RECORD_AUDIO) != PackageManager.PERMISSION_GRANTED) {
                    pendingLang = lang;
                    requestPermissions(new String[]{Manifest.permission.RECORD_AUDIO}, REQ_AUDIO);
                    return;
                }
                if (!SpeechRecognizer.isRecognitionAvailable(MainActivity.this)) {
                    ev("error", "code", "-1");
                    return;
                }
                if (recognizer == null) {
                    recognizer = createRecognizer();
                    recognizer.setRecognitionListener(listener);
                }
                Intent i = new Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH);
                i.putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM);
                i.putExtra(RecognizerIntent.EXTRA_LANGUAGE, lang);
                i.putExtra(RecognizerIntent.EXTRA_PARTIAL_RESULTS, true);
                i.putExtra(RecognizerIntent.EXTRA_MAX_RESULTS, 1);
                i.putExtra("android.speech.extra.SPEECH_INPUT_COMPLETE_SILENCE_LENGTH_MILLIS", 1100L);
                i.putExtra("android.speech.extra.SPEECH_INPUT_POSSIBLY_COMPLETE_SILENCE_LENGTH_MILLIS", 900L);
                try {
                    recognizer.startListening(i);
                } catch (Exception e) {
                    ev("error", "code", "5");
                }
            }
        });
    }

    private SpeechRecognizer createRecognizer() {
        try {
            ComponentName google = new ComponentName(
                    "com.google.android.googlequicksearchbox",
                    "com.google.android.voicesearch.serviceapi.GoogleRecognitionService");
            getPackageManager().getServiceInfo(google, 0);
            return SpeechRecognizer.createSpeechRecognizer(MainActivity.this, google);
        } catch (Exception e) {
            return SpeechRecognizer.createSpeechRecognizer(MainActivity.this);
        }
    }

    private void startDialog(final String lang) {
        runOnUiThread(new Runnable() {
            @Override
            public void run() {
                try {
                    Intent i = new Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH);
                    i.putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM);
                    i.putExtra(RecognizerIntent.EXTRA_LANGUAGE, lang);
                    startActivityForResult(i, REQ_SPEECH);
                } catch (Exception e) {
                    ev("error", "code", "-1");
                }
            }
        });
    }

    @Override
    protected void onActivityResult(int requestCode, int resultCode, Intent data) {
        super.onActivityResult(requestCode, resultCode, data);

        if (requestCode == REQ_SPEECH) {
            if (resultCode == RESULT_OK && data != null) {
                ArrayList<String> list = data.getStringArrayListExtra(RecognizerIntent.EXTRA_RESULTS);
                ev("result", "text", (list != null && !list.isEmpty()) ? list.get(0) : "");
            } else {
                ev("error", "code", "7");
            }
            return;
        }

        if (requestCode == HealthConnectKt.REQ_HC) {
            HealthConnectKt.sync(MainActivity.this, new HealthConnectHelper.Callback() {
                @Override
                public void onResult(final String json) {
                    runOnUiThread(new Runnable() {
                        @Override
                        public void run() {
                            if (web != null) {
                                web.evaluateJavascript("window.onHealthSync && window.onHealthSync(" + json + ")", null);
                            }
                        }
                    });
                }
            });
        }
    }

    private String buildDiag() {
        try {
            JSONObject o = new JSONObject();
            o.put("sdk", Build.VERSION.SDK_INT);
            o.put("device", Build.MANUFACTURER + " " + Build.MODEL);
            o.put("micPermission", checkSelfPermission(Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED);
            o.put("recognitionAvailable", SpeechRecognizer.isRecognitionAvailable(MainActivity.this));
            String svc = Settings.Secure.getString(getContentResolver(), "voice_recognition_service");
            o.put("recognitionService", svc == null ? "" : svc);
            o.put("ttsReady", ttsReady);
            if (ttsReady && tts != null) {
                String[] tags = new String[]{"uz-UZ", "tr-TR", "ru-RU", "en-US"};
                for (String t : tags) {
                    o.put("tts_" + t, tts.isLanguageAvailable(Locale.forLanguageTag(t)));
                }
            }
            return o.toString();
        } catch (JSONException e) {
            return "{}";
        }
    }

    private final RecognitionListener listener = new RecognitionListener() {
        @Override
        public void onReadyForSpeech(Bundle params) {
            ev("listening", null, null);
        }

        @Override
        public void onBeginningOfSpeech() {
            ev("speech", null, null);
        }

        @Override
        public void onRmsChanged(float rmsdB) {
            long now = System.currentTimeMillis();
            if (now - lastRms > 90) {
                lastRms = now;
                ev("rms", "v", String.valueOf(rmsdB));
            }
        }

        @Override
        public void onBufferReceived(byte[] buffer) {
        }

        @Override
        public void onEndOfSpeech() {
            ev("end", null, null);
        }

        @Override
        public void onError(int error) {
            ev("error", "code", String.valueOf(error));
        }

        @Override
        public void onResults(Bundle results) {
            ArrayList<String> list = results.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION);
            String text = (list != null && !list.isEmpty()) ? list.get(0) : "";
            ev("result", "text", text);
        }

        @Override
        public void onPartialResults(Bundle partialResults) {
            ArrayList<String> list = partialResults.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION);
            if (list != null && !list.isEmpty()) {
                ev("partial", "text", list.get(0));
            }
        }

        @Override
        public void onEvent(int eventType, Bundle params) {
        }
    };

    @Override
    public void onRequestPermissionsResult(int requestCode, String[] permissions, int[] grantResults) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults);
        boolean ok = grantResults.length > 0 && grantResults[0] == PackageManager.PERMISSION_GRANTED;

        if (requestCode == REQ_AUDIO) {
            if (ok) {
                startListen(pendingLang);
            } else {
                ev("perm", "ok", "false");
            }
            return;
        }

        if (requestCode == REQ_NOTIF || requestCode == REQ_SMS) {
            if (web != null) {
                web.evaluateJavascript("window.onPermResult && window.onPermResult(" + requestCode + "," + ok + ")", null);
            }
            if (requestCode == REQ_NOTIF && ok) {
                ReminderScheduler.rescheduleAll(MainActivity.this);
            }
        }
    }

    private String applyLanguage(String lang) {
        String[] chain = new String[]{lang, "tr-TR", "ru-RU", "en-US"};
        for (String c : chain) {
            int r = tts.setLanguage(Locale.forLanguageTag(c));
            if (r >= TextToSpeech.LANG_AVAILABLE) {
                return c;
            }
        }
        return "";
    }

    private ArrayList<String> chunks(String text) {
        ArrayList<String> out = new ArrayList<String>();
        StringBuilder cur = new StringBuilder();
        for (String part : text.split("(?<=[.!?\\n])\\s*")) {
            if (cur.length() + part.length() > 350 && cur.length() > 0) {
                out.add(cur.toString());
                cur.setLength(0);
            }
            cur.append(part).append(' ');
        }
        if (cur.length() > 0) {
            out.add(cur.toString());
        }
        return out;
    }

    private void finishOne() {
        boolean done;
        synchronized (lock) {
            if (pending > 0) {
                pending--;
            }
            done = finalized && pending == 0;
        }
        if (done) {
            ev("tts-done", null, null);
        }
    }

    private void haltSpeech() {
        synchronized (lock) {
            pending = 0;
            finalized = true;
        }
        if (tts != null) {
            tts.stop();
        }
    }

    private void endSpeak() {
        runOnUiThread(new Runnable() {
            @Override
            public void run() {
                boolean done;
                synchronized (lock) {
                    finalized = true;
                    done = (pending == 0);
                }
                if (done) {
                    ev("tts-done", null, null);
                }
            }
        });
    }

    private void startSpeak(final String text, final String lang, final boolean first) {
        runOnUiThread(new Runnable() {
            @Override
            public void run() {
                if (!ttsReady || tts == null) {
                    if (first) {
                        ev("tts-done", null, null);
                    }
                    return;
                }
                if (first) {
                    tts.stop();
                    synchronized (lock) {
                        pending = 0;
                        finalized = false;
                    }
                    speakStarted = false;
                    String used = applyLanguage(lang);
                    ttsOk = !used.isEmpty();
                    ev("tts-lang", "lang", used);
                    if (!ttsOk) {
                        synchronized (lock) {
                            finalized = true;
                        }
                        ev("tts-done", null, null);
                        return;
                    }
                }
                if (!ttsOk || text == null || text.trim().isEmpty()) {
                    return;
                }
                ArrayList<String> parts = chunks(text);
                for (int k = 0; k < parts.size(); k++) {
                    synchronized (lock) {
                        pending++;
                    }
                    int r = tts.speak(parts.get(k), TextToSpeech.QUEUE_ADD, null, "s" + (utt++));
                    if (r != TextToSpeech.SUCCESS) {
                        finishOne();
                    }
                }
            }
        });
    }

    @Override
    protected void onPause() {
        super.onPause();
        if (recognizer != null) {
            recognizer.cancel();
        }
        haltSpeech();
    }

    @Override
    protected void onResume() {
        super.onResume();
        if (web != null) {
            web.evaluateJavascript("window.onResumeNative && window.onResumeNative()", null);
        }
    }

    @Override
    protected void onDestroy() {
        if (recognizer != null) {
            recognizer.destroy();
            recognizer = null;
        }
        if (tts != null) {
            tts.shutdown();
            tts = null;
        }
        super.onDestroy();
    }

    @Override
    public void onBackPressed() {
        web.evaluateJavascript("window.lumenBack ? window.lumenBack() : false", new ValueCallback<String>() {
            @Override
            public void onReceiveValue(String value) {
                if (!"true".equals(value)) {
                    MainActivity.super.onBackPressed();
                }
            }
        });
    }
}
LUMEN_EOF

# =====================================================================
# 5. REMINDERRECEIVER.JAVA
# =====================================================================

cat > app/src/main/java/uz/lumen/agent/ReminderReceiver.java << 'LUMEN_EOF'
package uz.lumen.agent;

import android.app.Notification;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;

import androidx.core.app.NotificationCompat;

public class ReminderReceiver extends BroadcastReceiver {

    @Override
    public void onReceive(Context ctx, Intent intent) {
        String id = intent.getStringExtra("id");
        String type = intent.getStringExtra("type");
        String title = intent.getStringExtra("title");
        String sub = intent.getStringExtra("sub");
        String slot = intent.getStringExtra("slot");

        if (id == null) {
            return;
        }

        Intent open = new Intent(ctx, MainActivity.class);
        open.putExtra("lumen_go", type == null ? "med" : type);
        open.setFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TOP);
        PendingIntent openPi = PendingIntent.getActivity(
                ctx, id.hashCode(), open,
                PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);

        NotificationCompat.Builder b = new NotificationCompat.Builder(ctx, MainActivity.CH_REMIND)
                .setSmallIcon(android.R.drawable.ic_popup_reminder)
                .setContentTitle(title == null ? "Eslatma" : title)
                .setContentText(sub == null ? "" : sub)
                .setStyle(new NotificationCompat.BigTextStyle().bigText(sub == null ? "" : sub))
                .setAutoCancel(true)
                .setPriority(NotificationCompat.PRIORITY_HIGH)
                .setCategory(Notification.CATEGORY_REMINDER)
                .setDefaults(Notification.DEFAULT_ALL)
                .setContentIntent(openPi);

        if ("med".equals(type)) {
            Intent done = new Intent(ctx, ReminderActionReceiver.class)
                    .setAction("DONE")
                    .putExtra("id", id)
                    .putExtra("slot", slot == null ? "" : slot);

            Intent later = new Intent(ctx, ReminderActionReceiver.class)
                    .setAction("SNOOZE")
                    .putExtra("id", id)
                    .putExtra("slot", slot == null ? "" : slot)
                    .putExtra("title", title)
                    .putExtra("sub", sub);

            PendingIntent pDone = PendingIntent.getBroadcast(
                    ctx, (id + "_d").hashCode(), done,
                    PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
            PendingIntent pLater = PendingIntent.getBroadcast(
                    ctx, (id + "_s").hashCode(), later,
                    PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);

            b.addAction(0, "Ichdim", pDone);
            b.addAction(0, "+10 daq.", pLater);
        } else {
            Intent done = new Intent(ctx, ReminderActionReceiver.class)
                    .setAction("TASKDONE")
                    .putExtra("id", id)
                    .putExtra("slot", slot == null ? "" : slot);
            PendingIntent pDone = PendingIntent.getBroadcast(
                    ctx, (id + "_d").hashCode(), done,
                    PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
            b.addAction(0, "Bajardim", pDone);
        }

        NotificationManager nm = (NotificationManager) ctx.getSystemService(Context.NOTIFICATION_SERVICE);
        if (nm != null) {
            nm.notify(id.hashCode(), b.build());
        }
    }
}
LUMEN_EOF

# =====================================================================
# 6. REMINDERACTIONRECEIVER.JAVA
# =====================================================================

cat > app/src/main/java/uz/lumen/agent/ReminderActionReceiver.java << 'LUMEN_EOF'
package uz.lumen.agent;

import android.app.AlarmManager;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.os.Build;

import org.json.JSONArray;
import org.json.JSONObject;

public class ReminderActionReceiver extends BroadcastReceiver {

    @Override
    public void onReceive(Context ctx, Intent intent) {
        String action = intent.getAction();
        String id = intent.getStringExtra("id");
        String slot = intent.getStringExtra("slot");

        if (id == null) {
            return;
        }

        NotificationManager nm = (NotificationManager) ctx.getSystemService(Context.NOTIFICATION_SERVICE);

        if ("DONE".equals(action) || "TASKDONE".equals(action)) {
            SharedPreferences p = ctx.getSharedPreferences(MainActivity.PREFS, Context.MODE_PRIVATE);
            String q = p.getString("action_queue", "[]");
            try {
                JSONArray arr = new JSONArray(q);
                JSONObject o = new JSONObject();
                o.put("type", action);
                o.put("id", id);
                o.put("slot", slot == null ? "" : slot);
                o.put("ts", System.currentTimeMillis());
                arr.put(o);
                p.edit().putString("action_queue", arr.toString()).apply();
            } catch (Exception e) {
                // navbatga yozib bo'lmadi
            }
            if (nm != null) {
                nm.cancel(id.hashCode());
            }
            return;
        }

        if ("SNOOZE".equals(action)) {
            String title = intent.getStringExtra("title");
            String sub = intent.getStringExtra("sub");

            Intent fire = new Intent(ctx, ReminderReceiver.class)
                    .putExtra("id", id)
                    .putExtra("type", "med")
                    .putExtra("slot", slot == null ? "" : slot)
                    .putExtra("title", title)
                    .putExtra("sub", sub);

            PendingIntent pi = PendingIntent.getBroadcast(
                    ctx, id.hashCode(), fire,
                    PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);

            AlarmManager am = (AlarmManager) ctx.getSystemService(Context.ALARM_SERVICE);
            long when = System.currentTimeMillis() + 10L * 60L * 1000L;

            if (am != null) {
                if (Build.VERSION.SDK_INT >= 31 && !am.canScheduleExactAlarms()) {
                    am.set(AlarmManager.RTC_WAKEUP, when, pi);
                } else {
                    am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, when, pi);
                }
            }
            if (nm != null) {
                nm.cancel(id.hashCode());
            }
        }
    }
}
LUMEN_EOF

# =====================================================================
# 7. BOOTRECEIVER.JAVA
# =====================================================================

cat > app/src/main/java/uz/lumen/agent/BootReceiver.java << 'LUMEN_EOF'
package uz.lumen.agent;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;

public class BootReceiver extends BroadcastReceiver {

    @Override
    public void onReceive(Context ctx, Intent intent) {
        try {
            ReminderScheduler.rescheduleAll(ctx);
        } catch (Exception e) {
            // tiklab bo'lmadi
        }
    }
}
LUMEN_EOF

# =====================================================================
# 8. REMINDERSCHEDULER.JAVA
# =====================================================================

cat > app/src/main/java/uz/lumen/agent/ReminderScheduler.java << 'LUMEN_EOF'
package uz.lumen.agent;

import android.app.AlarmManager;
import android.app.PendingIntent;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.os.Build;

import org.json.JSONArray;
import org.json.JSONObject;

import java.util.Calendar;

/**
 * JS dan keladigan eslatmalar ro'yxati:
 * [
 *   {"id":"med_abc_0800","type":"med","title":"Vitamin D3","sub":"08:00",
 *    "hour":8,"min":0,"slot":"abc|08:00"},
 *   {"id":"task_xyz","type":"task","title":"Uchrashuv","sub":"15:00",
 *    "hour":15,"min":0,"date":"2026-12-11"}
 * ]
 */
public class ReminderScheduler {

    public static void rescheduleAll(Context ctx) {
        SharedPreferences p = ctx.getSharedPreferences(MainActivity.PREFS, Context.MODE_PRIVATE);
        String json = p.getString("reminders", "[]");

        AlarmManager am = (AlarmManager) ctx.getSystemService(Context.ALARM_SERVICE);
        if (am == null) {
            return;
        }

        String oldIds = p.getString("reminder_ids", "[]");
        try {
            JSONArray ids = new JSONArray(oldIds);
            for (int i = 0; i < ids.length(); i++) {
                cancel(ctx, am, ids.getString(i));
            }
        } catch (Exception e) {
            // eski ro'yxat buzilgan
        }

        JSONArray newIds = new JSONArray();
        try {
            JSONArray arr = new JSONArray(json);
            for (int i = 0; i < arr.length(); i++) {
                JSONObject r = arr.getJSONObject(i);
                try {
                    schedule(ctx, am, r);
                    newIds.put(r.getString("id"));
                } catch (Exception inner) {
                    // bitta eslatma qo'yilmadi, qolganini davom ettiramiz
                }
            }
        } catch (Exception e) {
            // ro'yxat o'qilmadi
        }

        p.edit().putString("reminder_ids", newIds.toString()).apply();
    }

    private static void schedule(Context ctx, AlarmManager am, JSONObject r) throws Exception {
        String id = r.getString("id");
        String type = r.optString("type", "task");
        String title = r.optString("title", "");
        String sub = r.optString("sub", "");
        String slot = r.optString("slot", "");
        int hour = r.getInt("hour");
        int min = r.getInt("min");

        Intent i = new Intent(ctx, ReminderReceiver.class)
                .putExtra("id", id)
                .putExtra("type", type)
                .putExtra("title", title)
                .putExtra("sub", sub)
                .putExtra("slot", slot);

        PendingIntent pi = PendingIntent.getBroadcast(
                ctx, id.hashCode(), i,
                PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);

        Calendar c = Calendar.getInstance();

        if ("task".equals(type) && r.has("date")) {
            String d = r.getString("date");
            String[] parts = d.split("-");
            if (parts.length != 3) {
                return;
            }
            c.set(Integer.parseInt(parts[0]),
                    Integer.parseInt(parts[1]) - 1,
                    Integer.parseInt(parts[2]),
                    hour, min, 0);
            c.set(Calendar.MILLISECOND, 0);
            if (c.getTimeInMillis() < System.currentTimeMillis()) {
                return;
            }
            setExact(am, c.getTimeInMillis(), pi);
        } else {
            c.set(Calendar.HOUR_OF_DAY, hour);
            c.set(Calendar.MINUTE, min);
            c.set(Calendar.SECOND, 0);
            c.set(Calendar.MILLISECOND, 0);
            if (c.getTimeInMillis() < System.currentTimeMillis()) {
                c.add(Calendar.DAY_OF_YEAR, 1);
            }
            setRepeating(am, c.getTimeInMillis(), pi);
        }
    }

    private static void setExact(AlarmManager am, long when, PendingIntent pi) {
        try {
            if (Build.VERSION.SDK_INT >= 31 && !am.canScheduleExactAlarms()) {
                am.set(AlarmManager.RTC_WAKEUP, when, pi);
            } else {
                am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, when, pi);
            }
        } catch (SecurityException e) {
            am.set(AlarmManager.RTC_WAKEUP, when, pi);
        }
    }

    private static void setRepeating(AlarmManager am, long when, PendingIntent pi) {
        try {
            if (Build.VERSION.SDK_INT >= 31 && !am.canScheduleExactAlarms()) {
                am.setInexactRepeating(AlarmManager.RTC_WAKEUP, when, AlarmManager.INTERVAL_DAY, pi);
            } else {
                am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, when, pi);
            }
        } catch (SecurityException e) {
            am.setInexactRepeating(AlarmManager.RTC_WAKEUP, when, AlarmManager.INTERVAL_DAY, pi);
        }
    }

    private static void cancel(Context ctx, AlarmManager am, String id) {
        Intent i = new Intent(ctx, ReminderReceiver.class);
        PendingIntent pi = PendingIntent.getBroadcast(
                ctx, id.hashCode(), i,
                PendingIntent.FLAG_NO_CREATE | PendingIntent.FLAG_IMMUTABLE);
        if (pi != null) {
            am.cancel(pi);
            pi.cancel();
        }
    }
}
LUMEN_EOF

# =====================================================================
# 9. SMSRECEIVER.JAVA
# =====================================================================

cat > app/src/main/java/uz/lumen/agent/SmsReceiver.java << 'LUMEN_EOF'
package uz.lumen.agent;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.os.Bundle;
import android.provider.Telephony;
import android.telephony.SmsMessage;

import org.json.JSONArray;
import org.json.JSONObject;

import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class SmsReceiver extends BroadcastReceiver {

    private static final Pattern[] AMOUNT_PATTERNS = {
            Pattern.compile("(?:oplata|purchase|pokupka|xarid|to'lov|tulov|to\u2018lov)[^0-9]{0,30}([0-9][0-9 ,.]*)\\s*(?:UZS|so'm|so\u2018m|\u0441\u0443\u043c|sum)", Pattern.CASE_INSENSITIVE),
            Pattern.compile("(?:spisanie|spisano|debit|chiqim)[^0-9]{0,30}([0-9][0-9 ,.]*)\\s*(?:UZS|so'm|so\u2018m|\u0441\u0443\u043c|sum)", Pattern.CASE_INSENSITIVE),
            Pattern.compile("([0-9][0-9 ,.]*)\\s*(?:UZS|so'm|so\u2018m|\u0441\u0443\u043c|sum)[^0-9]{0,30}(?:spisano|xarid|oplata|to'lov)", Pattern.CASE_INSENSITIVE),
            Pattern.compile("summa[^0-9]{0,10}([0-9][0-9 ,.]*)\\s*(?:UZS|so'm|so\u2018m|\u0441\u0443\u043c)", Pattern.CASE_INSENSITIVE),
            Pattern.compile("([0-9]{3,}[0-9 ,.]*)\\s*(?:UZS|so'm|so\u2018m|\u0441\u0443\u043c)", Pattern.CASE_INSENSITIVE)
    };

    private static final Pattern MERCHANT = Pattern.compile(
            "(?:v |at |do'kon|magazin|merchant|terminal)[:\\s]+([A-Za-z0-9\\p{L} .&'-]{3,40})",
            Pattern.CASE_INSENSITIVE);

    private static final String[] BANK_SENDERS = {
            "HUMO", "UZCARD", "AGROBANK", "KAPITAL", "KDB", "ANOR", "ANORBANK",
            "IPAK", "IPOTEKA", "ASAKA", "ALOQA", "INFINBANK", "MICROKREDIT",
            "DAVR", "ORIENT", "TRASTBANK", "HAMKOR", "TURONBANK", "XALQ",
            "SAVDOGAR", "UZPROMSTROY", "SQB", "PAYME", "CLICK", "UPAY",
            "APELSIN", "TBC", "UZUM", "OCTOBANK", "GARANT", "ZIRAAT", "MKBANK"
    };

    // Kirim (daromad) xabarlarini o'tkazib yuborish uchun
    private static final String[] INCOME_WORDS = {
            "kelib tushdi", "postupil", "postuplenie", "received", "zachislenie",
            "qabul qilindi", "\u043f\u043e\u043f\u043e\u043b\u043d\u0435\u043d\u0438\u0435", "popolnenie"
    };

    @Override
    public void onReceive(Context ctx, Intent intent) {
        if (!Telephony.Sms.Intents.SMS_RECEIVED_ACTION.equals(intent.getAction())) {
            return;
        }
        Bundle b = intent.getExtras();
        if (b == null) {
            return;
        }
        try {
            SmsMessage[] msgs = Telephony.Sms.Intents.getMessagesFromIntent(intent);
            if (msgs == null) {
                return;
            }
            StringBuilder body = new StringBuilder();
            String from = "";
            for (SmsMessage m : msgs) {
                if (m == null) {
                    continue;
                }
                String mb = m.getMessageBody();
                body.append(mb == null ? "" : mb);
                if (from.isEmpty() && m.getOriginatingAddress() != null) {
                    from = m.getOriginatingAddress();
                }
            }
            parseAndStore(ctx, from, body.toString());
        } catch (Exception e) {
            // SMS o'qib bo'lmadi
        }
    }

    private void parseAndStore(Context ctx, String from, String body) {
        if (body == null || body.isEmpty()) {
            return;
        }

        String up = (from == null ? "" : from).toUpperCase();
        boolean isBank = false;
        for (String s : BANK_SENDERS) {
            if (up.contains(s)) {
                isBank = true;
                break;
            }
        }
        if (!isBank && !looksLikeBank(body)) {
            return;
        }

        String low = body.toLowerCase();
        for (String w : INCOME_WORDS) {
            if (low.contains(w)) {
                return;
            }
        }

        Long amount = extractAmount(body);
        if (amount == null || amount < 100) {
            return;
        }

        String merchant = extractMerchant(body);
        String category = guessCategory(merchant, body);

        try {
            SharedPreferences p = ctx.getSharedPreferences(MainActivity.PREFS, Context.MODE_PRIVATE);
            JSONArray q = new JSONArray(p.getString("bank_queue", "[]"));

            JSONObject o = new JSONObject();
            o.put("src", "sms");
            o.put("from", from == null ? "" : from);
            o.put("amount", amount);
            o.put("merchant", merchant);
            o.put("cat", category);
            o.put("body", body.length() > 200 ? body.substring(0, 200) : body);
            o.put("ts", System.currentTimeMillis());
            q.put(o);

            // ko'pi bilan 20 ta saqlaymiz
            if (q.length() > 20) {
                JSONArray trimmed = new JSONArray();
                for (int i = q.length() - 20; i < q.length(); i++) {
                    trimmed.put(q.get(i));
                }
                q = trimmed;
            }

            p.edit().putString("bank_queue", q.toString()).apply();
        } catch (Exception e) {
            // navbatga yozib bo'lmadi
        }
    }

    private boolean looksLikeBank(String body) {
        String b = body.toLowerCase();
        boolean hasCurrency = b.contains("uzs") || b.contains("so'm") || b.contains("so\u2018m") || b.contains("\u0441\u0443\u043c");
        boolean hasAction = b.contains("oplata") || b.contains("xarid") || b.contains("to'lov")
                || b.contains("tulov") || b.contains("purchase") || b.contains("pokupka")
                || b.contains("spisan") || b.contains("balans") || b.contains("karta");
        return hasCurrency && hasAction;
    }

    private Long extractAmount(String body) {
        for (Pattern p : AMOUNT_PATTERNS) {
            Matcher m = p.matcher(body);
            if (m.find()) {
                String s = m.group(1).replaceAll("[^0-9]", "");
                if (s.isEmpty()) {
                    continue;
                }
                try {
                    long v = Long.parseLong(s);
                    if (v >= 100) {
                        return v;
                    }
                } catch (Exception e) {
                    // raqam juda katta
                }
            }
        }
        return null;
    }

    private String extractMerchant(String body) {
        Matcher m = MERCHANT.matcher(body);
        if (m.find()) {
            return m.group(1).trim();
        }
        return "";
    }

    private String guessCategory(String merchant, String body) {
        String s = (merchant + " " + body).toLowerCase();

        if (s.contains("korzinka") || s.contains("makro") || s.contains("havas")
                || s.contains("magnum") || s.contains("market") || s.contains("bozor")
                || s.contains("supermarket") || s.contains("food")) {
            return "Oziq-ovqat";
        }
        if (s.contains("yandex") || s.contains("taxi") || s.contains("mytaxi")
                || s.contains("uklon") || s.contains("avtozapr") || s.contains("uzgaz")
                || s.contains("benzin") || s.contains("gaz") || s.contains("azs")) {
            return "Transport";
        }
        if (s.contains("apteka") || s.contains("dorixona") || s.contains("klinika")
                || s.contains("med") || s.contains("pharm") || s.contains("shifo")) {
            return "Sog\u2018liq";
        }
        if (s.contains("kino") || s.contains("cinema") || s.contains("game")
                || s.contains("spotify") || s.contains("netflix") || s.contains("kafe")
                || s.contains("cafe") || s.contains("restoran")) {
            return "Ko\u2018ngilochar";
        }
        if (s.contains("zara") || s.contains("lc wa") || s.contains("defacto")
                || s.contains("mango") || s.contains("adidas") || s.contains("nike")
                || s.contains("kiyim")) {
            return "Kiyim";
        }
        if (s.contains("ucell") || s.contains("beeline") || s.contains("humans")
                || s.contains("mobiuz") || s.contains("perfectum") || s.contains("komtex")
                || s.contains("tps") || s.contains("hududgaz") || s.contains("suv")
                || s.contains("elektr")) {
            return "Kommunal";
        }
        return "Boshqa";
    }
}
LUMEN_EOF

# =====================================================================
# 10. NOTIFLISTENER.JAVA (Click / Payme)
# =====================================================================

cat > app/src/main/java/uz/lumen/agent/NotifListener.java << 'LUMEN_EOF'
package uz.lumen.agent;

import android.app.Notification;
import android.content.SharedPreferences;
import android.os.Bundle;
import android.service.notification.NotificationListenerService;
import android.service.notification.StatusBarNotification;

import org.json.JSONArray;
import org.json.JSONObject;

import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class NotifListener extends NotificationListenerService {

    private static final Pattern AMOUNT = Pattern.compile(
            "([0-9][0-9 ,.]{2,})\\s*(?:UZS|so'm|so\u2018m|\u0441\u0443\u043c|sum)",
            Pattern.CASE_INSENSITIVE);

    private static final String[] WATCHED = {
            "uz.click.evo",
            "com.payme.app",
            "uz.payme",
            "uz.dida.payme"
    };

    private static final String[] INCOME_WORDS = {
            "kelib tushdi", "postupil", "received", "qabul",
            "\u043f\u043e\u043f\u043e\u043b\u043d", "popoln", "zachisl"
    };

    private long lastTs = 0;
    private long lastAmount = 0;

    @Override
    public void onNotificationPosted(StatusBarNotification sbn) {
        try {
            String pkg = sbn.getPackageName();
            boolean watched = false;
            for (String w : WATCHED) {
                if (w.equals(pkg)) {
                    watched = true;
                    break;
                }
            }
            if (!watched) {
                return;
            }

            Notification n = sbn.getNotification();
            if (n == null) {
                return;
            }
            Bundle extras = n.extras;
            if (extras == null) {
                return;
            }

            CharSequence tc = extras.getCharSequence(Notification.EXTRA_TITLE);
            CharSequence xc = extras.getCharSequence(Notification.EXTRA_TEXT);
            CharSequence bc = extras.getCharSequence(Notification.EXTRA_BIG_TEXT);

            String title = tc == null ? "" : tc.toString();
            String text = xc == null ? "" : xc.toString();
            String big = bc == null ? "" : bc.toString();
            String body = (title + " | " + text + " | " + big).trim();

            String bl = body.toLowerCase();
            for (String w : INCOME_WORDS) {
                if (bl.contains(w)) {
                    return;
                }
            }

            Matcher m = AMOUNT.matcher(body);
            if (!m.find()) {
                return;
            }

            long amount;
            try {
                amount = Long.parseLong(m.group(1).replaceAll("[^0-9]", ""));
            } catch (Exception e) {
                return;
            }
            if (amount < 100) {
                return;
            }

            // bir xil bildirishnoma ikki marta kelishi mumkin
            long now = System.currentTimeMillis();
            if (amount == lastAmount && now - lastTs < 15000) {
                return;
            }
            lastAmount = amount;
            lastTs = now;

            SharedPreferences p = getSharedPreferences(MainActivity.PREFS, MODE_PRIVATE);
            JSONArray q = new JSONArray(p.getString("bank_queue", "[]"));

            JSONObject o = new JSONObject();
            o.put("src", pkg);
            o.put("amount", amount);
            o.put("body", body.length() > 200 ? body.substring(0, 200) : body);
            o.put("ts", now);
            o.put("cat", "Boshqa");
            o.put("merchant", title);
            q.put(o);

            if (q.length() > 20) {
                JSONArray trimmed = new JSONArray();
                for (int i = q.length() - 20; i < q.length(); i++) {
                    trimmed.put(q.get(i));
                }
                q = trimmed;
            }

            p.edit().putString("bank_queue", q.toString()).apply();
        } catch (Exception e) {
            // bildirishnomani o'qib bo'lmadi
        }
    }

    @Override
    public void onNotificationRemoved(StatusBarNotification sbn) {
    }
}
LUMEN_EOF

# =====================================================================
# 11. HEALTHCONNECTHELPER.JAVA (faqat Callback interfeysi)
# =====================================================================

cat > app/src/main/java/uz/lumen/agent/HealthConnectHelper.java << 'LUMEN_EOF'
package uz.lumen.agent;

/**
 * Kotlin tomonidagi HealthConnectKt natijani shu interfeys orqali qaytaradi.
 * Java'dan lambda bilan ishlatish uchun bitta metodli (SAM) interfeys.
 */
public class HealthConnectHelper {

    public interface Callback {
        void onResult(String json);
    }

    private HealthConnectHelper() {
    }
}
LUMEN_EOF

# =====================================================================
# 12. HEALTHCONNECTKT.KT (haqiqiy Health Connect o'qish)
# =====================================================================

cat > app/src/main/java/uz/lumen/agent/HealthConnectKt.kt << 'LUMEN_EOF'
package uz.lumen.agent

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.net.Uri
import androidx.health.connect.client.HealthConnectClient
import androidx.health.connect.client.PermissionController
import androidx.health.connect.client.permission.HealthPermission
import androidx.health.connect.client.records.HeartRateRecord
import androidx.health.connect.client.records.HydrationRecord
import androidx.health.connect.client.records.SleepSessionRecord
import androidx.health.connect.client.records.StepsRecord
import androidx.health.connect.client.records.WeightRecord
import androidx.health.connect.client.request.ReadRecordsRequest
import androidx.health.connect.client.time.TimeRangeFilter
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import org.json.JSONObject
import java.time.Instant
import java.time.ZoneId
import java.time.temporal.ChronoUnit
import kotlin.math.roundToLong

object HealthConnectKt {

    const val REQ_HC = 220

    private const val HC_PKG = "com.google.android.apps.healthdata"

    private val PERMS = setOf(
        HealthPermission.getReadPermission(StepsRecord::class),
        HealthPermission.getReadPermission(HeartRateRecord::class),
        HealthPermission.getReadPermission(SleepSessionRecord::class),
        HealthPermission.getReadPermission(WeightRecord::class),
        HealthPermission.getReadPermission(HydrationRecord::class)
    )

    private fun dayKey(instant: Instant): String {
        val d = instant.atZone(ZoneId.systemDefault()).toLocalDate()
        return String.format("%04d-%02d-%02d", d.year, d.monthValue, d.dayOfMonth)
    }

    private fun err(code: String): String =
        JSONObject().put("ok", false).put("error", code).toString()

    @JvmStatic
    fun status(ctx: Context): Int {
        return try {
            HealthConnectClient.getSdkStatus(ctx, HC_PKG)
        } catch (e: Throwable) {
            -1
        }
    }

    @JvmStatic
    fun requestPermissions(act: Activity) {
        try {
            val st = status(act)
            if (st != HealthConnectClient.SDK_AVAILABLE) {
                openStore(act)
                return
            }
            val contract = PermissionController.createRequestPermissionResultContract()
            val intent = contract.createIntent(act, PERMS)
            act.startActivityForResult(intent, REQ_HC)
        } catch (e: Throwable) {
            openStore(act)
        }
    }

    private fun openStore(act: Activity) {
        try {
            act.startActivity(
                Intent(Intent.ACTION_VIEW, Uri.parse("market://details?id=$HC_PKG"))
            )
        } catch (e: Throwable) {
            try {
                act.startActivity(
                    Intent(
                        Intent.ACTION_VIEW,
                        Uri.parse("https://play.google.com/store/apps/details?id=$HC_PKG")
                    )
                )
            } catch (ignored: Throwable) {
            }
        }
    }

    @JvmStatic
    fun sync(ctx: Context, cb: HealthConnectHelper.Callback) {
        val st = status(ctx)
        if (st != HealthConnectClient.SDK_AVAILABLE) {
            cb.onResult(err("unavailable"))
            return
        }

        val client = try {
            HealthConnectClient.getOrCreate(ctx)
        } catch (e: Throwable) {
            cb.onResult(err("unavailable"))
            return
        }

        CoroutineScope(Dispatchers.IO).launch {
            try {
                val granted = client.permissionController.getGrantedPermissions()
                if (!granted.containsAll(PERMS)) {
                    cb.onResult(err("denied"))
                    return@launch
                }

                val end = Instant.now()
                val start = end.minus(7, ChronoUnit.DAYS)
                val range = TimeRangeFilter.between(start, end)

                val steps = HashMap<String, Double>()
                val waterMl = HashMap<String, Double>()
                val pulseLast = HashMap<String, Pair<Instant, Double>>()
                val weightLast = HashMap<String, Pair<Instant, Double>>()
                val sleepHours = HashMap<String, Double>()

                // --- Qadamlar (kun bo'yicha yig'indi) ---
                try {
                    val res = client.readRecords(
                        ReadRecordsRequest(
                            recordType = StepsRecord::class,
                            timeRangeFilter = range
                        )
                    )
                    for (r in res.records) {
                        val k = dayKey(r.startTime)
                        steps[k] = (steps[k] ?: 0.0) + r.count.toDouble()
                    }
                } catch (e: Throwable) {
                }

                // --- Puls (kundagi oxirgi o'lchov) ---
                try {
                    val res = client.readRecords(
                        ReadRecordsRequest(
                            recordType = HeartRateRecord::class,
                            timeRangeFilter = range
                        )
                    )
                    for (r in res.records) {
                        for (s in r.samples) {
                            val k = dayKey(s.time)
                            val prev = pulseLast[k]
                            if (prev == null || s.time.isAfter(prev.first)) {
                                pulseLast[k] = Pair(s.time, s.beatsPerMinute.toDouble())
                            }
                        }
                    }
                } catch (e: Throwable) {
                }

                // --- Vazn (kundagi oxirgi o'lchov) ---
                try {
                    val res = client.readRecords(
                        ReadRecordsRequest(
                            recordType = WeightRecord::class,
                            timeRangeFilter = range
                        )
                    )
                    for (r in res.records) {
                        val k = dayKey(r.time)
                        val prev = weightLast[k]
                        if (prev == null || r.time.isAfter(prev.first)) {
                            weightLast[k] = Pair(r.time, r.weight.inKilograms)
                        }
                    }
                } catch (e: Throwable) {
                }

                // --- Uyqu (sessiyalar yig'indisi, soatda) ---
                try {
                    val res = client.readRecords(
                        ReadRecordsRequest(
                            recordType = SleepSessionRecord::class,
                            timeRangeFilter = range
                        )
                    )
                    for (r in res.records) {
                        val k = dayKey(r.endTime)
                        val h = ChronoUnit.MINUTES.between(r.startTime, r.endTime) / 60.0
                        if (h > 0) {
                            sleepHours[k] = (sleepHours[k] ?: 0.0) + h
                        }
                    }
                } catch (e: Throwable) {
                }

                // --- Suv (millilitr, keyin stakanga aylantiramiz) ---
                try {
                    val res = client.readRecords(
                        ReadRecordsRequest(
                            recordType = HydrationRecord::class,
                            timeRangeFilter = range
                        )
                    )
                    for (r in res.records) {
                        val k = dayKey(r.startTime)
                        waterMl[k] = (waterMl[k] ?: 0.0) + r.volume.inMilliliters
                    }
                } catch (e: Throwable) {
                }

                val days = JSONObject()
                val allKeys = HashSet<String>()
                allKeys.addAll(steps.keys)
                allKeys.addAll(waterMl.keys)
                allKeys.addAll(pulseLast.keys)
                allKeys.addAll(weightLast.keys)
                allKeys.addAll(sleepHours.keys)

                for (k in allKeys) {
                    val o = JSONObject()
                    steps[k]?.let { o.put("steps", it.roundToLong()) }
                    pulseLast[k]?.let { o.put("pulse", it.second.roundToLong()) }
                    weightLast[k]?.let { o.put("weight", (it.second * 10.0).roundToLong() / 10.0) }
                    sleepHours[k]?.let { o.put("sleep", (it * 10.0).roundToLong() / 10.0) }
                    waterMl[k]?.let {
                        // 1 stakan = 250 ml
                        val glasses = (it / 250.0).roundToLong()
                        if (glasses > 0) o.put("water", glasses)
                    }
                    if (o.length() > 0) {
                        days.put(k, o)
                    }
                }

                val out = JSONObject()
                out.put("ok", true)
                out.put("days", days)
                out.put("count", days.length())
                cb.onResult(out.toString())
            } catch (e: Throwable) {
                cb.onResult(err(e.message ?: "error"))
            }
        }
    }
}
LUMEN_EOF

# =====================================================================
# 13. STRINGS.XML
# =====================================================================

mkdir -p app/src/main/res/values

cat > app/src/main/res/values/strings.xml << 'LUMEN_EOF'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="app_name">Agent Lumen</string>
</resources>
LUMEN_EOF

# =====================================================================
# 14. IC_LAUNCHER.XML
# =====================================================================

mkdir -p app/src/main/res/drawable

cat > app/src/main/res/drawable/ic_launcher.xml << 'LUMEN_EOF'
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="108"
    android:viewportHeight="108">
    <path
        android:fillColor="#0B1550"
        android:pathData="M0,0h108v108h-108z" />
    <path
        android:fillColor="#2DE2FF"
        android:pathData="M30,18m-4,0a4,4 0,1 1,8 0a4,4 0,1 1,-8 0" />
    <path
        android:fillColor="#2DE2FF"
        android:pathData="M78,18m-4,0a4,4 0,1 1,8 0a4,4 0,1 1,-8 0" />
    <path
        android:fillColor="#FFFFFF"
        android:pathData="M30,34H78A16,16 0 0 1 94,50V68A16,16 0 0 1 78,84H30A16,16 0 0 1 14,68V50A16,16 0 0 1 30,34Z" />
    <path
        android:fillColor="#0A1230"
        android:pathData="M32,46H76A10,10 0 0 1 86,56V64A10,10 0 0 1 76,74H32A10,10 0 0 1 22,64V56A10,10 0 0 1 32,46Z" />
    <path
        android:fillColor="#14142E"
        android:pathData="M34,36L38,24Q54,20 70,24L74,36Z" />
    <path
        android:fillColor="#2DE2FF"
        android:pathData="M38,52H44A3,3 0 0 1 47,55V61A3,3 0 0 1 44,64H38A3,3 0 0 1 35,61V55A3,3 0 0 1 38,52Z" />
    <path
        android:fillColor="#2DE2FF"
        android:pathData="M64,52H70A3,3 0 0 1 73,55V61A3,3 0 0 1 70,64H64A3,3 0 0 1 61,61V55A3,3 0 0 1 64,52Z" />
</vector>
LUMEN_EOF

# =====================================================================
# 15. CONFIG.JS
# =====================================================================

mkdir -p app/src/main/assets

cat > app/src/main/assets/config.js << 'LUMEN_EOF'
window.LUMEN_CONFIG = {
  apiKey: '__GEMINI_API_KEY__',
  model: 'gemini-flash-latest',
  trialDays: 7,
  priceUzs: 49000,
  telegramPay: 'https://t.me/agentlumen_pay'
};
LUMEN_EOF

# =====================================================================
# 16. INDEX.HTML
# =====================================================================

cat > app/src/main/assets/index.html << 'LUMEN_HTML_EOF'
<!doctype html>
<html lang="uz">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover,user-scalable=no">
<title>Agent Lumen</title>
<meta name="theme-color" content="#050a22">
<style>
:root{--bg:#050a22;--bg2:#0b1550;--cy:#2de2ff;--vi:#8c6bff;--bl:#4d8dff;--mu:#9fb0ff}
*{box-sizing:border-box;-webkit-tap-highlight-color:transparent}
html,body{margin:0;height:100%;background:var(--bg);color:#fff;font-family:Inter,'Helvetica Neue',Helvetica,Arial,sans-serif;overflow:hidden}
#app{height:100vh;height:100dvh;display:flex;flex-direction:column;background:radial-gradient(ellipse at 50% 0%,#17308f 0%,var(--bg2) 38%,var(--bg) 80%)}
.scr{flex:1;display:flex;flex-direction:column;padding:calc(env(safe-area-inset-top) + 28px) 24px calc(env(safe-area-inset-bottom) + 24px);overflow-y:auto;animation:fin .35s ease both}
@keyframes fin{from{opacity:0;transform:translateY(16px)}to{opacity:1;transform:none}}
h1{font-size:30px;line-height:1.1;margin:18px 0 8px;letter-spacing:-1px}
p.sub{color:var(--mu);font-size:16px;line-height:1.4;margin:0 0 20px}
label.l{display:block;color:var(--mu);font-size:13px;font-weight:700;letter-spacing:2px;margin:18px 0 8px}
input,textarea,select{width:100%;background:rgba(255,255,255,.08);border:2px solid rgba(255,255,255,.15);border-radius:18px;color:#fff;font-size:17px;padding:14px 18px;outline:none;font-family:inherit}
input:focus,textarea:focus{border-color:var(--cy)}
input.bad,textarea.bad{border-color:#ff5a5f;animation:shk .3s}
@keyframes shk{25%{transform:translateX(-8px)}75%{transform:translateX(8px)}}
.chips{display:flex;flex-wrap:wrap;gap:10px;margin:14px 0}
.chip{padding:10px 16px;border-radius:999px;border:2px solid rgba(255,255,255,.18);background:rgba(255,255,255,.06);color:#fff;font-size:15px;font-weight:600;font-family:inherit}
.chip.on{background:var(--cy);color:#07102e;border-color:var(--cy)}
.chip:disabled{opacity:.45}
.btn{margin-top:auto;padding:16px;border:0;border-radius:20px;font-size:18px;font-weight:800;color:#07102e;background:linear-gradient(135deg,var(--cy),#7fb0ff);font-family:inherit;width:100%}
.btn.ghost{background:transparent;color:var(--mu);border:2px solid rgba(255,255,255,.18);margin-top:12px}
.btn.red{background:rgba(255,90,95,.18);color:#ff8a8e;border:2px solid #ff5a5f;margin-top:12px}
.btn.sm{margin-top:14px}
.sp{flex:1;min-height:16px}
.dots{display:flex;gap:8px;margin-bottom:6px}
.dot{height:6px;flex:1;border-radius:3px;background:rgba(255,255,255,.15)}
.dot.on{background:var(--cy)}
.robot{animation:bob 3s ease-in-out infinite}
@keyframes bob{50%{transform:translateY(-8px)}}
.eye{animation:blink 5s infinite;transform-origin:center;transform-box:fill-box}
@keyframes blink{0%,94%,100%{transform:scaleY(1)}97%{transform:scaleY(.1)}}
.hdr{display:flex;align-items:center;gap:10px;padding:calc(env(safe-area-inset-top) + 10px) 14px 10px;background:rgba(5,10,34,.75);border-bottom:1px solid rgba(255,255,255,.08)}
.hdr .t{flex:1;min-width:0}
.hdr .t b{font-size:18px}
.hdr .t span{display:block;font-size:12px;color:var(--mu);white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.hdr .t span:before{content:'';display:inline-block;width:7px;height:7px;border-radius:50%;background:#7dffb3;margin-right:6px}
.hdr .t span.nd:before{content:none}
.gear{width:40px;height:40px;border-radius:50%;border:0;background:rgba(255,255,255,.08);color:#fff;font-size:20px;flex:none}
#msgs{flex:1;overflow-y:auto;padding:12px 16px}
.m{max-width:86%;padding:12px 16px;border-radius:22px;margin:8px 0;line-height:1.42;font-size:17px;word-wrap:break-word;animation:fin .25s ease both}
.m p{margin:0 0 6px}
.m p:last-child{margin:0}
.m ul,.m ol{margin:4px 0 6px;padding-left:22px}
.m code{background:rgba(0,0,0,.3);padding:1px 6px;border-radius:6px}
.m.u{margin-left:auto;background:rgba(255,255,255,.15);border-bottom-right-radius:6px}
.m.a{background:linear-gradient(135deg,#6b57e8,#4d8dff);border-bottom-left-radius:6px}
.m.err{background:rgba(255,90,95,.2);border:1px solid #ff5a5f}
.typing span{display:inline-block;width:8px;height:8px;border-radius:50%;background:#fff;margin:0 2px;animation:tp 1s infinite}
.typing span:nth-child(2){animation-delay:.15s}
.typing span:nth-child(3){animation-delay:.3s}
@keyframes tp{0%,60%,100%{transform:translateY(0);opacity:.5}30%{transform:translateY(-6px);opacity:1}}
#quick{display:flex;gap:8px;overflow-x:auto;padding:6px 16px 8px;scrollbar-width:none}
#quick .chip{white-space:nowrap;font-size:14px;padding:8px 13px}
.bar{display:flex;gap:10px;align-items:flex-end;padding:8px 12px calc(env(safe-area-inset-bottom) + 12px);background:rgba(5,10,34,.85)}
.bar textarea{flex:1;max-height:120px;border-radius:24px;padding:13px 18px;resize:none;font-size:17px}
.send{width:50px;height:50px;border-radius:50%;border:0;background:linear-gradient(135deg,var(--cy),#7fb0ff);color:#07102e;font-size:22px;font-weight:900}
.send.mic{background:rgba(255,255,255,.12);color:#fff}
.send.mic.rec{background:#ff5a6e;animation:ring 1.2s infinite}
.send:disabled{opacity:.4}
.banner{margin:8px 12px;padding:11px 14px;border-radius:14px;background:rgba(255,207,90,.15);border:1px solid #ffcf5a;font-size:14px;line-height:1.35}
.banner.pay{background:rgba(141,255,179,.1);border-color:#7dffb3}
.banner b{color:#fff}
a{color:var(--cy)}
.body{flex:1;overflow-y:auto;padding:12px 16px calc(env(safe-area-inset-bottom) + 28px)}
h3{font-size:13px;letter-spacing:2px;color:var(--mu);margin:20px 0 10px;font-weight:800;text-transform:uppercase}
.mu{color:var(--mu);font-size:14px;line-height:1.4}
.small{font-size:13px;opacity:.85}
.sgrid{display:grid;grid-template-columns:1fr 1fr;gap:12px;margin-top:14px}
.sc{text-align:left;background:linear-gradient(160deg,rgba(255,255,255,.1),rgba(255,255,255,.04));border:1.5px solid rgba(255,255,255,.12);border-top:3px solid var(--ac);border-radius:22px;padding:13px;color:#fff;font-family:inherit;min-height:128px;display:flex;flex-direction:column}
.sc.wide{grid-column:1/3;min-height:94px}
.sc .ic{font-size:24px}
.sc .tt{font-size:12px;letter-spacing:1.5px;color:var(--ac);font-weight:800;margin-top:6px;text-transform:uppercase}
.sc .mv{font-size:18px;font-weight:900;margin-top:6px;line-height:1.15;word-wrap:break-word}
.sc .sb{font-size:12px;color:var(--mu);margin-top:auto;padding-top:6px;line-height:1.25}
.sc .lock{position:absolute;font-size:14px}
.today{display:flex;align-items:center;gap:14px;padding:14px;border-radius:22px;background:rgba(255,255,255,.07);border:1.5px solid rgba(255,255,255,.12)}
.today b{font-size:18px}
.today p{margin:4px 0 10px;color:var(--mu);font-size:14px}
.kp3{display:grid;grid-template-columns:repeat(3,1fr);gap:10px}
.kp{background:rgba(255,255,255,.08);border-radius:18px;padding:12px 8px;text-align:center}
.kp span{display:block;font-size:11px;letter-spacing:1px;color:var(--mu);font-weight:800}
.kp b{display:block;font-size:17px;margin-top:6px;word-break:break-word}
.pos{color:#7dffb3}
.neg{color:#ff8a8e}
.brow{margin:10px 0}
.bl{display:flex;justify-content:space-between;font-size:14px;margin-bottom:5px}
.bt{height:10px;background:rgba(255,255,255,.1);border-radius:5px;overflow:hidden}
.bf{height:100%;border-radius:5px}
.li{display:flex;align-items:center;gap:12px;padding:12px 14px;margin:8px 0;border-radius:18px;background:rgba(255,255,255,.07)}
.li.late{border:1.5px solid #ffcf5a}
.lm{flex:1;min-width:0}
.lm b{display:block;font-size:16px}
.lm span{font-size:12px;color:var(--mu)}
.la{font-weight:900;font-size:16px;white-space:nowrap}
.x{width:32px;height:32px;border-radius:50%;border:0;background:rgba(255,255,255,.1);color:#fff;font-size:18px;flex:none;font-family:inherit}
.ck{width:32px;height:32px;border-radius:50%;border:2.5px solid var(--cy);background:transparent;color:#07102e;font-size:18px;font-weight:900;flex:none;font-family:inherit}
.ck.on{background:var(--cy)}
.seg{display:flex;gap:10px}
.chart{display:flex;align-items:flex-end;gap:8px;height:150px;padding:8px 6px;background:rgba(255,255,255,.05);border-radius:18px}
.cb{flex:1;display:flex;flex-direction:column;align-items:center;justify-content:flex-end;height:100%}
.cf{width:70%;max-width:32px;border-radius:8px 8px 3px 3px;background:linear-gradient(180deg,var(--cy),var(--vi))}
.cf.hk{background:linear-gradient(180deg,#7dffb3,#2de2ff)}
.cv{font-size:10px;color:var(--mu);margin-bottom:3px;min-height:14px}
.cd{font-size:11px;color:var(--mu);margin-top:4px}
.pb{height:10px;background:rgba(255,255,255,.1);border-radius:6px;overflow:hidden;margin:6px 0 4px}
.pb div{height:100%;background:linear-gradient(90deg,var(--cy),#7dffb3);border-radius:6px}
.step{display:flex;gap:8px;flex:none}
.step button{width:38px;height:34px;border-radius:12px;border:0;background:rgba(255,255,255,.12);color:#fff;font-size:14px;font-weight:800;font-family:inherit}
.rep{background:rgba(255,255,255,.07);border-radius:20px;padding:14px;margin-top:12px}
details.dg{margin-top:14px;background:rgba(255,255,255,.05);border-radius:14px;padding:10px 14px}
details.dg summary{color:var(--mu);font-size:14px}
details.dg pre{white-space:pre-wrap;font-size:12px;color:var(--mu);font-family:inherit}
.st{padding:6px 11px;border-radius:999px;border:0;font-size:12px;font-weight:800;font-family:inherit;color:#07102e;background:#9fb0ff;flex:none}
.st.s1{background:#ffcf5a}
.st.s2{background:#7dffb3}
.vbody{flex:1;display:flex;flex-direction:column;align-items:center;padding:10px 20px calc(env(safe-area-inset-bottom) + 20px);overflow:hidden}
.vtr{width:100%;flex:1;overflow-y:auto;font-size:17px;line-height:1.45;min-height:50px}
.vtr .u{color:var(--mu);font-size:16px;margin-bottom:10px;font-style:italic}
.vtr .a p{margin:0 0 8px}
.vtr .inf{margin-top:10px;font-size:13px;color:#ffcf5a;white-space:pre-line}
.orbwrap{position:relative;width:190px;height:190px;display:flex;align-items:center;justify-content:center;margin:4px 0;flex:none}
.orb{position:absolute;left:0;top:0;right:0;bottom:0;border-radius:50%;background:radial-gradient(circle,rgba(45,226,255,.55),rgba(140,107,255,.28) 60%,rgba(140,107,255,0) 74%);transform:scale(calc(.82 + var(--lv,0)*.4));transition:transform .12s}
.orb.listening{animation:ring 1.4s infinite}
.orb.thinking{animation:think 1s ease-in-out infinite alternate}
.orb.speaking{animation:speakp .55s ease-in-out infinite alternate}
@keyframes ring{0%{box-shadow:0 0 0 0 rgba(45,226,255,.5)}100%{box-shadow:0 0 0 38px rgba(45,226,255,0)}}
@keyframes think{from{opacity:.45}to{opacity:1}}
@keyframes speakp{from{filter:brightness(.9)}to{filter:brightness(1.35)}}
.orbrobot{position:relative}
.vst{font-size:17px;font-weight:800;color:var(--cy);min-height:24px;text-align:center}
.micbig{width:84px;height:84px;border-radius:50%;border:0;font-size:34px;background:linear-gradient(135deg,var(--cy),#7fb0ff);margin:12px 0 8px;flex:none}
.micbig.on{background:linear-gradient(135deg,#ff5a6e,#ff8a8e);animation:ring 1.2s infinite}
.qa{display:flex;gap:8px;margin-top:12px;align-items:center}
.qa input{flex:1;border-radius:22px;padding:12px 16px;font-size:15px}
.qa .x{width:44px;height:44px;font-size:19px}
.qa .x.rec{background:#ff5a6e}
.qa .go{width:44px;height:44px;border-radius:50%;border:0;background:linear-gradient(135deg,var(--cy),#7fb0ff);color:#07102e;font-weight:900;font-size:19px;flex:none;font-family:inherit}
.qres{margin-top:10px;background:rgba(125,255,179,.10);border:1.5px solid #7dffb3;border-radius:18px;padding:12px 14px}
.qres.err{background:rgba(255,90,95,.12);border-color:#ff5a5f}
.qres .ln{font-size:14px;margin:4px 0}
.ins{margin:14px 0 4px;padding:14px 16px;border-radius:20px;background:rgba(255,207,90,.08);border:1.5px solid rgba(255,207,90,.5)}
.ins .ih{font-size:11px;letter-spacing:2px;color:#ffcf5a;font-weight:800;margin-bottom:6px}
.ins .ln{font-size:14px;margin:5px 0}
.tms{font-size:11px;color:rgba(255,255,255,.55);margin-top:5px}
.hksync{display:flex;align-items:center;gap:10px;margin-bottom:6px;flex-wrap:wrap}
.bankcard{margin:10px 0;padding:14px;border-radius:20px;background:rgba(45,226,255,.1);border:1.5px solid var(--cy)}
.bankcard .bh{font-size:11px;letter-spacing:2px;color:var(--cy);font-weight:800;margin-bottom:6px}
.bankcard .bm{font-size:19px;font-weight:900}
.bankcard .bs{font-size:13px;color:var(--mu);margin:4px 0 10px;word-break:break-word}
.bankcard .row{display:flex;gap:8px;flex-wrap:wrap}
.modal{position:fixed;left:0;top:0;right:0;bottom:0;background:rgba(3,6,20,.94);z-index:50;display:flex;flex-direction:column;padding:calc(env(safe-area-inset-top) + 24px) 22px calc(env(safe-area-inset-bottom) + 22px);overflow-y:auto}
.modal h1{font-size:28px;margin-top:10px}
.plan{border:2px solid rgba(255,255,255,.18);border-radius:22px;padding:16px;margin:10px 0;background:rgba(255,255,255,.05)}
.plan.best{border-color:var(--cy);background:rgba(45,226,255,.08)}
.plan .pn{font-size:17px;font-weight:800}
.plan .pp{font-size:25px;font-weight:900;margin:6px 0}
.plan .pd{font-size:13px;color:var(--mu)}
.feat{font-size:15px;margin:7px 0;line-height:1.35}
.perm{margin:10px 0;padding:13px 15px;border-radius:18px;background:rgba(255,255,255,.07);border:1.5px solid rgba(255,255,255,.12)}
.perm b{font-size:15px}
.perm p{margin:5px 0 9px;font-size:13px;color:var(--mu);line-height:1.35}
.perm.ok{border-color:#7dffb3;background:rgba(125,255,179,.08)}
</style>
</head>
<body>
<div id="app"></div>
<div id="modal"></div>
<script src="config.js"></script>
<script>
/* =====================================================================
   1. SAQLASH VA ASOSIY O'ZGARUVCHILAR
   ===================================================================== */
var LS = {
  get: function (k, d) {
    try { var v = localStorage.getItem(k); return v ? JSON.parse(v) : d; } catch (e) { return d; }
  },
  set: function (k, v) {
    try { localStorage.setItem(k, JSON.stringify(v)); } catch (e) {}
  }
};

var CFG = window.LUMEN_CONFIG || {};
var NAT = window.LumenNative || null;

var profile = LS.get('lumen_profile', null);
var hist = LS.get('lumen_hist', []);
var settings = LS.get('lumen_settings', {apiKey: '', model: ''});
var sub = LS.get('lumen_sub', null);

var view = 'welcome';
var busy = false;
var prevView = 'home';

var STEPS = ['welcome', 'name', 'job', 'needs', 'style', 'key'];
var NEEDS = ['Kun rejasi', 'Sog‘liq', 'Moliya', 'O‘qish', 'Ish unumdorligi', 'Ijod', 'Sayohat', 'Oila'];
var JOBS = ['Talaba', 'Dasturchi', 'Tadbirkor', 'O‘qituvchi', 'Shifokor', 'Dizayner', 'Haydovchi', 'Boshqa'];
var TONES = ['Do‘stona', 'Rasmiy', 'Qisqa va aniq', 'Motivatsion'];

var NEED_PROMPT = {
  'Kun rejasi': 'Bugungi kunim uchun aniq reja tuz.',
  'Sog‘liq': 'Sog‘lig‘im uchun bugun nimalarga e’tibor berishim kerak? Qisqa maslahat ber.',
  'Moliya': 'Xarajatlarimni nazorat qilish uchun oddiy reja taklif qil.',
  'O‘qish': 'Bugun nima o‘rganishim mumkin? Qisqa o‘quv reja ber.',
  'Ish unumdorligi': 'Ish unumdorligimni oshirish uchun 3 ta amaliy maslahat ber.',
  'Ijod': 'Menga ijodiy g‘oya ber va boshlash uchun qadamlarni ayt.',
  'Sayohat': 'Yaqin hafta oxiri uchun sayohat g‘oyasi ber.',
  'Oila': 'Oilam bilan vaqt o‘tkazish uchun bugun nima qilsam bo‘ladi?'
};

var draft = {name: '', job: '', needs: [], extra: '', tone: TONES[0], goal: '', wake: '07:00'};

var app = document.getElementById('app');
var modalEl = document.getElementById('modal');

function $(id) { return document.getElementById(id); }
function esc(s) {
  return String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
}

/* =====================================================================
   2. OBUNA VA SINOV MUDDATI
   ===================================================================== */
var TRIAL_DAYS = CFG.trialDays || 7;
var PRICE = CFG.priceUzs || 49000;

function initSub() {
  if (!sub) {
    sub = {start: Date.now(), paidUntil: 0, plan: ''};
    LS.set('lumen_sub', sub);
  }
}
function trialLeft() {
  if (!sub) { return TRIAL_DAYS; }
  var used = Math.floor((Date.now() - sub.start) / 86400000);
  return Math.max(0, TRIAL_DAYS - used);
}
function isPaid() { return !!(sub && sub.paidUntil > Date.now()); }
function isActive() { return isPaid() || trialLeft() > 0; }
function paidDaysLeft() {
  return (sub && sub.paidUntil) ? Math.ceil((sub.paidUntil - Date.now()) / 86400000) : 0;
}
function grantSub(months) {
  var base = isPaid() ? sub.paidUntil : Date.now();
  sub.paidUntil = base + months * 30 * 86400000;
  sub.plan = months >= 12 ? 'yillik' : 'oylik';
  LS.set('lumen_sub', sub);
  closeModal();
  alert('Obuna faollashtirildi: ' + paidDaysLeft() + ' kun.');
  render();
}
function openPayLink(months) {
  var base = CFG.telegramPay || 'https://t.me/';
  var url = base + '?text=' + encodeURIComponent('Agent Lumen obuna: ' + (months >= 12 ? 'yillik' : 'oylik'));
  if (NAT && NAT.openUrl) { NAT.openUrl(url); } else { window.open(url, '_blank'); }
}
function closeModal() { modalEl.innerHTML = ''; }
function openPaywall(reason) {
  var L = {monitor: 'Monitoring bo‘limlari', voice: 'Ovozli suhbat', report: 'Hisobotchi agent'};
  modalEl.innerHTML = '<div class="modal">' +
    '<div style="text-align:center">' + robot(110) + '</div>' +
    '<h1>' + (trialLeft() > 0 ? 'Obuna' : 'Sinov muddati tugadi') + '</h1>' +
    '<p class="sub">' + (L[reason] || 'Bu bo‘lim') + ' obuna bilan ishlaydi. Chat va tez yozuv bepul qoladi.</p>' +
    '<div class="plan best"><div class="pn">Oylik obuna</div><div class="pp">' + num(PRICE) + ' so‘m</div><div class="pd">har oyda, istalgan vaqtda bekor qilasiz</div></div>' +
    '<div class="plan"><div class="pn">Yillik obuna</div><div class="pp">' + num(PRICE * 10) + ' so‘m</div><div class="pd">2 oy bepul (' + num(Math.round(PRICE * 10 / 12)) + ' so‘m/oy)</div></div>' +
    '<div class="feat">✓ 7 bo‘limli monitoring va eslatmalar</div>' +
    '<div class="feat">✓ Bank SMS va Click/Payme avtomatik qayd</div>' +
    '<div class="feat">✓ Ovozli suhbat va hisobotchi agent</div>' +
    '<div class="feat">✓ Health Connect: soat va fitnes ma‘lumotlari</div>' +
    '<div class="feat">✓ Tejash tahlili va shifokor uchun hisobot</div>' +
    '<button class="btn" data-a="payMonth">Oylik obunani olish</button>' +
    '<button class="btn ghost" data-a="payYear">Yillik obunani olish</button>' +
    '<button class="btn ghost" data-a="haveCode">Menda promo-kod bor</button>' +
    '<button class="btn ghost" data-a="closePay">Keyinroq</button>' +
    '<p class="mu small" style="margin-top:14px">To‘lov hozircha qo‘lda tasdiqlanadi: tugmani bossangiz Telegram ochiladi, to‘lovdan keyin sizga kod yuboriladi.</p>' +
    '</div>';
}

/* =====================================================================
   3. API KALIT VA MODEL
   ===================================================================== */
function getKey() {
  if (settings.apiKey) { return settings.apiKey; }
  var k = CFG.apiKey;
  if (k && k.indexOf('__') !== 0) { return k; }
  return '';
}
function customBase() {
  var b = settings.apiBase || (CFG.apiBase && CFG.apiBase.indexOf('__') !== 0 ? CFG.apiBase : '');
  return String(b || '').trim().replace(/\/+$/, '');
}
function apiRoot() { return customBase() || 'https://generativelanguage.googleapis.com'; }
function hasAccess() { return !!getKey() || !!customBase(); }
function getModel() {
  if (settings.fastMode) { return 'gemini-flash-lite-latest'; }
  return settings.model || settings.autoModel || CFG.model || 'gemini-flash-latest';
}
function saveHist() { LS.set('lumen_hist', hist.slice(-60)); }

/* =====================================================================
   4. ROBOT SVG
   ===================================================================== */
function robot(sz) {
  return '<svg class="robot" width="' + sz + '" height="' + Math.round(sz * 1.1) + '" viewBox="0 0 400 440">' +
    '<defs><linearGradient id="rb' + sz + '" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fff"/><stop offset="1" stop-color="#c9d4ff"/></linearGradient></defs>' +
    '<line x1="125" y1="84" x2="95" y2="24" stroke="#b8c4ff" stroke-width="8" stroke-linecap="round"/><circle cx="95" cy="24" r="13" fill="#2de2ff"/>' +
    '<line x1="275" y1="84" x2="305" y2="24" stroke="#b8c4ff" stroke-width="8" stroke-linecap="round"/><circle cx="305" cy="24" r="13" fill="#2de2ff"/>' +
    '<rect x="135" y="312" width="130" height="100" rx="44" fill="url(#rb' + sz + ')"/><circle cx="200" cy="360" r="12" fill="#2de2ff"/>' +
    '<circle cx="52" cy="205" r="30" fill="#e9eeff" stroke="#b3c0ff" stroke-width="5"/><circle cx="348" cy="205" r="30" fill="#e9eeff" stroke="#b3c0ff" stroke-width="5"/>' +
    '<rect x="60" y="70" width="280" height="250" rx="110" fill="url(#rb' + sz + ')"/>' +
    '<rect x="88" y="132" width="224" height="150" rx="62" fill="#0a1230" stroke="#27348a" stroke-width="5"/>' +
    '<path d="M92 118 L118 56 Q200 38 282 56 L308 118 Q200 134 92 118 Z" fill="#14142e"/>' +
    '<path d="M130 87 l9 9 l-9 9 l-9 -9z M165 87 l9 9 l-9 9 l-9 -9z M200 87 l9 9 l-9 9 l-9 -9z M235 87 l9 9 l-9 9 l-9 -9z M270 87 l9 9 l-9 9 l-9 -9z" fill="#fff"/>' +
    '<rect class="eye" x="130" y="172" width="44" height="58" rx="20" fill="#9ff3ff"/><rect class="eye" x="226" y="172" width="44" height="58" rx="20" fill="#9ff3ff"/>' +
    '<path d="M168 252 Q200 270 232 252" fill="none" stroke="#2de2ff" stroke-width="6" stroke-linecap="round"/></svg>';
}

/* =====================================================================
   5. ONBOARDING
   ===================================================================== */
function dots(i) {
  var s = '<div class="dots">';
  for (var k = 1; k < STEPS.length; k++) {
    s += '<div class="dot' + (k <= i ? ' on' : '') + '"></div>';
  }
  return s + '</div>';
}
function show(v) { view = v; render(); }
function nextStep() {
  var i = STEPS.indexOf(view) + 1;
  if (STEPS[i] === 'key' && hasAccess()) { i++; }
  if (i >= STEPS.length) { finish(); } else { show(STEPS[i]); }
}
function prevStep() {
  var i = STEPS.indexOf(view) - 1;
  if (i >= 0) { show(STEPS[i]); }
}
function bad(id) {
  var e = $(id);
  if (e) { e.classList.remove('bad'); void e.offsetWidth; e.classList.add('bad'); e.focus(); }
}
function backRow() { return '<button class="btn ghost" onclick="prevStep()">Orqaga</button>'; }

function render() {
  if (view === 'chat') { buildChat(); return; }
  if (view === 'home') { buildHome(); return; }
  if (view === 'voice') { buildVoice(); return; }
  if (view === 'sec') { buildSec(); return; }
  if (view === 'settings') { buildSettings(); return; }
  if (view === 'perms') { buildPerms(); return; }

  var i = STEPS.indexOf(view);
  var h = '';

  if (view === 'welcome') {
    h = '<div class="scr" style="align-items:center;text-align:center;justify-content:center">' + robot(185) +
      '<h1>Salom! Men <span style="color:var(--cy)">Lumen</span></h1>' +
      '<p class="sub">Shaxsiy AI yordamchingiz. ' + TRIAL_DAYS + ' kun bepul sinab ko‘rasiz, karta kerak emas.</p>' +
      '<div class="sp"></div><button class="btn" onclick="nextStep()">Boshlaymiz</button></div>';
  } else if (view === 'name') {
    h = '<div class="scr">' + dots(i) + '<h1>Ismingiz nima?</h1><p class="sub">Sizga ismingiz bilan murojaat qilaman.</p>' +
      '<input id="f_name" value="' + esc(draft.name) + '" placeholder="Masalan: Aziz" autocomplete="off">' +
      '<div class="sp"></div><button class="btn" onclick="saveName()">Davom etish</button>' + backRow() + '</div>';
  } else if (view === 'job') {
    var jc = '';
    JOBS.forEach(function (j, k) { jc += '<button class="chip" onclick="pickJob(' + k + ')">' + j + '</button>'; });
    h = '<div class="scr">' + dots(i) + '<h1>Qanday ish bilan shug‘ullanasiz?</h1><p class="sub">Kasbingiz — javoblarni sizga moslash uchun.</p>' +
      '<input id="f_job" value="' + esc(draft.job) + '" placeholder="Masalan: dasturchi, talaba..." autocomplete="off">' +
      '<div class="chips">' + jc + '</div><div class="sp"></div><button class="btn" onclick="saveJob()">Davom etish</button>' + backRow() + '</div>';
  } else if (view === 'needs') {
    var nc = '';
    NEEDS.forEach(function (n, k) {
      nc += '<button class="chip' + (draft.needs.indexOf(n) >= 0 ? ' on' : '') + '" onclick="toggleNeed(' + k + ')">' + n + '</button>';
    });
    h = '<div class="scr">' + dots(i) + '<h1>Sizga nima kerak?</h1><p class="sub">Bir nechtasini tanlashingiz mumkin.</p>' +
      '<div class="chips">' + nc + '</div>' +
      '<label class="l">YANA NIMA KERAK? (IXTIYORIY)</label><textarea id="f_extra" rows="3" placeholder="Masalan: ingliz tilini o‘rganmoqchiman">' + esc(draft.extra) + '</textarea>' +
      '<div class="sp"></div><button class="btn" onclick="saveNeeds()">Davom etish</button>' + backRow() + '</div>';
  } else if (view === 'style') {
    var tc = '';
    TONES.forEach(function (t, k) {
      tc += '<button class="chip' + (draft.tone === t ? ' on' : '') + '" onclick="pickTone(' + k + ')">' + t + '</button>';
    });
    h = '<div class="scr">' + dots(i) + '<h1>Qanday gaplashay?</h1><p class="sub">Uslubingizni tanlang.</p>' +
      '<div class="chips">' + tc + '</div>' +
      '<label class="l">ASOSIY MAQSADINGIZ (IXTIYORIY)</label><input id="f_goal" value="' + esc(draft.goal) + '" placeholder="Masalan: har kuni kitob o‘qish" autocomplete="off">' +
      '<label class="l">ERTALAB SOAT NECHADA TURASIZ?</label><input id="f_wake" type="time" value="' + esc(draft.wake) + '">' +
      '<div class="sp"></div><button class="btn" onclick="saveStyle()">Davom etish</button>' + backRow() + '</div>';
  } else if (view === 'key') {
    h = '<div class="scr">' + dots(i) + '<h1>Google AI kaliti</h1><p class="sub">Men Google Gemini bilan ishlayman. Bepul kalit olish ~1 daqiqa:</p>' +
      '<p class="mu" style="margin:0 0 14px;line-height:1.7">1) <a href="https://aistudio.google.com/app/apikey">aistudio.google.com/app/apikey</a> ni oching<br>2) Google hisobingiz bilan kiring<br>3) <b>Create API key</b> ni bosib, kalitni nusxalang<br>4) Quyiga joylang</p>' +
      '<input id="f_key" type="password" placeholder="AIza..." autocomplete="off"><button class="chip" data-a="pasteKey" style="margin-top:10px;align-self:flex-start">📋 Buferdan qo‘yish</button>' +
      '<div class="sp"></div><button class="btn" onclick="saveKey()">Saqlash va boshlash</button>' +
      '<button class="btn ghost" onclick="finish()">Keyinroq</button>' + backRow() + '</div>';
  }

  app.innerHTML = h;
}

function saveName() { var v = $('f_name').value.trim(); if (!v) { bad('f_name'); return; } draft.name = v; nextStep(); }
function pickJob(k) {
  if (JOBS[k] === 'Boshqa') { $('f_job').value = ''; $('f_job').focus(); return; }
  $('f_job').value = JOBS[k];
}
function saveJob() { var v = $('f_job').value.trim(); if (!v) { bad('f_job'); return; } draft.job = v; nextStep(); }
function toggleNeed(k) {
  draft.extra = $('f_extra').value;
  var n = NEEDS[k];
  var i = draft.needs.indexOf(n);
  if (i >= 0) { draft.needs.splice(i, 1); } else { draft.needs.push(n); }
  render();
}
function saveNeeds() {
  draft.extra = $('f_extra').value.trim();
  if (!draft.needs.length && !draft.extra) { draft.needs = ['Kun rejasi']; }
  nextStep();
}
function pickTone(k) {
  draft.goal = $('f_goal').value;
  draft.wake = $('f_wake').value || '07:00';
  draft.tone = TONES[k];
  render();
}
function saveStyle() {
  draft.goal = $('f_goal').value.trim();
  draft.wake = $('f_wake').value || '07:00';
  nextStep();
}
function saveKey() {
  var v = $('f_key').value.trim();
  if (!v) { bad('f_key'); return; }
  settings.apiKey = v;
  LS.set('lumen_settings', settings);
  finish();
}
function finish() {
  profile = JSON.parse(JSON.stringify(draft));
  LS.set('lumen_profile', profile);
  initSub();
  var g = 'Salom, ' + profile.name + '! 👋 Men Lumenman.\n\nSiz ' + profile.job.toLowerCase() + ' ekansiz. Men sizga ' +
    (profile.needs.length ? profile.needs.join(', ').toLowerCase() : 'turli masalalar') + ' bo‘yicha yordam beraman.';
  if (profile.goal) { g += '\n\nMaqsadingiz: ' + profile.goal + ' — buni birga amalga oshiramiz.'; }
  g += '\n\n' + TRIAL_DAYS + ' kunlik bepul sinov boshlandi. Bugun nimadan boshlaymiz?';
  hist = [{role: 'model', text: g}];
  saveHist();
  go('perms');
}

/* =====================================================================
   6. MARKDOWN
   ===================================================================== */
function inline(s) {
  return esc(s).replace(/\*\*(.+?)\*\*/g, '<b>$1</b>').replace(/`([^`]+)`/g, '<code>$1</code>');
}
function md(t) {
  var lines = String(t).split('\n');
  var out = '';
  var list = '';
  function close() { if (list) { out += '</' + list + '>'; list = ''; } }
  lines.forEach(function (ln) {
    var m1 = ln.match(/^\s*[-*•]\s+(.*)$/);
    var m2 = ln.match(/^\s*\d+[.)]\s+(.*)$/);
    var hm = ln.match(/^#{1,3}\s+(.*)$/);
    if (m1) {
      if (list !== 'ul') { close(); out += '<ul>'; list = 'ul'; }
      out += '<li>' + inline(m1[1]) + '</li>';
    } else if (m2) {
      if (list !== 'ol') { close(); out += '<ol>'; list = 'ol'; }
      out += '<li>' + inline(m2[1]) + '</li>';
    } else {
      close();
      if (hm) { out += '<p><b>' + inline(hm[1]) + '</b></p>'; }
      else if (ln.trim() !== '') { out += '<p>' + inline(ln) + '</p>'; }
    }
  });
  close();
  return out;
}

/* =====================================================================
   7. RUXSATLAR EKRANI
   ===================================================================== */
function buildPerms() {
  var nOk = NAT ? NAT.canPostNotifications() : false;
  var aOk = NAT ? NAT.canSchedule() : false;
  var sOk = NAT ? NAT.canReadSms() : false;
  var lOk = NAT ? NAT.notifListenerOn() : false;
  var hcSt = NAT && NAT.hcStatus ? NAT.hcStatus() : -1;
  var hcTxt = hcSt === 3 ? 'o‘rnatilgan' : (hcSt === 2 ? 'yangilash kerak' : 'o‘rnatilmagan');

  app.innerHTML = '<div class="scr"><h1>Ruxsatlar</h1>' +
    '<p class="sub">Ilova to‘liq ishlashi uchun quyidagilarni yoqing. Keyinroq Sozlamalardan ham yoqa olasiz.</p>' +

    '<div class="perm' + (nOk ? ' ok' : '') + '"><b>🔔 Bildirishnomalar ' + (nOk ? '✓' : '') + '</b>' +
    '<p>Dori va vazifa eslatmalari shu orqali chiqadi.</p>' +
    (nOk ? '' : '<button class="chip" data-a="pNotif">Yoqish</button>') + '</div>' +

    '<div class="perm' + (aOk ? ' ok' : '') + '"><b>⏰ Aniq vaqtli eslatma ' + (aOk ? '✓' : '') + '</b>' +
    '<p>Eslatma aynan belgilangan daqiqada chiqishi uchun.</p>' +
    (aOk ? '' : '<button class="chip" data-a="pAlarm">Yoqish</button>') + '</div>' +

    '<div class="perm' + (sOk ? ' ok' : '') + '"><b>💬 Bank SMS ' + (sOk ? '✓' : '') + '</b>' +
    '<p>Humo, Uzcard va bank SMS larini o‘qib, xarajatni o‘zi yozadi. SMS matni telefondan chiqmaydi.</p>' +
    (sOk ? '' : '<button class="chip" data-a="pSms">Yoqish</button>') + '</div>' +

    '<div class="perm' + (lOk ? ' ok' : '') + '"><b>📲 Click / Payme bildirishnomalari ' + (lOk ? '✓' : '') + '</b>' +
    '<p>Click va Payme to‘lovlarini avtomatik qayd etish uchun.</p>' +
    (lOk ? '' : '<button class="chip" data-a="pListener">Sozlamalarni ochish</button>') + '</div>' +

    '<div class="perm' + (hcSt === 3 ? ' ok' : '') + '"><b>⌚ Health Connect ' + (hcSt === 3 ? '✓' : '') + '</b>' +
    '<p>Soat va fitnes ilovalaridan qadam, puls, uyqu va vaznni oladi. Holati: ' + hcTxt + '.</p>' +
    '<button class="chip" data-a="hcOpen">' + (hcSt === 3 ? 'Ruxsat berish' : 'O‘rnatish') + '</button></div>' +

    '<p class="mu small">Barcha ma‘lumot faqat telefoningizda saqlanadi. SMS matni hech qayerga yuborilmaydi; faqat summa va do‘kon nomi ilova ichida ishlatiladi.</p>' +
    '<div class="sp"></div><button class="btn" data-a="permsDone">Davom etish</button></div>';
}

/* =====================================================================
   8. CHAT
   ===================================================================== */
function trialBanner() {
  if (isPaid()) {
    if (paidDaysLeft() <= 5) {
      return '<div class="banner pay">Obunangiz <b>' + paidDaysLeft() + ' kundan</b> keyin tugaydi.</div>';
    }
    return '';
  }
  var l = trialLeft();
  if (l <= 0) {
    return '<div class="banner" data-a="openPayNow">Sinov tugadi. Monitoring, ovoz va hisobotlar yopildi. <b>Obunani ochish →</b></div>';
  }
  if (l <= 3) {
    return '<div class="banner" data-a="openPayNow">Bepul sinovdan <b>' + l + ' kun</b> qoldi. <b>Obunani ochish →</b></div>';
  }
  return '';
}

function buildChat() {
  var q = '<button class="chip" onclick="quick(-1)">☀️ Ertalabki briefing</button>';
  (profile.needs || []).slice(0, 4).forEach(function (n, k) {
    q += '<button class="chip" onclick="quick(' + k + ')">' + n + '</button>';
  });
  app.innerHTML = '<div class="hdr"><button class="gear" onclick="go(\'home\')">‹</button>' + robot(40) +
    '<div class="t"><b>Agent Lumen</b><span>onlayn · Gemini</span></div>' +
    '<button class="gear" onclick="openSettings()">⚙</button></div>' +
    '<div id="banner"></div><div id="msgs"></div><div id="quick">' + q + '</div>' +
    '<div class="bar"><textarea id="inp" rows="1" placeholder="Xabar yozing..."></textarea>' +
    '<button class="send mic" id="dictBtn" data-a="dictate">🎙</button>' +
    '<button class="send" id="sendBtn" onclick="doSend()">➤</button></div>';

  var inp = $('inp');
  inp.addEventListener('keydown', function (e) {
    if (e.key === 'Enter' && !e.shiftKey) { e.preventDefault(); doSend(); }
  });
  inp.addEventListener('input', function () {
    inp.style.height = 'auto';
    inp.style.height = Math.min(120, inp.scrollHeight) + 'px';
  });
  updateMsgs();
}

function updateMsgs() {
  var b = $('banner');
  if (b) {
    b.innerHTML = (hasAccess() ? '' : '<div class="banner" onclick="openSettings()">⚠ Google API kaliti kiritilmagan. Bu yerni bosib kiriting.</div>') + trialBanner();
  }
  var h = '';
  hist.forEach(function (m, i) {
    var cls = m.role === 'user' ? 'u' : (m.err ? 'a err' : 'a');
    var tm = (i === hist.length - 1 && m.role === 'model' && !m.err && lastMs)
      ? '<div class="tms">⚡ ' + fmtMs(lastMs.first) + (lastMs.total - lastMs.first > 400 ? ' · to‘liq ' + fmtMs(lastMs.total) : '') + '</div>'
      : '';
    h += '<div class="m ' + cls + '">' + md(m.text) + tm + '</div>';
  });
  if (busy && !streaming) {
    h += '<div class="m a typing"><span></span><span></span><span></span></div>';
  }
  var box = $('msgs');
  if (!box) { return; }
  box.innerHTML = h;
  box.scrollTop = box.scrollHeight;
  var sb = $('sendBtn');
  if (sb) { sb.disabled = busy; }
}

function quick(k) {
  if (k < 0) {
    send('Menga bugungi kun uchun qisqa ertalabki briefing tayyorla: reja, 2 ta maslahat va bitta motivatsion gap.');
    return;
  }
  send(NEED_PROMPT[profile.needs[k]] || profile.needs[k]);
}
function doSend() {
  var inp = $('inp');
  var t = inp.value;
  inp.value = '';
  inp.style.height = 'auto';
  send(t);
}

/* =====================================================================
   9. GEMINI
   ===================================================================== */
function sysPrompt() {
  var p = profile;
  var d = new Date();
  var days = ['yakshanba', 'dushanba', 'seshanba', 'chorshanba', 'payshanba', 'juma', 'shanba'];
  function z(n) { return n < 10 ? '0' + n : '' + n; }
  var now = d.getFullYear() + '-' + z(d.getMonth() + 1) + '-' + z(d.getDate()) + ' ' +
    z(d.getHours()) + ':' + z(d.getMinutes()) + ' (' + days[d.getDay()] + ')';

  return 'Sen "Agent Lumen" — o‘zbek tilida gaplashadigan shaxsiy AI yordamchisan. ' +
    'Foydalanuvchi ismi: ' + p.name + '. Kasbi: ' + p.job + '. ' +
    'Yordam so‘ragan mavzular: ' + (p.needs.length ? p.needs.join(', ') : 'umumiy') + '. ' +
    (p.extra ? 'Qo‘shimcha ehtiyoji: ' + p.extra + '. ' : '') +
    (p.goal ? 'Asosiy maqsadi: ' + p.goal + '. ' : '') +
    'Ertalab soat ' + p.wake + ' da turadi. Uslub: ' + p.tone + '. ' +
    'Hozirgi sana va vaqt: ' + now + '. ' +
    'Qoidalar: o‘zbek tilida (lotin yozuvida) javob ber. Javoblar JUDA QISQA: odatda 1–3 jumla, faqat ro‘yxat yoki reja so‘ralganda ko‘proq. Ortiqcha kirish so‘zlarsiz. ' +
    'Sog‘liq, moliya va huquqda umumiy ma’lumot ber, mutaxassis o‘rnini bosmasligini qisqa eslat. Bilmagan narsangni to‘qima.' +
    '\n\nFoydalanuvchining ilovadagi joriy ma‘lumotlari:\n' + digest();
}

function chatContents() {
  var contents = hist.filter(function (m) { return !m.err; }).slice(-14).map(function (m) {
    return {role: m.role, parts: [{text: m.text}]};
  });
  while (contents.length && contents[0].role !== 'user') { contents.shift(); }
  return contents;
}

function httpErr(r, data) {
  var e = new Error((data && data.error && data.error.message) || ('HTTP ' + r.status));
  e.status = r.status;
  return e;
}

function callGemini(model, sys, contents, maxTok, onText, opts) {
  var stream = typeof onText === 'function';
  var url = apiRoot() + '/v1beta/models/' + encodeURIComponent(model) +
    (stream ? ':streamGenerateContent?alt=sse' : ':generateContent') +
    (getKey() ? (stream ? '&' : '?') + 'key=' + encodeURIComponent(getKey()) : '');

  var cfg = {temperature: 0.8, maxOutputTokens: maxTok || 1000};
  if (opts && opts.json) { cfg.responseMimeType = 'application/json'; cfg.temperature = 0.2; }

  var tm = settings.thinkMode || 0;
  if (tm === 0) { cfg.thinkingConfig = {thinkingBudget: 0}; }
  else if (tm === 1) { cfg.thinkingConfig = {thinkingLevel: 'low'}; }

  var body = {systemInstruction: {parts: [{text: sys}]}, contents: contents, generationConfig: cfg};

  return fetch(url, {
    method: 'POST',
    headers: {'Content-Type': 'application/json'},
    body: JSON.stringify(body)
  }).then(function (r) {
    if (!r.ok) {
      return r.json().catch(function () { return {}; }).then(function (data) { throw httpErr(r, data); });
    }
    if (!stream || !r.body || !r.body.getReader) {
      return r.json().then(function (data) {
        var c = data.candidates && data.candidates[0];
        var parts = c && c.content && c.content.parts;
        var t = parts ? parts.map(function (p) { return p.text || ''; }).join('') : '';
        if (!t) { throw new Error(data.promptFeedback && data.promptFeedback.blockReason ? 'blocked' : 'empty'); }
        if (stream) { onText(t); }
        return t;
      });
    }
    var reader = r.body.getReader();
    var dec = new TextDecoder();
    var buf = '';
    var full = '';
    var blocked = false;

    function handle(line) {
      line = line.trim();
      if (line.indexOf('data:') !== 0) { return; }
      var j = line.slice(5).trim();
      if (!j || j === '[DONE]') { return; }
      var d;
      try { d = JSON.parse(j); } catch (e) { return; }
      if (d.promptFeedback && d.promptFeedback.blockReason) { blocked = true; }
      var c = d.candidates && d.candidates[0];
      var parts = c && c.content && c.content.parts;
      if (parts) {
        var t = parts.map(function (p) { return p.text || ''; }).join('');
        if (t) { full += t; onText(full); }
      }
    }
    function pump() {
      return reader.read().then(function (x) {
        if (x.done) {
          if (buf) { handle(buf); }
          if (!full) { throw new Error(blocked ? 'blocked' : 'empty'); }
          return full;
        }
        buf += dec.decode(x.value, {stream: true});
        var idx;
        while ((idx = buf.indexOf('\n')) >= 0) {
          handle(buf.slice(0, idx));
          buf = buf.slice(idx + 1);
        }
        return pump();
      });
    }
    return pump();
  });
}

var RETRY_BASE = 800;
function modelVer(n) { var m = n.match(/gemini-(\d+(?:\.\d+)?)/); return m ? parseFloat(m[1]) : 0; }
function mOk(m) { return (m.supportedGenerationMethods || []).indexOf('generateContent') >= 0; }
function mName(m) { return String(m.name || '').replace('models/', ''); }

function pickModel(list) {
  var strict = list.filter(function (m) {
    var n = mName(m);
    return mOk(m) && /flash/.test(n) && !/lite|image|tts|live|audio|thinking|exp|preview|embedding|robotics|computer|learnlm|gemma|vision/.test(n);
  });
  var pool = strict.length ? strict : list.filter(function (m) {
    var n = mName(m);
    return mOk(m) && /flash/.test(n) && !/image|tts|live|audio|embedding|robotics|computer/.test(n);
  });
  pool.sort(function (a, b) { return modelVer(mName(b)) - modelVer(mName(a)); });
  return pool.length ? mName(pool[0]) : null;
}
function pickAlt(list, skip) {
  var pool = list.filter(function (m) {
    var n = mName(m);
    return mOk(m) && /flash/.test(n) && n !== skip && !/image|tts|live|audio|embedding|robotics|computer/.test(n);
  });
  pool.sort(function (a, b) { return modelVer(mName(b)) - modelVer(mName(a)); });
  return pool.length ? mName(pool[0]) : null;
}
function listModels() {
  return fetch(apiRoot() + '/v1beta/models?pageSize=200' + (getKey() ? '&key=' + encodeURIComponent(getKey()) : ''))
    .then(function (r) { return r.json(); })
    .then(function (d) { return d.models || []; });
}
function waitMs(ms) { return new Promise(function (r) { setTimeout(r, ms); }); }
function withRetry(fn, n) {
  return fn().catch(function (e) {
    if (n > 0 && e && (e.status === 503 || e.status === 500)) {
      return waitMs(RETRY_BASE * (3 - n)).then(function () { return withRetry(fn, n - 1); });
    }
    throw e;
  });
}
function askOnce(sys, contents, maxTok, onText, opts) {
  var first = getModel();
  return withRetry(function () { return callGemini(first, sys, contents, maxTok, onText, opts); }, 2).catch(function (e) {
    if (!e) { throw e; }
    if (e.status === 404) {
      return listModels().then(function (list) {
        var m = pickModel(list);
        if (!m || m === first) { throw e; }
        return withRetry(function () { return callGemini(m, sys, contents, maxTok, onText, opts); }, 2).then(function (t) {
          settings.autoModel = m;
          LS.set('lumen_settings', settings);
          return t;
        });
      });
    }
    if (e.status === 503 || e.status === 500) {
      return listModels().then(function (list) {
        var m = pickAlt(list, first);
        if (!m) { throw e; }
        return callGemini(m, sys, contents, maxTok, onText, opts);
      }, function () { throw e; });
    }
    throw e;
  });
}
function askGemini(sys, contents, maxTok, onText, opts) {
  return askOnce(sys, contents, maxTok, onText, opts).catch(function (e) {
    if (e && e.status === 400 && /think|budget/i.test(String(e.message)) && (settings.thinkMode || 0) < 2) {
      settings.thinkMode = (settings.thinkMode || 0) + 1;
      LS.set('lumen_settings', settings);
      return askGemini(sys, contents, maxTok, onText, opts);
    }
    throw e;
  });
}
function errMsg(e) {
  var m = String(e && e.message || '');
  if (e && e.name === 'TypeError') { return 'Internet bilan aloqa yo‘q. Ulanishni tekshirib, qayta urinib ko‘ring.'; }
  if (e && e.status === 400 && /API key/i.test(m)) { return 'API kaliti noto‘g‘ri. Sozlamalardan kalitni tekshiring.'; }
  if (e && e.status === 403) { return 'Kalitga ruxsat yo‘q. Gemini API yoqilganini tekshiring.'; }
  if (e && e.status === 404) { return 'Model topilmadi (' + getModel() + '). Sozlamalarda model nomini o‘zgartiring.'; }
  if (e && (e.status === 503 || e.status === 500)) { return 'Google serveri hozir band. Bir ozdan keyin qayta urinib ko‘ring.'; }
  if (e && e.status === 429) { return 'So‘rovlar limiti tugadi. Birozdan keyin urinib ko‘ring.'; }
  if (m === 'blocked') { return 'Bu so‘rovga javob berolmayman. Boshqacha so‘rab ko‘ring.'; }
  if (m === 'empty') { return 'Javob bo‘sh keldi. Qayta urinib ko‘ring.'; }
  return 'Xatolik: ' + m;
}

var streaming = false, lastMs = null;
function nowMs() { return (typeof performance !== 'undefined' && performance.now) ? performance.now() : Date.now(); }
function fmtMs(ms) { return ms < 950 ? Math.round(ms) + ' ms' : (ms / 1000).toFixed(1) + ' s'; }

function send(text) {
  text = (text || '').trim();
  if (!text || busy) { return; }
  hist.push({role: 'user', text: text});
  if (!hasAccess()) {
    hist.push({role: 'model', text: 'Google API kaliti kiritilmagan. Sozlamalar (⚙) bo‘limidan kalitni kiriting.', err: true});
    saveHist();
    updateMsgs();
    return;
  }
  busy = true;
  streaming = false;
  saveHist();
  updateMsgs();
  if (Bridge) { Bridge.stopSpeak(); }

  var msg = null, pend = false, t0 = nowMs(), tFirst = null;

  askGemini(sysPrompt(), chatContents(), 500, function (full) {
    if (tFirst === null) { tFirst = nowMs() - t0; }
    if (!msg) { msg = {role: 'model', text: full}; hist.push(msg); streaming = true; }
    else { msg.text = full; }
    if (!pend) {
      pend = true;
      requestAnimationFrame(function () { pend = false; updateMsgs(); });
    }
  }).then(function (t) {
    if (msg) { msg.text = t; } else { hist.push({role: 'model', text: t}); }
    lastMs = {first: tFirst, total: nowMs() - t0};
    if (settings.speakChat && Bridge && view === 'chat') {
      var sp = cleanSpeech(t);
      if (sp) { Bridge.speak(sp, voiceLang()); }
    }
  }, function (e) {
    var m = errMsg(e);
    if (msg && msg.text) { msg.text += '\n\n⚠ ' + m; }
    else { if (msg) { hist.pop(); } hist.push({role: 'model', text: m, err: true}); }
  }).then(function () {
    busy = false;
    streaming = false;
    saveHist();
    updateMsgs();
  });
}

/* =====================================================================
   10. SOZLAMALAR
   ===================================================================== */
function openSettings() {
  if (view === 'voice') { voiceCleanup(); }
  if (view !== 'settings') { prevView = view; }
  view = 'settings';
  buildSettings();
}
function buildSettings() {
  var tc = '';
  TONES.forEach(function (t, k) {
    tc += '<button class="chip' + (profile.tone === t ? ' on' : '') + '" onclick="setTone(' + k + ')">' + t + '</button>';
  });
  var subLine = isPaid()
    ? ('Obuna faol: ' + sub.plan + ', ' + paidDaysLeft() + ' kun qoldi')
    : (trialLeft() > 0 ? ('Bepul sinov: ' + trialLeft() + ' kun qoldi') : 'Sinov tugadi');

  app.innerHTML = '<div class="scr"><h1>Sozlamalar</h1>' +
    '<div class="perm"><b>💎 ' + subLine + '</b><p>Obuna monitoring, ovoz va hisobotlarni ochadi.</p>' +
    '<button class="chip" data-a="openPayNow">Obuna</button></div>' +

    '<label class="l">ISM</label><input id="s_name" value="' + esc(profile.name) + '">' +
    '<label class="l">KASB</label><input id="s_job" value="' + esc(profile.job) + '">' +
    '<label class="l">GAPLASHISH USLUBI</label><div class="chips">' + tc + '</div>' +

    '<label class="l">OVOZ TILI</label><div class="chips">' +
    VLANGS.map(function (v) {
      return '<button class="chip' + ((settings.voiceLang || 'uz-UZ') === v[0] ? ' on' : '') + '" data-a="setVl" data-id="' + v[0] + '">' + v[1] + '</button>';
    }).join('') + '</div>' +
    '<div class="chips"><button class="chip' + (settings.speakChat ? ' on' : '') + '" data-a="togSpeak">🔊 Chat javoblarini ovozda o‘qish</button></div>' +
    '<div class="chips"><button class="chip' + (settings.fastMode ? ' on' : '') + '" data-a="togFast">⚡ Tezkor rejim</button></div>' +

    '<label class="l">ESLATMALAR VA BANK</label>' +
    '<div class="chips"><button class="chip" data-a="goPerms">🔔 Ruxsatlarni boshqarish</button></div>' +
    '<div class="chips"><button class="chip' + (settings.autoBank !== false ? ' on' : '') + '" data-a="togBank">🏦 Bank xabarlarini avtomatik qayd etish</button></div>' +

    '<label class="l">GOOGLE (GEMINI) API KALITI</label>' +
    '<input id="s_key" type="password" value="' + esc(settings.apiKey) + '" placeholder="' +
    (CFG.apiKey && CFG.apiKey.indexOf('__') !== 0 ? 'Ilova ichidagi kalit ishlatilmoqda' : 'AIza...') + '">' +
    '<label class="l">MODEL</label><input id="s_model" value="' + esc(settings.model) + '" placeholder="' + esc(CFG.model || 'gemini-flash-latest') + '">' +
    '<label class="l">SERVER MANZILI (IXTIYORIY)</label><input id="s_base" value="' + esc(settings.apiBase || '') + '" placeholder="https://sizning-proxy.workers.dev">' +

    '<label class="l">ZAXIRA NUSXA</label>' +
    '<div class="chips"><button class="chip" data-a="backup">📤 Nusxa olish</button></div>' +
    '<textarea id="s_backup" rows="3" placeholder="Zaxirani tiklash uchun JSON ni shu yerga joylang"></textarea>' +
    '<button class="chip" data-a="restore" style="margin-top:10px">📥 Tiklash</button>' +

    '<p class="mu small">Ma‘lumotlaringiz faqat shu telefonda saqlanadi.</p>' +
    '<div class="sp"></div><button class="btn" onclick="saveSettings()">Saqlash</button>' +
    '<button class="btn ghost" data-a="seedDemo">Namuna ma‘lumotlar qo‘shish</button>' +
    '<button class="btn ghost" onclick="clearChat()">Suhbatni tozalash</button>' +
    '<button class="btn red" data-a="clearData">Bo‘limlardagi ma‘lumotlarni o‘chirish</button>' +
    '<button class="btn red" onclick="resetAll()">Profilni qayta to‘ldirish</button>' +
    '<button class="btn ghost" onclick="closeSettings()">Orqaga</button></div>';
}
function setTone(k) {
  profile.tone = TONES[k];
  readSettings();
  LS.set('lumen_profile', profile);
  buildSettings();
}
function readSettings() {
  if (!$('s_name')) { return; }
  profile.name = $('s_name').value.trim() || profile.name;
  profile.job = $('s_job').value.trim() || profile.job;
  settings.apiKey = $('s_key').value.trim();
  settings.model = $('s_model').value.trim();
  if ($('s_base')) { settings.apiBase = $('s_base').value.trim(); }
}
function saveSettings() {
  readSettings();
  LS.set('lumen_profile', profile);
  LS.set('lumen_settings', settings);
  closeSettings();
}
function closeSettings() { go(prevView || 'home'); }
function clearChat() {
  hist = [{role: 'model', text: 'Suhbat tozalandi. Yangidan boshlaymiz, ' + profile.name + '! Nima qilamiz?'}];
  saveHist();
  closeSettings();
}
function resetAll() {
  if (!confirm('Profil va suhbat o‘chiriladi. Davom etamizmi?')) { return; }
  LS.set('lumen_profile', null);
  LS.set('lumen_hist', []);
  profile = null;
  hist = [];
  draft = {name: '', job: '', needs: [], extra: '', tone: TONES[0], goal: '', wake: '07:00'};
  show('welcome');
}

/* =====================================================================
   11. MONITORING MA'LUMOTLARI
   ===================================================================== */
var DATA = LS.get('lumen_data', null) || {};
['fin', 'meds', 'health', 'tasks', 'goals', 'media', 'reports'].forEach(function (k) {
  if (!DATA[k]) { DATA[k] = []; }
});
if (!DATA.medlog) { DATA.medlog = {}; }
if (!DATA.hk) { DATA.hk = {}; }

var hkBusy = false, hkErr = '', hcNeedPerm = false;
var bankQueue = LS.get('lumen_bankq', []);
var sec = 'fin', finType = 'exp', finCat = 'Oziq-ovqat', hMetric = 'pulse', mediaKind = 'Kitob';
var repBusy = false, repShown = null, repErr = '';

var SECS = [
  {key: 'fin', title: 'Moliya', icon: '💰', color: '#2de2ff', sub: 'Daromad va xarajatlar'},
  {key: 'med', title: 'Dorilar', icon: '💊', color: '#ff6fd8', sub: 'Qabul qilish nazorati'},
  {key: 'hea', title: 'Sog‘liq', icon: '❤️', color: '#ff5a6e', sub: 'Puls, uyqu, qadam, vazn, suv'},
  {key: 'tsk', title: 'Kun rejasi', icon: '📅', color: '#8c6bff', sub: 'Bugungi vazifalar'},
  {key: 'gol', title: 'O‘sish', icon: '🌱', color: '#7dffb3', sub: 'Maqsadlar va taraqqiyot'},
  {key: 'cul', title: 'Madaniyat', icon: '📚', color: '#ffcf5a', sub: 'Kitob va kinolar'},
  {key: 'rep', title: 'Hisobotchi agent', icon: '📊', color: '#4d8dff', sub: 'AI hisobotlar'}
];
var EXP_CATS = ['Oziq-ovqat', 'Transport', 'Kommunal', 'Ko‘ngilochar', 'Sog‘liq', 'Kiyim', 'Boshqa'];
var INC_CATS = ['Maosh', 'Qo‘shimcha', 'Boshqa'];
var CAT_COL = {
  'Oziq-ovqat': '#2de2ff', 'Transport': '#8c6bff', 'Kommunal': '#4d8dff',
  'Ko‘ngilochar': '#ff6fd8', 'Sog‘liq': '#ff5a6e', 'Kiyim': '#ffcf5a',
  'Boshqa': '#9fb0ff', 'Maosh': '#7dffb3', 'Qo‘shimcha': '#7dffb3'
};
var HM = [
  {k: 'pulse', n: 'Puls', u: 'urish/daq', agg: 'last'},
  {k: 'sleep', n: 'Uyqu', u: 'soat', agg: 'last'},
  {k: 'steps', n: 'Qadamlar', u: '', agg: 'sum'},
  {k: 'weight', n: 'Vazn', u: 'kg', agg: 'last'},
  {k: 'water', n: 'Suv', u: 'stakan', agg: 'sum'}
];
var MEDIA_ST = ['Rejada', 'Jarayonda', 'Tugadi'];
var DAYS_S = ['Ya', 'Du', 'Se', 'Ch', 'Pa', 'Ju', 'Sh'];
var DAYS_F = ['Yakshanba', 'Dushanba', 'Seshanba', 'Chorshanba', 'Payshanba', 'Juma', 'Shanba'];
var REP = {
  daily: {t: 'Kunlik xulosa', p: 'Bugungi kun uchun qisqa xulosa tayyorla: nima bajarildi, nima qoldi, dorilar, bugungi xarajat va 3 ta aniq tavsiya.'},
  weekly: {t: 'Haftalik hisobot', p: 'Oxirgi 7 kun bo‘yicha hisobot: moliya, dorilar intizomi, sog‘liq, maqsadlar va vazifalar. Kuchli tomonlar, e’tibor talab qiladigan joylar va kelasi hafta uchun 3 ta reja.'},
  fin: {t: 'Moliya hisoboti', p: 'Moliya tahlili: daromad va xarajat, eng katta toifalar, balans va tejash uchun 3 ta amaliy maslahat.'},
  doc: {t: 'Shifokor uchun hisobot', p: 'Shifokorga ko‘rsatish uchun qisqa hisobot: puls, uyqu, qadamlar, vazn, suv va dori intizomi (7 kun). Tashxis qo‘yma va davolash tavsiya qilma.'}
};

function z2(n) { return n < 10 ? '0' + n : '' + n; }
function dkey(d) { d = d || new Date(); return d.getFullYear() + '-' + z2(d.getMonth() + 1) + '-' + z2(d.getDate()); }
function ago(n) { var d = new Date(); d.setDate(d.getDate() - n); return dkey(d); }
function saveData() { LS.set('lumen_data', DATA); syncReminders(); }
function uid() { return Date.now().toString(36) + Math.random().toString(36).slice(2, 6); }
function num(n) {
  var s = String(Math.round(n));
  var neg = s.charAt(0) === '-';
  if (neg) { s = s.slice(1); }
  var o = '';
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 === 0) { o += ' '; }
    o += s.charAt(i);
  }
  return (neg ? '-' : '') + o;
}
function money(n) { return num(n) + ' so‘m'; }
function nowHM() { var d = new Date(); return z2(d.getHours()) + ':' + z2(d.getMinutes()); }
function secInfo(k) { return SECS.filter(function (s) { return s.key === k; })[0]; }

/* =====================================================================
   12. ESLATMALARNI NATIVE'GA YUBORISH
   ===================================================================== */
function syncReminders() {
  if (!NAT || !NAT.syncReminders) { return; }
  var out = [];
  DATA.meds.forEach(function (m) {
    m.times.forEach(function (t) {
      var p = t.split(':');
      out.push({
        id: 'med_' + m.id + '_' + t.replace(':', ''),
        type: 'med',
        title: '💊 ' + m.name + (m.dose ? ' · ' + m.dose : ''),
        sub: t + (m.note ? ' · ' + m.note : ''),
        hour: parseInt(p[0], 10),
        min: parseInt(p[1], 10),
        slot: m.id + '|' + t
      });
    });
  });
  var td = dkey();
  DATA.tasks.forEach(function (x) {
    if (x.done || !x.time || x.d < td) { return; }
    var p = x.time.split(':');
    out.push({
      id: 'task_' + x.id,
      type: 'task',
      title: '📅 ' + x.title,
      sub: x.time,
      hour: parseInt(p[0], 10),
      min: parseInt(p[1], 10),
      date: x.d,
      slot: x.id
    });
  });
  try { NAT.syncReminders(JSON.stringify(out)); } catch (e) {}
}

/* =====================================================================
   13. BILDIRISHNOMA TUGMALARI VA BANK NAVBATI
   ===================================================================== */
function pullActions() {
  if (!NAT || !NAT.pullActions) { return false; }
  var raw;
  try { raw = NAT.pullActions(); } catch (e) { return false; }
  var arr;
  try { arr = JSON.parse(raw || '[]'); } catch (e) { return false; }
  if (!arr.length) { return false; }

  var changed = false;
  var td = dkey();
  arr.forEach(function (a) {
    if (a.type === 'DONE' && a.slot) {
      if (!DATA.medlog[td]) { DATA.medlog[td] = {}; }
      if (!DATA.medlog[td][a.slot]) { DATA.medlog[td][a.slot] = true; changed = true; }
    } else if (a.type === 'TASKDONE' && a.slot) {
      DATA.tasks.forEach(function (x) {
        if (x.id === a.slot && !x.done) { x.done = true; changed = true; }
      });
    }
  });
  if (changed) { LS.set('lumen_data', DATA); }
  return changed;
}

function pullBank() {
  if (!NAT || !NAT.pullBankEvents) { return false; }
  if (settings.autoBank === false) { return false; }
  var raw;
  try { raw = NAT.pullBankEvents(); } catch (e) { return false; }
  var arr;
  try { arr = JSON.parse(raw || '[]'); } catch (e) { return false; }
  if (!arr.length) { return false; }
  arr.forEach(function (b) { b.qid = uid(); bankQueue.push(b); });
  bankQueue = bankQueue.slice(-10);
  LS.set('lumen_bankq', bankQueue);
  return true;
}

function bankCards() {
  if (!bankQueue.length) { return ''; }
  return bankQueue.map(function (b) {
    var src = b.src === 'sms'
      ? ('SMS · ' + esc(b.from || ''))
      : (String(b.src).indexOf('click') >= 0 ? 'Click' : 'Payme');
    var cats = EXP_CATS.map(function (c) {
      return '<button class="chip' + (b.cat === c ? ' on' : '') + '" data-a="bankCat" data-id="' + b.qid + '" data-c="' + esc(c) + '">' + esc(c) + '</button>';
    }).join('');
    var desc = esc((b.merchant || '').slice(0, 60) || String(b.body || '').slice(0, 90));
    return '<div class="bankcard"><div class="bh">YANGI TO‘LOV · ' + src + '</div>' +
      '<div class="bm">−' + money(b.amount) + '</div>' +
      '<div class="bs">' + desc + '</div>' +
      '<div class="chips" style="margin:6px 0">' + cats + '</div>' +
      '<div class="row"><button class="chip on" data-a="bankOk" data-id="' + b.qid + '">✓ Qo‘shish</button>' +
      '<button class="chip" data-a="bankNo" data-id="' + b.qid + '">✕ Rad etish</button></div></div>';
  }).join('');
}

/* =====================================================================
   14. HISOB-KITOB FUNKSIYALARI
   ===================================================================== */
function finMonth() {
  var m = dkey().slice(0, 7);
  var inc = 0, exp = 0, cats = {};
  DATA.fin.forEach(function (f) {
    if (f.d.slice(0, 7) !== m) { return; }
    if (f.t === 'inc') { inc += f.amt; }
    else { exp += f.amt; cats[f.cat] = (cats[f.cat] || 0) + f.amt; }
  });
  return {inc: inc, exp: exp, bal: inc - exp, cats: cats};
}
function finToday() {
  var t = dkey(), s = 0;
  DATA.fin.forEach(function (f) { if (f.d === t && f.t === 'exp') { s += f.amt; } });
  return s;
}
function medSlots(dk) {
  var out = [];
  DATA.meds.forEach(function (m) {
    if (m.c && m.c > dk) { return; }
    m.times.forEach(function (t) { out.push({id: m.id + '|' + t, med: m, time: t}); });
  });
  out.sort(function (a, b) { return a.time < b.time ? -1 : (a.time > b.time ? 1 : 0); });
  return out;
}
function medTaken(dk, sid) { return !!(DATA.medlog[dk] && DATA.medlog[dk][sid]); }
function medToday() {
  var t = dkey();
  var sl = medSlots(t);
  var tk = sl.filter(function (s) { return medTaken(t, s.id); }).length;
  return {slots: sl, taken: tk, total: sl.length};
}
function medAdherence() {
  var tot = 0, tk = 0;
  for (var i = 0; i < 7; i++) {
    var dk = ago(i);
    medSlots(dk).forEach(function (s) { tot++; if (medTaken(dk, s.id)) { tk++; } });
  }
  return tot ? Math.round(tk * 100 / tot) : null;
}
function nextDose() {
  var mt = medToday();
  var now = nowHM();
  var pend = mt.slots.filter(function (s) { return !medTaken(dkey(), s.id); });
  if (!pend.length) { return null; }
  var up = pend.filter(function (s) { return s.time >= now; });
  return up.length ? up[0] : pend[0];
}
function hmInfo(k) { return HM.filter(function (h) { return h.k === k; })[0]; }
function hmDay(k, dk) {
  if (DATA.hk[dk] && DATA.hk[dk][k] !== undefined) { return DATA.hk[dk][k]; }
  var agg = hmInfo(k).agg;
  var items = DATA.health.filter(function (h) { return h.k === k && h.d === dk; });
  if (!items.length) { return null; }
  if (agg === 'sum') { return items.reduce(function (a, b) { return a + b.v; }, 0); }
  return items[items.length - 1].v;
}
function hmFromHk(k, dk) { return !!(DATA.hk[dk] && DATA.hk[dk][k] !== undefined); }
function hmLatest(k) {
  var hkDays = Object.keys(DATA.hk).filter(function (d) { return DATA.hk[d][k] !== undefined; }).sort();
  var hkLast = hkDays.length
    ? {d: hkDays[hkDays.length - 1], v: DATA.hk[hkDays[hkDays.length - 1]][k], src: 'hk'}
    : null;
  var man = null;
  for (var i = DATA.health.length - 1; i >= 0; i--) {
    if (DATA.health[i].k === k) { man = DATA.health[i]; break; }
  }
  if (hkLast && (!man || hkLast.d >= man.d)) { return hkLast; }
  return man;
}
function tasksToday() {
  var t = dkey();
  return DATA.tasks.filter(function (x) { return x.d === t; }).sort(function (a, b) {
    var A = a.time || '99:99', B = b.time || '99:99';
    return A < B ? -1 : (A > B ? 1 : 0);
  });
}
function todayStats() {
  var tk = tasksToday();
  var md2 = medToday();
  var total = tk.length + md2.total;
  var done = tk.filter(function (x) { return x.done; }).length + md2.taken;
  return {done: done, total: total, pct: total ? Math.round(done * 100 / total) : 0};
}
function goalsAvg() {
  if (!DATA.goals.length) { return null; }
  return Math.round(DATA.goals.reduce(function (a, g) { return a + g.pct; }, 0) / DATA.goals.length);
}
function dataEmpty() {
  return !DATA.fin.length && !DATA.meds.length && !DATA.health.length &&
    !DATA.tasks.length && !DATA.goals.length && !DATA.media.length;
}

function digest() {
  var L2 = [], t = dkey(), m = finMonth();
  L2.push('Sana: ' + t + ' (' + DAYS_F[new Date().getDay()] + ')');
  var cs = Object.keys(m.cats);
  L2.push('MOLIYA (bu oy): daromad ' + money(m.inc) + ', xarajat ' + money(m.exp) + ', balans ' + money(m.bal) +
    '. Bugungi xarajat: ' + money(finToday()) + '.' +
    (cs.length ? ' Toifalar: ' + cs.map(function (c) { return c + ' ' + money(m.cats[c]); }).join(', ') + '.' : ''));
  var sv = savingsInfo();
  if (sv) {
    L2.push('TEJASH TAHLILI: eng katta xarajat ' + sv.top + ' (' + sv.topPct + '%), oy oxiri prognozi ' + money(sv.forecast) +
      (sv.hasPrev ? ', o‘tgan oyning shu davriga nisbatan ' + (sv.delta > 0 ? '+' : '−') + money(Math.abs(sv.delta)) : '') +
      (sv.potential > 0 ? ', taxminiy tejash imkoniyati ' + money(sv.potential) : '') + '.');
  }
  var md2 = medToday(), ad = medAdherence();
  L2.push('DORILAR: ' + (DATA.meds.length
    ? DATA.meds.map(function (x) { return x.name + (x.dose ? ' ' + x.dose : '') + ' (' + x.times.join(', ') + ')'; }).join('; ')
    : 'kiritilmagan') + '. Bugun qabul qilingan: ' + md2.taken + '/' + md2.total +
    '. 7 kunlik intizom: ' + (ad === null ? 'ma’lumot yo‘q' : ad + '%') + '.');
  if (settings.hkSyncAt) {
    L2.push('SOAT/HEALTH CONNECT: oxirgi sinxronlash ' + new Date(settings.hkSyncAt).toLocaleString() + '.');
  }
  var hs = HM.map(function (h) {
    var l = hmLatest(h.k);
    var vals = [];
    for (var i = 0; i < 7; i++) {
      var v = hmDay(h.k, ago(i));
      if (v !== null) { vals.push(v); }
    }
    var avg = vals.length ? Math.round(vals.reduce(function (a, b) { return a + b; }, 0) / vals.length * 10) / 10 : null;
    return h.n + ': ' + (l ? l.v + ' ' + h.u + ' (' + l.d + ')' : 'yo‘q') + (avg !== null ? ', 7 kunlik o‘rtacha ' + avg : '');
  });
  L2.push('SOG‘LIQ: ' + hs.join('; ') + '.');
  var tk = tasksToday();
  L2.push('BUGUNGI VAZIFALAR: ' + (tk.length
    ? tk.map(function (x) { return (x.time ? x.time + ' ' : '') + x.title + (x.done ? ' [bajarildi]' : ' [qoldi]'); }).join('; ')
    : 'yo‘q') + '.');
  L2.push('MAQSADLAR: ' + (DATA.goals.length
    ? DATA.goals.map(function (g) { return g.title + ' ' + g.pct + '%'; }).join('; ')
    : 'yo‘q') + '.');
  L2.push('KITOB/KINO: ' + (DATA.media.length
    ? DATA.media.map(function (x) { return x.kind + ' «' + x.title + '» — ' + MEDIA_ST[x.st]; }).join('; ')
    : 'yo‘q') + '.');
  return L2.join('\n');
}

function go(v) {
  if (qaVoice) { qaVoice = false; if (Bridge) { Bridge.cancelListen(); } }
  if (view === 'voice' && v !== 'voice') { voiceCleanup(); }
  if (dictating) { dictating = false; if (Bridge) { Bridge.cancelListen(); } }
  view = v;
  render();
}

function secSummary(k) {
  if (k === 'fin') {
    var m = finMonth();
    return {main: money(m.bal), sub: 'Bugun: −' + num(finToday()) + ' so‘m'};
  }
  if (k === 'med') {
    var md2 = medToday(), nd = nextDose();
    return {
      main: md2.total ? md2.taken + '/' + md2.total + ' bugun' : 'Dori yo‘q',
      sub: nd ? 'Keyingi: ' + nd.time + ' ' + esc(nd.med.name) : (md2.total ? 'Hammasi qabul qilindi ✓' : 'Dori qo‘shing')
    };
  }
  if (k === 'hea') {
    var p = hmLatest('pulse'), sl = hmLatest('sleep');
    return {main: p ? 'Puls ' + p.v : 'Kiriting', sub: sl ? 'Uyqu ' + sl.v + ' soat' : 'Sog‘liq ko‘rsatkichlari'};
  }
  if (k === 'tsk') {
    var tk = tasksToday();
    var dn = tk.filter(function (x) { return x.done; }).length;
    var nx = tk.filter(function (x) { return !x.done; })[0];
    return {
      main: tk.length ? dn + '/' + tk.length + ' vazifa' : 'Reja yo‘q',
      sub: nx ? (nx.time ? nx.time + ' ' : '') + esc(nx.title) : (tk.length ? 'Hammasi bajarildi ✓' : 'Vazifa qo‘shing')
    };
  }
  if (k === 'gol') {
    var av = goalsAvg();
    return {main: av === null ? 'Maqsad yo‘q' : av + '% o‘rtacha', sub: DATA.goals.length + ' ta maqsad'};
  }
  if (k === 'cul') {
    var run = DATA.media.filter(function (x) { return x.st === 1; }).length;
    return {main: DATA.media.length + ' ta', sub: 'Jarayonda: ' + run};
  }
  var lr = DATA.reports[DATA.reports.length - 1];
  return {main: 'AI hisobot', sub: lr ? 'Oxirgi: ' + esc(lr.t) : 'Kunlik xulosa olish'};
}

/* =====================================================================
   15. BOSH EKRAN
   ===================================================================== */
function buildHome() {
  pullBank();
  pullActions();

  var st = todayStats();
  var d = new Date();
  var C0 = 2 * Math.PI * 44;
  var locked = !isActive();

  var cards = SECS.map(function (s) {
    var c = secSummary(s.key);
    var lk = (locked && s.key !== 'fin') ? ' 🔒' : '';
    return '<button class="sc' + (s.key === 'rep' ? ' wide' : '') + '" style="--ac:' + s.color + '" data-a="openSec" data-id="' + s.key + '">' +
      '<div class="ic">' + s.icon + '</div><div class="tt">' + s.title + lk + '</div>' +
      '<div class="mv">' + c.main + '</div><div class="sb">' + c.sub + '</div></button>';
  }).join('');

  app.innerHTML = '<div class="hdr">' + robot(40) +
    '<div class="t"><b>Salom, ' + esc(profile.name) + '</b><span class="nd">' +
    DAYS_F[d.getDay()] + ', ' + z2(d.getDate()) + '.' + z2(d.getMonth() + 1) + '.' + d.getFullYear() + '</span></div>' +
    '<button class="gear" data-a="goVoice">🎙</button><button class="gear" data-a="goChat">💬</button>' +
    '<button class="gear" onclick="openSettings()">⚙</button></div>' +

    '<div class="body">' + trialBanner() + bankCards() +
    '<div class="today"><svg width="100" height="100" viewBox="0 0 104 104" style="flex:none">' +
    '<circle cx="52" cy="52" r="44" fill="none" stroke="rgba(255,255,255,.12)" stroke-width="10"/>' +
    '<circle cx="52" cy="52" r="44" fill="none" stroke="#2de2ff" stroke-width="10" stroke-linecap="round" stroke-dasharray="' + C0 + '" stroke-dashoffset="' + (C0 * (1 - st.pct / 100)) + '" transform="rotate(-90 52 52)"/>' +
    '<text x="52" y="60" text-anchor="middle" font-size="24" font-weight="900" fill="#fff">' + st.pct + '%</text></svg>' +
    '<div><b>Bugungi bajarilish</b><p>' +
    (st.total ? st.done + ' / ' + st.total + ' ta (vazifa va dorilar)' : 'Hali vazifa yoki dori kiritilmagan') +
    '</p><div class="chips" style="margin:0"><button class="chip" data-a="goVoice">🎙 Gaplashish</button>' +
    '<button class="chip" data-a="askChat" data-p="Bugungi ma‘lumotlarimga qarab, bugun nimalarga e‘tibor berishim kerakligini qisqa ayt.">💬 Maslahat</button></div></div></div>' +

    qaBox() + '<div class="sgrid">' + cards + '</div>' +
    (dataEmpty() ? '<button class="btn ghost" data-a="seedDemo" style="margin-top:18px">Namuna ma‘lumotlar bilan to‘ldirish</button>' : '') +
    '</div>';
}

/* =====================================================================
   16. BO'LIMLAR
   ===================================================================== */
function buildSec() {
  var s = secInfo(sec);
  var fn = {fin: secFin, med: secMed, hea: secHea, tsk: secTsk, gol: secGol, cul: secCul, rep: secRep}[sec];
  app.innerHTML = '<div class="hdr"><button class="gear" onclick="go(\'home\')">‹</button>' +
    '<div class="t"><b>' + s.icon + ' ' + s.title + '</b><span class="nd">' + s.sub + '</span></div>' +
    '<button class="gear" data-a="goChat">💬</button></div>' +
    '<div class="body" id="body">' + fn() + '</div>';
}
function keepInputs(ids, fn) {
  var v = ids.map(function (i) { return $(i) ? $(i).value : ''; });
  fn();
  ids.forEach(function (i, k) { if ($(i)) { $(i).value = v[k]; } });
}
function chipRow(items, cur, act) {
  return items.map(function (c) {
    return '<button class="chip' + (cur === c ? ' on' : '') + '" data-a="' + act + '" data-id="' + esc(c) + '">' + esc(c) + '</button>';
  }).join('');
}
function aiBtn(label, prompt) {
  return '<button class="btn ghost" data-a="askChat" data-p="' + esc(prompt) + '">💬 ' + label + '</button>';
}

function secFin() {
  var m = finMonth();
  var cats = Object.keys(m.cats).sort(function (a, b) { return m.cats[b] - m.cats[a]; });
  var tot = m.exp || 1;
  var bars = cats.map(function (c) {
    var p = Math.round(m.cats[c] * 100 / tot);
    return '<div class="brow"><div class="bl"><span>' + esc(c) + '</span><b>' + money(m.cats[c]) + '</b></div>' +
      '<div class="bt"><div class="bf" style="width:' + p + '%;background:' + (CAT_COL[c] || '#9fb0ff') + '"></div></div></div>';
  }).join('') || '<p class="mu">Bu oy hali xarajat yo‘q.</p>';

  var cl = finType === 'exp' ? EXP_CATS : INC_CATS;
  if (cl.indexOf(finCat) < 0) { finCat = cl[0]; }

  var list = DATA.fin.slice(-15).reverse().map(function (f) {
    return '<div class="li"><div class="lm"><b>' + esc(f.cat) + (f.auto ? ' 🏦' : '') + '</b>' +
      '<span>' + esc(f.note || '') + (f.note ? ' · ' : '') + f.d.slice(5) + '</span></div>' +
      '<div class="la ' + (f.t === 'inc' ? 'pos' : 'neg') + '">' + (f.t === 'inc' ? '+' : '−') + num(f.amt) + '</div>' +
      '<button class="x" data-a="delFin" data-id="' + f.id + '">×</button></div>';
  }).join('');

  return bankCards() + qaBox() + savingsCard() +
    '<div class="kp3"><div class="kp"><span>DAROMAD</span><b class="pos">' + num(m.inc) + '</b></div>' +
    '<div class="kp"><span>XARAJAT</span><b class="neg">' + num(m.exp) + '</b></div>' +
    '<div class="kp"><span>BALANS</span><b>' + num(m.bal) + '</b></div></div>' +
    '<h3>Xarajat toifalari (bu oy)</h3>' + bars +
    '<h3>Yangi yozuv</h3><div class="seg">' +
    '<button class="chip' + (finType === 'exp' ? ' on' : '') + '" data-a="finType" data-id="exp">Xarajat</button>' +
    '<button class="chip' + (finType === 'inc' ? ' on' : '') + '" data-a="finType" data-id="inc">Daromad</button></div>' +
    '<div class="chips">' + chipRow(cl, finCat, 'finCat') + '</div>' +
    '<input id="f_amt" type="number" inputmode="decimal" placeholder="Summa (so‘m)"><div style="height:10px"></div>' +
    '<input id="f_note" placeholder="Izoh (ixtiyoriy)"><button class="btn sm" data-a="addFin">Qo‘shish</button>' +
    '<h3>So‘nggi yozuvlar</h3>' + (list || '<p class="mu">Yozuvlar yo‘q.</p>') +
    aiBtn('Lumendan moliyaviy maslahat', 'Moliya ma‘lumotlarimni tahlil qilib, tejash bo‘yicha 3 ta aniq maslahat ber.');
}

function secMed() {
  var md2 = medToday();
  var now = nowHM();
  var ad = medAdherence();
  var nd = nextDose();
  var td = dkey();
  var canNotif = NAT ? NAT.canPostNotifications() : false;
  var canAlarm = NAT ? NAT.canSchedule() : true;
  var warn = (!canNotif || !canAlarm)
    ? '<div class="banner" data-a="goPerms">⚠ Eslatmalar ishlashi uchun ruxsat kerak. <b>Yoqish →</b></div>'
    : '';

  var rows = md2.slots.map(function (s) {
    var tk = medTaken(td, s.id);
    var late = !tk && s.time < now;
    return '<div class="li' + (late ? ' late' : '') + '">' +
      '<button class="ck' + (tk ? ' on' : '') + '" data-a="togMed" data-id="' + esc(s.id) + '">' + (tk ? '✓' : '') + '</button>' +
      '<div class="lm"><b>' + esc(s.med.name) + (s.med.dose ? ' · ' + esc(s.med.dose) : '') + '</b>' +
      '<span>' + s.time + (late ? ' · kechikdi' : '') + (s.med.note ? ' · ' + esc(s.med.note) : '') + '</span></div></div>';
  }).join('') || '<p class="mu">Bugun uchun dori yo‘q. Quyida dori qo‘shing.</p>';

  var meds = DATA.meds.map(function (m) {
    return '<div class="li"><div class="lm"><b>' + esc(m.name) + (m.dose ? ' · ' + esc(m.dose) : '') + '</b>' +
      '<span>🔔 ' + m.times.join(', ') + '</span></div>' +
      '<button class="x" data-a="delMed" data-id="' + m.id + '">×</button></div>';
  }).join('');

  return warn +
    '<div class="kp3"><div class="kp"><span>BUGUN</span><b>' + md2.taken + '/' + md2.total + '</b></div>' +
    '<div class="kp"><span>7 KUN</span><b>' + (ad === null ? '—' : ad + '%') + '</b></div>' +
    '<div class="kp"><span>KEYINGI</span><b>' + (nd ? nd.time : '—') + '</b></div></div>' +
    '<h3>Bugungi dorilar</h3>' + rows +
    '<h3>Dori qo‘shish</h3>' +
    '<input id="m_name" placeholder="Dori nomi"><div style="height:10px"></div>' +
    '<input id="m_dose" placeholder="Dozasi (masalan: 500 mg)"><div style="height:10px"></div>' +
    '<input id="m_times" value="08:00, 20:00" placeholder="Vaqtlar: 08:00, 20:00"><div style="height:10px"></div>' +
    '<input id="m_note" placeholder="Izoh (ovqatdan keyin...)">' +
    '<button class="btn sm" data-a="addMed">Qo‘shish</button>' +
    (meds ? '<h3>Mening dorilarim</h3>' + meds : '') +
    '<p class="mu small">Har bir vaqt uchun bildirishnoma qo‘yiladi. Bildirishnomadagi «Ichdim» tugmasi ilovani ochmasdan belgilaydi. Dorilar bo‘yicha shifokor maslahatiga amal qiling.</p>';
}

function secHea() {
  var hm = hmInfo(hMetric);
  var chips = HM.map(function (h) {
    var l = hmLatest(h.k);
    return '<button class="chip' + (hMetric === h.k ? ' on' : '') + '" data-a="setHm" data-id="' + h.k + '">' + h.n + (l ? ' · ' + l.v : '') + '</button>';
  }).join('');

  var syncRow = '<div class="hksync"><button class="chip" data-a="hkSync"' + (hkBusy ? ' disabled' : '') + '>' +
    (hkBusy ? '⏳ Sinxronlanmoqda…' : '⌚ Soat / Health Connect') + '</button>' +
    (settings.hkSyncAt ? '<span class="mu small">oxirgi: ' + new Date(settings.hkSyncAt).toLocaleTimeString().slice(0, 5) + '</span>' : '') +
    '</div>' +
    (hkErr ? '<p class="mu small" style="color:#ff8a8e">' + esc(hkErr) + '</p>' : '') +
    (hcNeedPerm ? '<button class="chip" data-a="hcOpen">🔓 Health Connect ruxsatini berish</button>' : '');

  var days = [], vals = [], srcs = [];
  for (var i = 6; i >= 0; i--) {
    var d = new Date();
    d.setDate(d.getDate() - i);
    days.push(DAYS_S[d.getDay()]);
    vals.push(hmDay(hMetric, dkey(d)));
    srcs.push(hmFromHk(hMetric, dkey(d)));
  }
  var mx = Math.max.apply(null, vals.map(function (v) { return v || 0; }).concat([1]));
  var bars = vals.map(function (v, k) {
    return '<div class="cb"><div class="cv">' + (v === null ? '' : v) + '</div>' +
      '<div class="cf' + (srcs[k] ? ' hk' : '') + '" style="height:' + (v === null ? 2 : Math.max(4, Math.round(v * 100 / mx))) + 'px"></div>' +
      '<div class="cd">' + days[k] + '</div></div>';
  }).join('');

  var last = hmLatest(hMetric);
  return syncRow + '<div class="chips">' + chips + '</div>' +
    '<h3>' + hm.n + ' — oxirgi 7 kun</h3><div class="chart">' + bars + '</div>' +
    '<p class="mu">' + (last
      ? 'Oxirgi: <b>' + last.v + ' ' + hm.u + '</b> (' + last.d.slice(5) + (last.src === 'hk' ? ' · ⌚ soatdan' : ' · qo‘lda') + ')'
      : 'Hali qiymat kiritilmagan.') + '</p>' +
    '<p class="mu small">Yashil ustunlar: soat / Health Connect dan kelgan kunlar.</p>' +
    '<h3>Qiymat kiritish</h3>' +
    '<input id="h_val" type="number" inputmode="decimal" step="any" placeholder="' + hm.n + (hm.u ? ' (' + hm.u + ')' : '') + '">' +
    '<button class="btn sm" data-a="addHealth">Saqlash</button>' +
    (hMetric === 'water' ? '<button class="btn ghost" data-a="waterPlus">+ 1 stakan suv</button>' : '') +
    aiBtn('Lumendan sog‘liq maslahati', 'Sog‘liq ko‘rsatkichlarimni (puls, uyqu, qadam, vazn, suv) tahlil qilib, qisqa maslahat ber.') +
    '<p class="mu small">Bu ma‘lumotlar tibbiy tashxis emas. Xavotir bo‘lsa, shifokorga murojaat qiling.</p>';
}

function secTsk() {
  var tk = tasksToday();
  var dn = tk.filter(function (x) { return x.done; }).length;
  var p = tk.length ? Math.round(dn * 100 / tk.length) : 0;
  var rows = tk.map(function (x) {
    return '<div class="li"><button class="ck' + (x.done ? ' on' : '') + '" data-a="togTask" data-id="' + x.id + '">' + (x.done ? '✓' : '') + '</button>' +
      '<div class="lm"><b style="' + (x.done ? 'text-decoration:line-through;opacity:.6' : '') + '">' + esc(x.title) + '</b>' +
      '<span>' + (x.time ? '🔔 ' + x.time : 'vaqtsiz') + '</span></div>' +
      '<button class="x" data-a="delTask" data-id="' + x.id + '">×</button></div>';
  }).join('') || '<p class="mu">Bugun uchun vazifa yo‘q.</p>';

  return '<div class="today" style="display:block"><b>' + dn + ' / ' + tk.length + ' bajarildi</b>' +
    '<div class="pb"><div style="width:' + p + '%"></div></div></div>' +
    '<h3>Bugungi vazifalar</h3>' + rows + taskUpcoming() +
    '<h3>Vazifa qo‘shish</h3><input id="t_title" placeholder="Nima qilish kerak?"><div style="height:10px"></div>' +
    '<input id="t_time" type="time"><button class="btn sm" data-a="addTask">Qo‘shish</button>' +
    '<p class="mu small">Vaqt kiritilsa, o‘sha vaqtda bildirishnoma chiqadi.</p>' +
    aiBtn('Lumendan kun rejasi', 'Bugungi vazifalarimni hisobga olib, kunim uchun soatma-soat reja tuz.');
}

function secGol() {
  var rows = DATA.goals.map(function (g) {
    return '<div class="li" style="display:block"><div style="display:flex;align-items:center;gap:10px">' +
      '<div class="lm"><b>' + (g.pct >= 100 ? '✓ ' : '') + esc(g.title) + '</b><span>' + g.pct + '%</span></div>' +
      '<div class="step"><button data-a="goalStep" data-id="' + g.id + '" data-d="-10">−10</button>' +
      '<button data-a="goalStep" data-id="' + g.id + '" data-d="10">+10</button></div>' +
      '<button class="x" data-a="delGoal" data-id="' + g.id + '">×</button></div>' +
      '<div class="pb"><div style="width:' + g.pct + '%"></div></div></div>';
  }).join('') || '<p class="mu">Hali maqsad yo‘q.</p>';

  return '<h3>Maqsadlarim</h3>' + rows +
    '<h3>Yangi maqsad</h3><input id="g_title" placeholder="Masalan: ingliz tilini o‘rganish">' +
    '<button class="btn sm" data-a="addGoal">Qo‘shish</button>' +
    aiBtn('Maqsadlar bo‘yicha maslahat', 'Maqsadlarimga erishish uchun har biriga bitta aniq keyingi qadam taklif qil.');
}

function secCul() {
  var rows = DATA.media.map(function (x) {
    return '<div class="li"><div class="lm"><b>' + (x.kind === 'Kitob' ? '📖 ' : '🎬 ') + esc(x.title) + '</b><span>' + x.kind + '</span></div>' +
      '<button class="st s' + x.st + '" data-a="cycleMedia" data-id="' + x.id + '">' + MEDIA_ST[x.st] + '</button>' +
      '<button class="x" data-a="delMedia" data-id="' + x.id + '">×</button></div>';
  }).join('') || '<p class="mu">Ro‘yxat bo‘sh.</p>';

  return '<h3>Ro‘yxatim</h3>' + rows +
    '<h3>Qo‘shish</h3><div class="seg">' + chipRow(['Kitob', 'Kino'], mediaKind, 'setKind') + '</div>' +
    '<div style="height:10px"></div><input id="c_title" placeholder="Nomi">' +
    '<button class="btn sm" data-a="addMedia">Qo‘shish</button>' +
    aiBtn('Lumendan tavsiya', 'Qiziqishlarimga qarab, bitta kitob va bitta kino tavsiya qil, nima uchun ekanini qisqa yoz.');
}

function secRep() {
  var btns = [['daily', '☀️ Kunlik xulosa'], ['weekly', '🗓 Haftalik hisobot'], ['fin', '💰 Moliya hisoboti'], ['doc', '🩺 Shifokor uchun']]
    .map(function (b) {
      return '<button class="chip" data-a="report" data-id="' + b[0] + '"' + (repBusy ? ' disabled' : '') + '>' + b[1] + '</button>';
    }).join('');

  var cur = repShown !== null ? DATA.reports[repShown] : null;
  var body = '';
  if (repBusy) {
    body = '<div class="rep"><div class="m a typing"><span></span><span></span><span></span></div></div>';
  } else if (repErr) {
    body = '<div class="rep"><div class="m a err">' + esc(repErr) + '</div></div>';
  } else if (cur) {
    body = '<div class="rep"><b>' + esc(cur.t) + '</b><div class="mu small">' + new Date(cur.ts).toLocaleString() + '</div>' +
      '<div class="m" style="max-width:100%;background:none;padding:0;margin:10px 0 0">' + md(cur.text) + '</div>' +
      '<div class="chips"><button class="chip" data-a="copyRep">📋 Nusxa olish</button>' +
      '<button class="chip" data-a="shareRep">↗ Ulashish</button></div></div>';
  } else {
    body = '<p class="mu">Hisobot turini tanlang. Hisobotchi agent barcha bo‘limlar ma‘lumotlarini yig‘ib tayyorlaydi.</p>';
  }

  var past = DATA.reports.map(function (r, i) {
    return '<div class="li" data-a="viewRep" data-id="' + i + '"><div class="lm"><b>' + esc(r.t) + '</b>' +
      '<span>' + new Date(r.ts).toLocaleString() + '</span></div></div>';
  }).reverse().join('');

  return '<h3>Hisobot turi</h3><div class="chips">' + btns + '</div>' + body +
    '<details class="dg"><summary>Hisobot uchun yig‘ilgan ma‘lumotlar</summary><pre>' + esc(digest()) + '</pre></details>' +
    (past ? '<h3>Oldingi hisobotlar</h3>' + past : '');
}

function repSys() {
  return 'Sen "Hisobotchi agent" — Agent Lumen tizimidagi hisobot tayyorlovchi agentsan. Foydalanuvchi: ' + profile.name + ' (' + profile.job + '). ' +
    'Faqat berilgan ma‘lumotlarga tayanib, o‘zbek tilida (lotin yozuvida) aniq hisobot yoz. ' +
    'Ma‘lumot yo‘q bo‘lsa, "ma‘lumot kiritilmagan" deb ayt, hech narsani to‘qima. ' +
    'Tibbiy tashxis qo‘yma va moliyaviy kafolat berma. Uslub: ' + profile.tone + '.';
}

/* =====================================================================
   17. TUGMALAR (ACTIONS)
   ===================================================================== */
function refreshView() {
  if (view === 'home') { buildHome(); }
  else if (view === 'sec') { buildSec(); }
  else if (view === 'perms') { buildPerms(); }
  else if (view === 'settings') { buildSettings(); }
}

var ACTIONS = {
  goChat: function () { go('chat'); },
  goPerms: function () { prevView = view === 'perms' ? 'home' : view; go('perms'); },
  permsDone: function () { syncReminders(); go('home'); },
  pNotif: function () { if (NAT && NAT.requestNotifications) { NAT.requestNotifications(); } },
  pAlarm: function () { if (NAT && NAT.requestScheduleExact) { NAT.requestScheduleExact(); } },
  pSms: function () { if (NAT && NAT.requestSms) { NAT.requestSms(); } },
  pListener: function () { if (NAT && NAT.openNotifListenerSettings) { NAT.openNotifListenerSettings(); } },
  hcOpen: function () { if (NAT && NAT.hcRequest) { NAT.hcRequest(); } else { alert('Bu qurilmada Health Connect mavjud emas.'); } },

  openPayNow: function () { openPaywall('monitor'); },
  payMonth: function () { openPayLink(1); },
  payYear: function () { openPayLink(12); },
  closePay: function () { closeModal(); },
  haveCode: function () {
    var c = prompt('Promo-kodni kiriting:');
    if (!c) { return; }
    c = String(c).trim().toUpperCase();
    if (c === 'LUMEN30') { grantSub(1); }
    else if (c === 'LUMEN365') { grantSub(12); }
    else { alert('Kod noto‘g‘ri.'); }
  },

  openSec: function (k) {
    if (k !== 'fin' && !isActive()) { openPaywall(k === 'rep' ? 'report' : 'monitor'); return; }
    sec = k;
    go('sec');
  },
  askChat: function (id, el) {
    var p = el.getAttribute('data-p');
    view = 'chat';
    buildChat();
    send(p);
  },

  finType: function (t) {
    keepInputs(['f_amt', 'f_note'], function () {
      finType = t;
      finCat = (t === 'exp' ? EXP_CATS : INC_CATS)[0];
      buildSec();
    });
  },
  finCat: function (c) { keepInputs(['f_amt', 'f_note'], function () { finCat = c; buildSec(); }); },
  addFin: function () {
    var a = parseFloat($('f_amt').value);
    if (!(a > 0)) { bad('f_amt'); return; }
    DATA.fin.push({id: uid(), t: finType, amt: a, cat: finCat, note: $('f_note').value.trim(), d: dkey()});
    saveData();
    buildSec();
  },
  delFin: function (id) {
    DATA.fin = DATA.fin.filter(function (f) { return f.id !== id; });
    saveData();
    buildSec();
  },

  bankCat: function (qid, el) {
    var c = el.getAttribute('data-c');
    bankQueue.forEach(function (b) { if (b.qid === qid) { b.cat = c; } });
    LS.set('lumen_bankq', bankQueue);
    refreshView();
  },
  bankOk: function (qid) {
    var b = bankQueue.filter(function (x) { return x.qid === qid; })[0];
    if (!b) { return; }
    var cat = EXP_CATS.indexOf(b.cat) >= 0 ? b.cat : 'Boshqa';
    DATA.fin.push({id: uid(), t: 'exp', amt: Math.round(b.amount), cat: cat, note: String(b.merchant || '').slice(0, 60), d: dkey(), auto: true});
    bankQueue = bankQueue.filter(function (x) { return x.qid !== qid; });
    LS.set('lumen_bankq', bankQueue);
    saveData();
    refreshView();
  },
  bankNo: function (qid) {
    bankQueue = bankQueue.filter(function (x) { return x.qid !== qid; });
    LS.set('lumen_bankq', bankQueue);
    refreshView();
  },
  togBank: function () {
    readSettings();
    settings.autoBank = settings.autoBank === false;
    LS.set('lumen_settings', settings);
    buildSettings();
  },

  togMed: function (sid) {
    var t = dkey();
    if (!DATA.medlog[t]) { DATA.medlog[t] = {}; }
    if (DATA.medlog[t][sid]) { delete DATA.medlog[t][sid]; } else { DATA.medlog[t][sid] = true; }
    saveData();
    buildSec();
  },
  addMed: function () {
    var name = $('m_name').value.trim();
    if (!name) { bad('m_name'); return; }
    var ts = ($('m_times').value.match(/\d{1,2}:\d{2}/g) || ['08:00']).map(function (t) {
      var p = t.split(':');
      return z2(parseInt(p[0], 10)) + ':' + p[1];
    });
    ts = ts.filter(function (t, i) { return ts.indexOf(t) === i; }).sort();
    DATA.meds.push({id: uid(), name: name, dose: $('m_dose').value.trim(), times: ts, note: $('m_note').value.trim(), c: dkey()});
    saveData();
    buildSec();
  },
  delMed: function (id) {
    DATA.meds = DATA.meds.filter(function (m) { return m.id !== id; });
    saveData();
    buildSec();
  },

  setHm: function (k) { hMetric = k; buildSec(); },
  addHealth: function () {
    var v = parseFloat($('h_val').value);
    if (isNaN(v)) { bad('h_val'); return; }
    DATA.health.push({id: uid(), k: hMetric, v: v, d: dkey()});
    saveData();
    buildSec();
  },
  waterPlus: function () {
    DATA.health.push({id: uid(), k: 'water', v: 1, d: dkey()});
    saveData();
    buildSec();
  },

  addTask: function () {
    var t = $('t_title').value.trim();
    if (!t) { bad('t_title'); return; }
    DATA.tasks.push({id: uid(), title: t, time: $('t_time').value, done: false, d: dkey()});
    saveData();
    buildSec();
  },
  togTask: function (id) {
    DATA.tasks.forEach(function (x) { if (x.id === id) { x.done = !x.done; } });
    saveData();
    buildSec();
  },
  delTask: function (id) {
    DATA.tasks = DATA.tasks.filter(function (x) { return x.id !== id; });
    saveData();
    buildSec();
  },

  addGoal: function () {
    var t = $('g_title').value.trim();
    if (!t) { bad('g_title'); return; }
    DATA.goals.push({id: uid(), title: t, pct: 0});
    saveData();
    buildSec();
  },
  goalStep: function (id, el) {
    var dl = parseInt(el.getAttribute('data-d'), 10);
    DATA.goals.forEach(function (g) { if (g.id === id) { g.pct = Math.max(0, Math.min(100, g.pct + dl)); } });
    saveData();
    buildSec();
  },
  delGoal: function (id) {
    DATA.goals = DATA.goals.filter(function (g) { return g.id !== id; });
    saveData();
    buildSec();
  },

  setKind: function (k) { keepInputs(['c_title'], function () { mediaKind = k; buildSec(); }); },
  addMedia: function () {
    var t = $('c_title').value.trim();
    if (!t) { bad('c_title'); return; }
    DATA.media.push({id: uid(), kind: mediaKind, title: t, st: 0});
    saveData();
    buildSec();
  },
  cycleMedia: function (id) {
    DATA.media.forEach(function (x) { if (x.id === id) { x.st = (x.st + 1) % 3; } });
    saveData();
    buildSec();
  },
  delMedia: function (id) {
    DATA.media = DATA.media.filter(function (x) { return x.id !== id; });
    saveData();
    buildSec();
  },

  report: function (k) {
    if (repBusy) { return; }
    if (!isActive()) { openPaywall('report'); return; }
    repErr = '';
    repShown = null;
    if (!hasAccess()) {
      repErr = 'Google API kaliti kiritilmagan. Sozlamalar (⚙) bo‘limidan kalitni kiriting.';
      buildSec();
      return;
    }
    repBusy = true;
    buildSec();
    var r = REP[k];
    var contents = [{role: 'user', parts: [{text: r.p + '\n\nMa‘lumotlar:\n' + digest()}]}];
    askGemini(repSys(), contents, 2000).then(function (text) {
      DATA.reports.push({id: uid(), k: k, t: r.t, ts: Date.now(), text: text});
      DATA.reports = DATA.reports.slice(-10);
      saveData();
      repShown = DATA.reports.length - 1;
    }, function (e) {
      repErr = errMsg(e);
    }).then(function () {
      repBusy = false;
      if (view === 'sec' && sec === 'rep') { buildSec(); }
    });
  },
  viewRep: function (i) { repErr = ''; repShown = parseInt(i, 10); buildSec(); },
  copyRep: function () {
    var r = DATA.reports[repShown];
    if (!r) { return; }
    if (navigator.clipboard && navigator.clipboard.writeText) {
      navigator.clipboard.writeText(r.text).then(function () { alert('Nusxa olindi'); }, function () { fallbackCopy(r.text); });
    } else {
      fallbackCopy(r.text);
    }
  },
  shareRep: function () {
    var r = DATA.reports[repShown];
    if (!r) { return; }
    if (navigator.share) { navigator.share({title: r.t, text: r.text}).catch(function () {}); }
    else { fallbackCopy(r.text); }
  },

  seedDemo: function () { seedDemo(); go('home'); },
  clearData: function () {
    if (!confirm('Barcha bo‘limlardagi ma‘lumotlar o‘chiriladi. Davom etamizmi?')) { return; }
    DATA = {fin: [], meds: [], medlog: {}, health: [], tasks: [], goals: [], media: [], reports: [], hk: {}};
    saveData();
    go('home');
  }
};

function fallbackCopy(text) {
  try {
    var ta = document.createElement('textarea');
    ta.value = text;
    document.body.appendChild(ta);
    ta.select();
    document.execCommand('copy');
    document.body.removeChild(ta);
    alert('Nusxa olindi');
  } catch (e) {
    alert('Nusxa olib bo‘lmadi');
  }
}

document.addEventListener('click', function (e) {
  var el = e.target && e.target.closest ? e.target.closest('[data-a]') : null;
  if (!el) { return; }
  var fn = ACTIONS[el.getAttribute('data-a')];
  if (fn) { fn(el.getAttribute('data-id'), el); }
});

/* =====================================================================
   18. NAMUNA MA'LUMOTLAR
   ===================================================================== */
function seedDemo() {
  var fin = [
    ['exp', 45000, 'Oziq-ovqat', 'Bozor', 0],
    ['exp', 24500, 'Transport', 'Taksi', 0],
    ['exp', 150000, 'Kommunal', 'Gaz', 1],
    ['exp', 85000, 'Ko‘ngilochar', 'Kino va kafe', 2],
    ['exp', 120000, 'Oziq-ovqat', 'Supermarket', 3],
    ['exp', 60000, 'Sog‘liq', 'Dorixona', 4],
    ['inc', 4500000, 'Maosh', 'Oylik', 5],
    ['inc', 300000, 'Qo‘shimcha', 'Loyiha', 2]
  ];
  fin.forEach(function (f) {
    DATA.fin.push({id: uid(), t: f[0], amt: f[1], cat: f[2], note: f[3], d: ago(f[4])});
  });

  var m1 = {id: uid(), name: 'Vitamin D3', dose: '1 tabletka', times: ['08:00'], note: 'ovqatdan keyin', c: ago(6)};
  var m2 = {id: uid(), name: 'Omega-3', dose: '1 kapsula', times: ['08:00', '20:00'], note: '', c: ago(6)};
  DATA.meds.push(m1, m2);

  for (var i = 1; i <= 6; i++) {
    var dk = ago(i);
    DATA.medlog[dk] = {};
    DATA.medlog[dk][m1.id + '|08:00'] = true;
    DATA.medlog[dk][m2.id + '|08:00'] = true;
    if (i % 3 !== 0) { DATA.medlog[dk][m2.id + '|20:00'] = true; }
  }
  var td = dkey();
  DATA.medlog[td] = DATA.medlog[td] || {};
  DATA.medlog[td][m1.id + '|08:00'] = true;

  for (var j = 6; j >= 0; j--) {
    var d = ago(j);
    DATA.health.push(
      {id: uid(), k: 'pulse', v: 60 + ((j * 7) % 14), d: d},
      {id: uid(), k: 'sleep', v: 6 + ((j * 3) % 5) / 2, d: d},
      {id: uid(), k: 'steps', v: 4000 + ((j * 1700) % 6000), d: d},
      {id: uid(), k: 'water', v: 3 + (j % 4), d: d}
    );
    if (j % 3 === 0) { DATA.health.push({id: uid(), k: 'weight', v: 77.5 - j * 0.1, d: d}); }
  }

  DATA.tasks.push(
    {id: uid(), title: 'Ertalabki mashq', time: '07:30', done: true, d: td},
    {id: uid(), title: 'Loyiha bo‘yicha uchrashuv', time: '15:00', done: false, d: td},
    {id: uid(), title: 'Kitob o‘qish (30 daqiqa)', time: '21:00', done: false, d: td}
  );
  DATA.goals.push(
    {id: uid(), title: 'Ingliz tilini o‘rganish', pct: 40},
    {id: uid(), title: 'Har kuni 8000 qadam', pct: 65},
    {id: uid(), title: 'Jamg‘arma: 5 mln so‘m', pct: 30}
  );
  DATA.media.push(
    {id: uid(), kind: 'Kitob', title: 'Atomic Habits', st: 1},
    {id: uid(), kind: 'Kino', title: 'Interstellar', st: 0},
    {id: uid(), kind: 'Kitob', title: 'O‘tkan kunlar', st: 2}
  );
  saveData();
}

/* =====================================================================
   19. BRAUZER OVOZ ZAXIRASI (iPhone / Safari / test)
   ===================================================================== */
(function () {
  if (window.LumenVoice) { return; }
  var SR = window.SpeechRecognition || window.webkitSpeechRecognition;
  var SS = window.speechSynthesis;
  if (!SR && !SS) { return; }

  var rec = null, gotFinal = false, errored = false, pending = 0, finalized = true;
  var started1 = false, gen = 0, cur = {lang: 'uz-UZ', voice: null}, unlocked = false;

  function emit(e) { if (window.onVoice) { window.onVoice(e); } }
  try { if (SS) { SS.getVoices(); } } catch (e) {}

  function pickLang(l) {
    var vs = [];
    try { vs = SS.getVoices() || []; } catch (e) {}
    if (!vs.length) { return {lang: l, voice: null}; }
    var chain = [l, 'tr-TR', 'ru-RU', 'en-US'];
    for (var i = 0; i < chain.length; i++) {
      var pre = chain[i].slice(0, 2).toLowerCase();
      for (var k = 0; k < vs.length; k++) {
        if (String(vs[k].lang).toLowerCase().indexOf(pre) === 0) { return {lang: chain[i], voice: vs[k]}; }
      }
    }
    return {lang: '', voice: null};
  }
  function chunk(t) {
    var parts = String(t).match(/[^.!?\n]+[.!?]*\s*/g) || [String(t)];
    var out = [], c = '';
    parts.forEach(function (p) {
      if (c.length + p.length > 200 && c) { out.push(c); c = ''; }
      c += p;
    });
    if (c) { out.push(c); }
    return out;
  }
  function one(g) {
    if (g !== gen) { return; }
    if (pending > 0) { pending--; }
    if (finalized && pending === 0) { emit({t: 'tts-done'}); }
  }
  function say(text) {
    var g = gen;
    var u = new SpeechSynthesisUtterance(text);
    u.lang = cur.lang || 'en-US';
    if (cur.voice) { u.voice = cur.voice; }
    u.onstart = function () { if (g === gen && !started1) { started1 = true; emit({t: 'tts-start'}); } };
    u.onend = function () { one(g); };
    u.onerror = function () { one(g); };
    pending++;
    SS.speak(u);
  }

  window.LumenVoice = {
    available: function () { return !!SR; },
    listen: function (lang) {
      if (SS && !unlocked) { try { SS.speak(new SpeechSynthesisUtterance('')); } catch (e) {} unlocked = true; }
      if (!SR) { emit({t: 'error', code: '-1'}); return; }
      try { if (rec) { rec.abort(); } } catch (e) {}
      var me = new SR();
      rec = me;
      me.lang = lang;
      me.interimResults = true;
      me.continuous = false;
      me.maxAlternatives = 1;
      gotFinal = false;
      errored = false;
      me.onstart = function () { emit({t: 'listening'}); };
      me.onresult = function (ev) {
        var r = ev.results[ev.results.length - 1];
        var tx = r[0].transcript;
        if (r.isFinal) { gotFinal = true; emit({t: 'result', text: tx}); }
        else { emit({t: 'partial', text: tx}); }
      };
      me.onerror = function (ev) {
        if (me !== rec) { return; }
        errored = true;
        var map = {'no-speech': 7, 'aborted': 0, 'audio-capture': 3, 'network': 2, 'not-allowed': 9, 'service-not-allowed': 9, 'language-not-supported': 12};
        var c = map[ev.error];
        if (c === 0) { return; }
        emit({t: 'error', code: String(c === undefined ? 5 : c)});
      };
      me.onend = function () { if (me === rec && !gotFinal && !errored) { emit({t: 'error', code: '7'}); } };
      try { me.start(); } catch (e) { emit({t: 'error', code: '5'}); }
    },
    stopListen: function () { try { if (rec) { rec.stop(); } } catch (e) {} },
    cancelListen: function () { var r = rec; rec = null; try { if (r) { r.abort(); } } catch (e) {} },
    speak: function (t, l) { this.speakStream(t, l, true); this.speakEnd(); },
    speakStream: function (t, l, first) {
      if (!SS) { if (first) { emit({t: 'tts-done'}); } return; }
      if (first) {
        gen++;
        try { SS.cancel(); } catch (e) {}
        pending = 0;
        finalized = false;
        started1 = false;
        cur = pickLang(l);
        emit({t: 'tts-lang', lang: cur.lang});
        if (!cur.lang) { finalized = true; emit({t: 'tts-done'}); return; }
      }
      if (!t || !String(t).trim()) { return; }
      chunk(t).forEach(function (c) { say(c); });
    },
    speakEnd: function () { finalized = true; if (pending === 0) { emit({t: 'tts-done'}); } },
    stopSpeak: function () { gen++; pending = 0; finalized = true; try { if (SS) { SS.cancel(); } } catch (e) {} }
  };
})();

/* =====================================================================
   20. OVOZLI SUHBAT
   ===================================================================== */
var Bridge = window.LumenVoice || null;
var vLastErr = null, vDialogTried = false;
var vState = 'idle', vHands = true, vUser = '', vAi = '', vInfo = '', vNoSpeech = 0, dictating = false;
var VLANGS = [['uz-UZ', 'O‘zbek'], ['tr-TR', 'Türkçe'], ['ru-RU', 'Русский'], ['en-US', 'English']];
var VOICE_RULES = '\n\nOvozli suhbat rejimi: javobing og‘zaki nutq uslubida, juda qisqa (1–3 jumla) bo‘lsin. Ro‘yxat, belgilar, emoji va sarlavhalarsiz.';

function voiceLang() { return settings.voiceLang || 'uz-UZ'; }
function cleanSpeech(t) {
  return String(t)
    .replace(/[*_`#>~|]/g, '')
    .replace(/[\u2190-\u27BF]/g, '')
    .replace(/[\uD800-\uDBFF][\uDC00-\uDFFF]/g, '')
    .replace(/\s+/g, ' ')
    .trim();
}
function voiceCleanup() {
  if (Bridge) { try { Bridge.cancelListen(); Bridge.stopSpeak(); } catch (e) {} }
  vState = 'idle';
}
function vSet(s) { vState = s; if (view === 'voice') { vRender(); } }
function vListen() {
  if (!Bridge) { return; }
  vInfo = '';
  vSet('starting');
  Bridge.listen(voiceLang());
}
function vIdleOrRetry() {
  vSet('idle');
  if (vHands && vNoSpeech < 2) {
    setTimeout(function () { if (view === 'voice' && vState === 'idle') { vListen(); } }, 300);
  } else if (vNoSpeech >= 2) {
    vInfo = 'Hech narsa eshitilmadi. Mikrofon tugmasini bosing.';
    vRender();
  }
}
function voiceErr(c) {
  vLastErr = c;
  if (c === 7 || c === 6) { vNoSpeech++; vIdleOrRetry(); return; }

  if ((c === -1 || c === 5 || c === 12 || c === 13 || c === 3 || c === 8) && Bridge && Bridge.listenDialog && !vDialogTried) {
    vDialogTried = true;
    vInfo = 'Ilova ichidagi usul ishlamadi (xato ' + c + '). Google ovoz oynasi ochilmoqda…';
    vSet('starting');
    Bridge.listenDialog(voiceLang());
    return;
  }

  if (c === 9) {
    vInfo = 'Mikrofon ruxsati kerak (xato 9): Sozlamalar → Ilovalar → Agent Lumen → Ruxsatlar → Mikrofon.';
  } else if (c === 12 || c === 13) {
    vInfo = 'Bu til tanishga mos emas (xato ' + c + '). ⚙ Sozlamalarda Türkçe yoki Русский ni tanlang.';
  } else if (c === -1) {
    vInfo = 'Telefonda ovoz tanish xizmati topilmadi (xato -1). Samsung: Sozlamalar → Umumiy boshqaruv → Klaviatura va kiritish → Ovozli kiritish → Google ni tanlang. Google ilovasini Play Market’dan yangilang.';
  } else if (c === 1 || c === 2 || c === 4 || c === 11) {
    vInfo = 'Ovoz tanish uchun internet kerak yoki Google xizmati ishlamayapti (xato ' + c + ').';
  } else if (c === 8 || c === 5) {
    vInfo = 'Ovoz tanish xizmati band (xato ' + c + '). «🎤 Muqobil usul» ni bosing.';
    if (Bridge) { Bridge.cancelListen(); }
  } else {
    vInfo = 'Ovoz xatosi: ' + c;
  }
  vSet('idle');
}
function voiceEvent(e) {
  if (e.t === 'listening') {
    vSet('listening');
  } else if (e.t === 'partial') {
    vUser = e.text;
    vRender();
  } else if (e.t === 'result') {
    var t = String(e.text || '').trim();
    if (!t) { vNoSpeech++; vIdleOrRetry(); return; }
    vNoSpeech = 0;
    vDialogTried = false;
    vLastErr = null;
    vUser = t;
    vAi = '';
    vInfo = '';
    vSet('thinking');
    voiceAsk(t);
  } else if (e.t === 'error') {
    voiceErr(Number(e.code));
  } else if (e.t === 'perm') {
    vInfo = 'Mikrofon ruxsati berilmadi.';
    vSet('idle');
  } else if (e.t === 'tts-lang') {
    if (!e.lang) { vInfo = 'Telefonda ovozli o‘qish (TTS) yo‘q.'; }
    else if (e.lang !== voiceLang()) { vInfo = 'Telefonda ' + voiceLang() + ' ovozi yo‘q, ' + e.lang + ' ishlatilmoqda.'; }
    vRender();
  } else if (e.t === 'tts-start') {
    vSet('speaking');
  } else if (e.t === 'tts-done') {
    vSet('idle');
    if (vHands) {
      setTimeout(function () { if (view === 'voice' && vState === 'idle') { vListen(); } }, 400);
    }
  }
}
function dictEvent(e) {
  var inp = $('inp');
  var b = $('dictBtn');
  if (e.t === 'partial' && inp) {
    inp.value = e.text;
  } else if (e.t === 'result') {
    dictating = false;
    if (inp) {
      if (e.text) { inp.value = e.text; }
      inp.placeholder = 'Xabar yozing...';
      inp.dispatchEvent(new Event('input'));
    }
    if (b) { b.classList.remove('rec'); }
  } else if (e.t === 'error' || e.t === 'perm') {
    dictating = false;
    if (inp) { inp.placeholder = 'Xabar yozing...'; }
    if (b) { b.classList.remove('rec'); }
    if (e.t === 'perm' || Number(e.code) === 9) { alert('Mikrofon ruxsati kerak.'); }
  }
}

window.onVoice = function (e) {
  if (!e) { return; }
  if (e.t === 'rms') {
    var o = $('orb');
    if (o) { o.style.setProperty('--lv', Math.max(0, Math.min(1, (Number(e.v) + 2) / 12))); }
    return;
  }
  if (qaVoice) { qaEvent(e); return; }
  if (dictating) { dictEvent(e); return; }
  if (view === 'voice') { voiceEvent(e); }
};

function sentenceEnd(rest) {
  var re = /[.!?…]+\s|\n/g;
  var m, end = 0;
  while ((m = re.exec(rest)) !== null) { end = m.index + m[0].length; }
  return end;
}
function voiceAsk(text) {
  hist.push({role: 'user', text: text});
  saveHist();
  if (!hasAccess()) {
    vAi = 'Google API kaliti kiritilmagan. Sozlamalar (⚙) bo‘limidan kiriting.';
    vSet('idle');
    return;
  }
  var spoken = 0, started = false, t0 = nowMs(), tFirst = null;

  function feed(full, fin) {
    var rest = full.slice(spoken);
    var cut = fin ? rest.length : sentenceEnd(rest);
    if (cut <= 0) { return; }
    var piece = cleanSpeech(rest.slice(0, cut));
    spoken += cut;
    if (piece && view === 'voice' && Bridge) {
      if (!started) { vSet('speaking'); }
      Bridge.speakStream(piece, voiceLang(), !started);
      started = true;
    }
  }

  askGemini(sysPrompt() + VOICE_RULES, chatContents(), 300, function (full) {
    if (tFirst === null) { tFirst = nowMs() - t0; }
    vAi = full;
    vRender();
    feed(full, false);
  }).then(function (t) {
    hist.push({role: 'model', text: t});
    saveHist();
    vAi = t;
    lastMs = {first: tFirst, total: nowMs() - t0};
    feed(t, true);
    if (started && view === 'voice' && Bridge) { Bridge.speakEnd(); } else { vSet('idle'); }
  }, function (e) {
    if (started && Bridge) { Bridge.stopSpeak(); }
    var m = errMsg(e);
    hist.push({role: 'model', text: m, err: true});
    saveHist();
    vAi = m;
    vSet('idle');
  });
}

function buildVoice() {
  app.innerHTML = '<div class="hdr"><button class="gear" onclick="go(\'home\')">‹</button>' +
    '<div class="t"><b>Ovozli suhbat</b><span class="nd">Lumen bilan gaplashing</span></div>' +
    '<button class="gear" onclick="openSettings()">⚙</button></div>' +
    '<div class="vbody"><div class="orbwrap"><div class="orb" id="orb"></div><div class="orbrobot">' + robot(100) + '</div></div>' +
    '<div class="vst" id="vst"></div>' +
    '<button class="micbig" id="micb" data-a="vMic">🎙</button>' +
    '<button class="chip" id="vh" data-a="vHands"></button>' +
    '<div style="display:flex;gap:8px;flex-wrap:wrap;justify-content:center;margin-top:8px">' +
    '<button class="chip" data-a="vDiag">🔧 Tekshirish</button>' +
    (Bridge && Bridge.listenDialog ? '<button class="chip" data-a="vDialog">🎤 Muqobil usul</button>' : '') +
    '</div><div class="vtr" id="vtr"></div></div>';
  vRender();
}
function vRender() {
  var labels = {
    idle: 'Gapirish uchun mikrofonni bosing',
    starting: 'Tayyorlanmoqda…',
    listening: 'Tinglayapman…',
    thinking: 'O‘ylayapman…',
    speaking: 'Gapiryapman… (to‘xtatish uchun bosing)'
  };
  var st = $('vst');
  if (st) { st.textContent = labels[vState] || ''; }
  var o = $('orb');
  if (o) { o.className = 'orb ' + vState; }
  var m = $('micb');
  if (m) { m.className = 'micbig' + (vState === 'listening' || vState === 'starting' ? ' on' : ''); }
  var h = $('vh');
  if (h) {
    h.className = 'chip' + (vHands ? ' on' : '');
    h.textContent = vHands ? '🔁 Qo‘l bo‘sh rejim: yoqilgan' : '🔁 Qo‘l bo‘sh rejim: o‘chiq';
  }
  var tr = $('vtr');
  if (tr) {
    tr.innerHTML = (vUser ? '<div class="u">«' + esc(vUser) + '»</div>' : '') +
      (vAi ? '<div class="a">' + md(vAi) + '</div>' : '') +
      (vInfo ? '<div class="inf">' + esc(vInfo) + '</div>' : '');
    tr.scrollTop = tr.scrollHeight;
  }
}

ACTIONS.goVoice = function () {
  if (!Bridge) { alert('Bu qurilmada ovozli suhbat qo‘llab-quvvatlanmaydi.'); return; }
  if (!isActive()) { openPaywall('voice'); return; }
  vUser = '';
  vAi = '';
  vInfo = '';
  vNoSpeech = 0;
  vDialogTried = false;
  go('voice');
};
ACTIONS.vMic = function () {
  if (!Bridge) { return; }
  if (vState === 'speaking') { Bridge.stopSpeak(); vSet('idle'); return; }
  if (vState === 'listening' || vState === 'starting') { Bridge.stopListen(); return; }
  if (vState === 'thinking') { return; }
  vNoSpeech = 0;
  vDialogTried = false;
  vListen();
};
ACTIONS.vHands = function () { vHands = !vHands; vRender(); };
ACTIONS.vDialog = function () {
  if (!Bridge || !Bridge.listenDialog) { return; }
  vNoSpeech = 0;
  vInfo = '';
  vSet('starting');
  Bridge.listenDialog(voiceLang());
};
ACTIONS.vDiag = function () {
  var L3 = ['Ko‘prik: ' + (Bridge ? 'bor' : 'YO‘Q'), 'Versiya: v5'];
  if (Bridge && Bridge.diag) {
    try {
      var d = JSON.parse(Bridge.diag());
      L3.push('Qurilma: ' + d.device + ' (Android API ' + d.sdk + ')');
      L3.push('Mikrofon ruxsati: ' + (d.micPermission ? 'bor' : 'YO‘Q'));
      L3.push('Ovoz tanish: ' + (d.recognitionAvailable ? 'mavjud' : 'YO‘Q') + (d.recognitionService ? ' (' + d.recognitionService + ')' : ''));
      L3.push('TTS: ' + (d.ttsReady ? 'tayyor' : 'tayyor emas'));
      L3.push('TTS tillari: ' + ['uz-UZ', 'tr-TR', 'ru-RU', 'en-US'].map(function (t) {
        return t + '=' + (d['tts_' + t] >= 0 ? 'bor' : 'yo‘q');
      }).join(', '));
    } catch (e) {
      L3.push('Tashxis o‘qilmadi');
    }
  }
  if (NAT) {
    try {
      L3.push('Bildirishnoma ruxsati: ' + (NAT.canPostNotifications() ? 'bor' : 'YO‘Q'));
      L3.push('Aniq alarm: ' + (NAT.canSchedule() ? 'bor' : 'YO‘Q'));
      L3.push('SMS ruxsati: ' + (NAT.canReadSms() ? 'bor' : 'YO‘Q'));
      L3.push('Bildirishnoma o‘quvchi: ' + (NAT.notifListenerOn() ? 'yoqilgan' : 'o‘chiq'));
      L3.push('Health Connect holati: ' + NAT.hcStatus() + ' (3 = tayyor)');
    } catch (e) {}
  }
  L3.push('Ovoz tili: ' + voiceLang());
  L3.push('Oxirgi xato kodi: ' + (vLastErr === null ? '—' : vLastErr));
  vInfo = L3.join('\n');
  vRender();
};
ACTIONS.dictate = function () {
  if (!Bridge) { alert('Bu qurilmada ovoz bilan yozish qo‘llab-quvvatlanmaydi.'); return; }
  if (dictating) { Bridge.stopListen(); return; }
  dictating = true;
  var inp = $('inp');
  if (inp) { inp.placeholder = 'Tinglayapman…'; }
  var b = $('dictBtn');
  if (b) { b.classList.add('rec'); }
  Bridge.listen(voiceLang());
};
ACTIONS.setVl = function (l) { readSettings(); settings.voiceLang = l; LS.set('lumen_settings', settings); buildSettings(); };
ACTIONS.togSpeak = function () { readSettings(); settings.speakChat = !settings.speakChat; LS.set('lumen_settings', settings); buildSettings(); };
ACTIONS.togFast = function () { readSettings(); settings.fastMode = !settings.fastMode; LS.set('lumen_settings', settings); buildSettings(); };

/* =====================================================================
   21. NATIVE HODISALAR
   ===================================================================== */
window.onPermResult = function (code, ok) {
  if (view === 'perms') { buildPerms(); }
  if (ok) { syncReminders(); }
};
window.onNativeGo = function (target) {
  if (!profile) { return; }
  if (target === 'med') {
    if (!isActive()) { openPaywall('monitor'); return; }
    sec = 'med';
    go('sec');
  } else if (target === 'task') {
    if (!isActive()) { openPaywall('monitor'); return; }
    sec = 'tsk';
    go('sec');
  }
};
window.onResumeNative = function () {
  if (!profile) { return; }
  var a = pullActions();
  var b = pullBank();
  if (view === 'home') { buildHome(); }
  else if (view === 'sec' && (a || b)) { buildSec(); }
  else if (view === 'perms') { buildPerms(); }
};

/* =====================================================================
   22. TEZ YOZUV
   ===================================================================== */
var qaBusy = false, qaVoice = false, qaLast = [];
var QA_SYS = 'Sen ilovadagi ma‘lumotlarni ajratib oluvchi tahlilchisan. Foydalanuvchi o‘zbek tilida qisqa gap yozadi yoki aytadi. ' +
  'Uni amallar ro‘yxatiga aylantir va FAQAT JSON qaytar: {"actions":[...]}. Amal turlari: ' +
  '{"type":"expense","amount":son,"cat":"Oziq-ovqat|Transport|Kommunal|Ko‘ngilochar|Sog‘liq|Kiyim|Boshqa","note":"qisqa izoh"}; ' +
  '{"type":"income","amount":son,"cat":"Maosh|Qo‘shimcha|Boshqa","note":"izoh"}; ' +
  '{"type":"task","title":"vazifa","time":"HH:MM yoki bo‘sh","date":"YYYY-MM-DD yoki bo‘sh"}; ' +
  '{"type":"health","metric":"pulse|sleep|steps|weight|water","value":son}; ' +
  '{"type":"med_taken","name":"dori nomi"}; {"type":"goal","title":"maqsad"}. ' +
  'Qoidalar: summa so‘mda butun son ("ming"=1000, "mln"=1000000, "25k"=25000). Tushunmasang {"actions":[]} qaytar. Hech narsani to‘qima.';

function qaBox() {
  return '<div class="qa"><input id="qa_in" placeholder="Masalan: «Taksiga 25 ming berdim»" autocomplete="off">' +
    '<button class="x" id="qa_mic" data-a="qaMic">🎙</button>' +
    '<button class="go" data-a="qaGo">➤</button></div><div id="qa_res"></div>';
}
function parseActions(t) {
  var s = String(t).trim();
  s = s.replace(/^```[a-z]*\s*/i, '').replace(/```\s*$/, '');
  var a = s.indexOf('{'), b = s.lastIndexOf('}');
  if (a < 0 || b < a) { return []; }
  try {
    var o = JSON.parse(s.slice(a, b + 1));
    return Array.isArray(o.actions) ? o.actions : [];
  } catch (e) {
    return [];
  }
}
function applyActions(acts) {
  var added = [];
  var td = dkey();
  acts.forEach(function (a) {
    if (!a || !a.type) { return; }
    var id = uid();
    if ((a.type === 'expense' || a.type === 'income') && Number(a.amount) > 0) {
      var exp = a.type === 'expense';
      var cats = exp ? EXP_CATS : INC_CATS;
      var cat = cats.indexOf(a.cat) >= 0 ? a.cat : 'Boshqa';
      var amt = Math.round(Number(a.amount));
      DATA.fin.push({id: id, t: exp ? 'exp' : 'inc', amt: amt, cat: cat, note: String(a.note || '').slice(0, 80), d: td});
      added.push({k: 'fin', id: id, text: (exp ? 'Xarajat: −' : 'Daromad: +') + money(amt) + ' · ' + cat + (a.note ? ' (' + a.note + ')' : '')});
    } else if (a.type === 'task' && a.title) {
      var tm = /^\d{1,2}:\d{2}$/.test(String(a.time || ''))
        ? z2(parseInt(String(a.time).split(':')[0], 10)) + ':' + String(a.time).split(':')[1]
        : '';
      var dt = /^\d{4}-\d{2}-\d{2}$/.test(String(a.date || '')) && String(a.date) >= td ? String(a.date) : td;
      DATA.tasks.push({id: id, title: String(a.title).slice(0, 100), time: tm, done: false, d: dt});
      added.push({k: 'tsk', id: id, text: 'Vazifa: ' + a.title + (tm ? ' · ' + tm : '') + (dt !== td ? ' · ' + dt.slice(5) : '')});
    } else if (a.type === 'health' && hmInfo(a.metric) && !isNaN(Number(a.value))) {
      DATA.health.push({id: id, k: a.metric, v: Number(a.value), d: td});
      added.push({k: 'hea', id: id, text: hmInfo(a.metric).n + ': ' + Number(a.value) + (hmInfo(a.metric).u ? ' ' + hmInfo(a.metric).u : '')});
    } else if (a.type === 'med_taken' && a.name) {
      var nm = String(a.name).toLowerCase();
      var slot = medSlots(td).filter(function (sl) {
        var mn = sl.med.name.toLowerCase();
        return !medTaken(td, sl.id) && (mn.indexOf(nm) >= 0 || nm.indexOf(mn) >= 0);
      })[0];
      if (slot) {
        if (!DATA.medlog[td]) { DATA.medlog[td] = {}; }
        DATA.medlog[td][slot.id] = true;
        added.push({k: 'med', sid: slot.id, text: 'Dori qabul qilindi: ' + slot.med.name + ' (' + slot.time + ')'});
      }
    } else if (a.type === 'goal' && a.title) {
      DATA.goals.push({id: id, title: String(a.title).slice(0, 100), pct: 0});
      added.push({k: 'gol', id: id, text: 'Maqsad: ' + a.title});
    }
  });
  if (added.length) { saveData(); }
  return added;
}
function qaShow(o) {
  var r = $('qa_res');
  if (!r) { return; }
  if (o.busy) { r.innerHTML = '<div class="qres"><div class="ln">⏳ Tushunyapman…</div></div>'; return; }
  if (o.err) { r.innerHTML = '<div class="qres err"><div class="ln">' + esc(o.err) + '</div></div>'; return; }
  if (!o.added.length) {
    r.innerHTML = '<div class="qres err"><div class="ln">Tushunmadim. Masalan: «Taksiga 25 ming berdim» yoki «Ertaga 15:00 uchrashuv».</div></div>';
    return;
  }
  r.innerHTML = '<div class="qres">' + o.added.map(function (a) { return '<div class="ln">✓ ' + esc(a.text) + '</div>'; }).join('') +
    '<button class="chip" data-a="qaUndo" style="margin-top:8px">↩ Bekor qilish</button></div>';
}
function refreshAfterQa() { if (view === 'home') { buildHome(); } else if (view === 'sec') { buildSec(); } }
function smartAdd(text) {
  if (qaBusy) { return; }
  if (!hasAccess()) { qaShow({err: 'Google API kaliti kiritilmagan. Sozlamalar (⚙) bo‘limidan kiriting.'}); return; }
  qaBusy = true;
  qaShow({busy: true});
  var sys = QA_SYS + '\nBugungi sana: ' + dkey() + '. Ertaga: ' + ago(-1) + '. Indinga: ' + ago(-2) + '.';
  askGemini(sys, [{role: 'user', parts: [{text: text}]}], 500, null, {json: true}).then(function (t) {
    var added = applyActions(parseActions(t));
    qaLast = added;
    qaBusy = false;
    refreshAfterQa();
    qaShow({added: added});
  }, function (e) {
    qaBusy = false;
    qaShow({err: errMsg(e)});
  });
}
function setQaMic(on) { var b = $('qa_mic'); if (b) { b.classList.toggle('rec', on); } }
function qaEvent(e) {
  var inp = $('qa_in');
  if (e.t === 'partial' && inp) {
    inp.value = e.text;
  } else if (e.t === 'result') {
    qaVoice = false;
    setQaMic(false);
    if (inp && e.text) { inp.value = e.text; }
    if (e.text) { smartAdd(e.text); }
  } else if (e.t === 'error' || e.t === 'perm') {
    qaVoice = false;
    setQaMic(false);
    if (e.t === 'perm' || Number(e.code) === 9) { qaShow({err: 'Mikrofon ruxsati kerak.'}); }
    else if (Number(e.code) !== 7) { qaShow({err: 'Ovoz tanilmadi. Qayta urinib ko‘ring.'}); }
  }
}
ACTIONS.qaGo = function () {
  var inp = $('qa_in');
  var t = inp ? inp.value.trim() : '';
  if (!t) { bad('qa_in'); return; }
  smartAdd(t);
};
ACTIONS.qaMic = function () {
  if (!Bridge) { alert('Bu qurilmada ovoz bilan yozish qo‘llab-quvvatlanmaydi.'); return; }
  if (qaVoice) { Bridge.stopListen(); return; }
  qaVoice = true;
  setQaMic(true);
  Bridge.listen(voiceLang());
};
ACTIONS.qaUndo = function () {
  qaLast.forEach(function (a) {
    if (a.k === 'fin') { DATA.fin = DATA.fin.filter(function (x) { return x.id !== a.id; }); }
    else if (a.k === 'tsk') { DATA.tasks = DATA.tasks.filter(function (x) { return x.id !== a.id; }); }
    else if (a.k === 'hea') { DATA.health = DATA.health.filter(function (x) { return x.id !== a.id; }); }
    else if (a.k === 'gol') { DATA.goals = DATA.goals.filter(function (x) { return x.id !== a.id; }); }
    else if (a.k === 'med') { if (DATA.medlog[dkey()]) { delete DATA.medlog[dkey()][a.sid]; } }
  });
  qaLast = [];
  saveData();
  refreshAfterQa();
};
ACTIONS.pasteKey = function () {
  if (navigator.clipboard && navigator.clipboard.readText) {
    navigator.clipboard.readText().then(function (t) { $('f_key').value = String(t).trim(); }, function () {
      alert('Buferdan o‘qib bo‘lmadi. Kalitni qo‘lda joylang.');
    });
  } else {
    alert('Buferdan o‘qib bo‘lmadi. Kalitni qo‘lda joylang.');
  }
};
document.addEventListener('keydown', function (e) {
  if (e.key === 'Enter' && e.target && e.target.id === 'qa_in') { e.preventDefault(); ACTIONS.qaGo(); }
});

/* =====================================================================
   23. KELGUSI VAZIFALAR VA TEJASH TAHLILI
   ===================================================================== */
function taskUpcoming() {
  var td = dkey();
  var up = DATA.tasks.filter(function (x) { return x.d > td; }).sort(function (a, b) {
    return (a.d + (a.time || '99')) < (b.d + (b.time || '99')) ? -1 : 1;
  }).slice(0, 6);
  if (!up.length) { return ''; }
  return '<h3>Kelgusi vazifalar</h3>' + up.map(function (x) {
    return '<div class="li"><div class="lm"><b>' + esc(x.title) + '</b><span>' + x.d.slice(5) + (x.time ? ' · 🔔 ' + x.time : '') + '</span></div>' +
      '<button class="x" data-a="delTask" data-id="' + x.id + '">×</button></div>';
  }).join('');
}
function daysInMonth(y, m) { return new Date(y, m + 1, 0).getDate(); }
function savingsInfo() {
  var now = new Date();
  var y = now.getFullYear(), mo = now.getMonth(), d = now.getDate();
  var pm = new Date(y, mo - 1, 1);
  var pkey = pm.getFullYear() + '-' + z2(pm.getMonth() + 1);
  var ckey = y + '-' + z2(mo + 1);
  var cur = {}, prev = {}, curTot = 0, prevTot = 0;
  DATA.fin.forEach(function (f) {
    if (f.t !== 'exp') { return; }
    var day = parseInt(f.d.slice(8, 10), 10);
    if (f.d.slice(0, 7) === ckey) { cur[f.cat] = (cur[f.cat] || 0) + f.amt; curTot += f.amt; }
    else if (f.d.slice(0, 7) === pkey && day <= d) { prev[f.cat] = (prev[f.cat] || 0) + f.amt; prevTot += f.amt; }
  });
  if (!curTot) { return null; }
  var cats = Object.keys(cur).sort(function (a, b) { return cur[b] - cur[a]; });
  var top = cats[0];
  var disc = (cur['Ko‘ngilochar'] || 0) + (cur['Kiyim'] || 0) + (cur['Boshqa'] || 0);
  var rise = 0;
  if (prevTot > 0) {
    Object.keys(cur).forEach(function (c) {
      var p = prev[c] || 0;
      if (cur[c] > p) { rise += cur[c] - p; }
    });
  }
  return {
    top: top, topAmt: cur[top], topPct: Math.round(cur[top] * 100 / curTot),
    curTot: curTot, prevTot: prevTot, delta: curTot - prevTot, hasPrev: prevTot > 0,
    forecast: Math.round(curTot / d * daysInMonth(y, mo)),
    potential: Math.round(disc * 0.15 + rise * 0.3)
  };
}
function savingsCard() {
  var s = savingsInfo();
  if (!s) { return ''; }
  var ln = ['<div class="ln">Eng katta xarajat: <b>' + esc(s.top) + '</b> — ' + money(s.topAmt) + ' (' + s.topPct + '%)</div>'];
  if (s.hasPrev) {
    ln.push('<div class="ln">O‘tgan oyning shu davriga nisbatan: <b class="' + (s.delta > 0 ? 'neg' : 'pos') + '">' +
      (s.delta > 0 ? '+' : '−') + money(Math.abs(s.delta)) + '</b></div>');
  }
  ln.push('<div class="ln">Oy oxirigacha prognoz: <b>' + money(s.forecast) + '</b></div>');
  if (s.potential > 0) {
    ln.push('<div class="ln">💡 Taxminiy tejash imkoniyati: <b class="pos">' + money(s.potential) + '</b></div>');
  }
  return '<div class="ins"><div class="ih">TEJASH TAHLILI</div>' + ln.join('') +
    '<div class="mu small">Taxminiy hisob: ko‘ngilochar, kiyim va “boshqa” xarajatlarning 15% i hamda o‘tgan oyga nisbatan oshgan xarajatlarning 30% i asosida.</div></div>';
}

/* =====================================================================
   24. ZAXIRA NUSXA
   ===================================================================== */
ACTIONS.backup = function () {
  var s2 = {};
  Object.keys(settings).forEach(function (k) { if (k !== 'apiKey') { s2[k] = settings[k]; } });
  fallbackCopy(JSON.stringify({v: 3, profile: profile, data: DATA, settings: s2, sub: sub, hist: hist.slice(-30)}));
};
ACTIONS.restore = function () {
  var t = $('s_backup').value.trim();
  if (!t) { bad('s_backup'); return; }
  try {
    var o = JSON.parse(t);
    if (!o || !o.data || !o.profile) { throw new Error('bad'); }
    if (!confirm('Joriy ma‘lumotlar zaxiradagisi bilan almashtiriladi. Davom etamizmi?')) { return; }
    DATA = o.data;
    ['fin', 'meds', 'health', 'tasks', 'goals', 'media', 'reports'].forEach(function (k) { if (!DATA[k]) { DATA[k] = []; } });
    if (!DATA.medlog) { DATA.medlog = {}; }
    if (!DATA.hk) { DATA.hk = {}; }
    profile = o.profile;
    hist = o.hist || hist;
    if (o.sub) { sub = o.sub; LS.set('lumen_sub', sub); }
    var keep = settings.apiKey;
    Object.keys(o.settings || {}).forEach(function (k) { settings[k] = o.settings[k]; });
    settings.apiKey = keep;
    LS.set('lumen_profile', profile);
    LS.set('lumen_settings', settings);
    saveHist();
    saveData();
    alert('Tiklandi');
    closeSettings();
  } catch (e) {
    alert('Zaxira formati noto‘g‘ri.');
  }
};

/* =====================================================================
   25. HEALTH CONNECT / APPLE HEALTH SINXRONLASH
   ===================================================================== */
ACTIONS.hkSync = function () {
  if (hkBusy) { return; }
  if (typeof window.LumenHealth !== 'undefined') {
    hkBusy = true; hkErr = ''; buildSec();
    window.LumenHealth.sync();
    return;
  }
  if (NAT && NAT.hcSync) {
    hkBusy = true; hkErr = ''; buildSec();
    NAT.hcSync();
    return;
  }
  hkErr = 'Bu qurilmada mavjud emas.';
  buildSec();
};
window.onHealthSync = function (e) {
  hkBusy = false;
  if (typeof e === 'string') { try { e = JSON.parse(e); } catch (err) { e = null; } }

  if (!e || !e.ok) {
    var code = e && e.error;
    hcNeedPerm = false;
    if (code === 'unavailable') {
      hkErr = 'Telefoningizda Health Connect o‘rnatilmagan yoki yangilash kerak. Play Market’dan «Health Connect» ni o‘rnating, so‘ng Samsung Health yoki Mi Fitness’ni unga ulang.';
      hcNeedPerm = true;
    } else if (code === 'denied') {
      hkErr = 'Ruxsat kerak. Pastdagi «Ruxsat berish» tugmasini bosing va 5 ta o‘qish ruxsatini yoqing.';
      hcNeedPerm = true;
    } else if (code === 'unsupported') {
      hkErr = 'Bu qurilmada Apple Health mavjud emas.';
    } else {
      hkErr = 'Sinxronlashda xatolik: ' + (code || 'noma’lum');
    }
    if (view === 'sec' && sec === 'hea') { buildSec(); }
    if (view === 'perms') { buildPerms(); }
    return;
  }

  hkErr = '';
  hcNeedPerm = false;
  var n = 0;
  Object.keys(e.days || {}).forEach(function (day) {
    DATA.hk[day] = DATA.hk[day] || {};
    var src = e.days[day];
    Object.keys(src).forEach(function (k) { DATA.hk[day][k] = src[k]; n++; });
  });
  if (n === 0) {
    hkErr = 'Health Connect ulandi, lekin oxirgi 7 kunda ma‘lumot topilmadi. Samsung Health / Mi Fitness ilovasida Health Connect bilan sinxronlash yoqilganini tekshiring.';
  }
  settings.hkSyncAt = Date.now();
  LS.set('lumen_settings', settings);
  saveData();
  if (view === 'sec' && sec === 'hea') { buildSec(); }
  else if (view === 'home') { buildHome(); }
  else if (view === 'perms') { buildPerms(); }
};

/* =====================================================================
   26. ORQAGA TUGMASI
   ===================================================================== */
window.lumenBack = function () {
  if (modalEl.innerHTML) { closeModal(); return true; }
  if (view === 'settings') { closeSettings(); return true; }
  if (view === 'perms') { go('home'); return true; }
  if (view === 'sec' || view === 'chat' || view === 'voice') { go('home'); return true; }
  var i = STEPS.indexOf(view);
  if (i > 0) { prevStep(); return true; }
  return false;
};

/* =====================================================================
   27. ISHGA TUSHIRISH
   ===================================================================== */
if (profile) {
  initSub();
  pullActions();
  syncReminders();
  go('home');
} else {
  render();
}
</script>
</body>
</html>
LUMEN_HTML_EOF

echo "=== Tayyor: Agent Lumen v5 (eslatmalar, SMS, Click/Payme, Health Connect, obuna) ==="

Workflow (blank.yml)

.github/workflows/ ichidagi .yml faylni oching, ichidagini to'liq o'chirib, shuni qo'ying:

name: Build APK
on:
  push:
    branches: [main]
  workflow_dispatch:
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Loyiha fayllarini yaratish
        run: |
          if [ -f setup.sh ]; then
            f=setup.sh
          else
            f=$(find . -iname 'setup*.sh' -type f -not -path './.git/*' | head -n 1)
          fi
          if [ -z "$f" ]; then
            echo "XATO: setup.sh topilmadi"
            exit 1
          fi
          echo "Ishlatilmoqda: $f"
          sed -i 's/\r$//' "$f"
          bash "$f"
      - uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: '17'
      - uses: gradle/actions/setup-gradle@v4
        with:
          gradle-version: '8.9'
      - name: Gemini kalitini joylash (ixtiyoriy)
        env:
          GEMINI_API_KEY: ${{ secrets.GEMINI_API_KEY }}
        run: sed -i "s|__GEMINI_API_KEY__|${GEMINI_API_KEY}|" app/src/main/assets/config.js
      - name: APK yigish
        run: gradle assembleDebug --no-daemon --stacktrace
      - uses: actions/upload-artifact@v4
        with:
          name: AgentLumen-apk
          path: app/build/outputs/apk/debug/app-debug.apk

sed -i 's/\r$//' qatori yangi: telefonda saqlangan fayl Windows qator oxirlari bilan kelsa, bash xato beradi. Bu qator shuni tozalaydi.

Telefonda sinash ro'yxati (Samsung S10 5G, Android 12)

Qadam	Kutilgan natija
1	Eski ilovani o'chirib, yangisini o'rnating, profilni to'ldiring	«Ruxsatlar» ekrani chiqadi
2	🔔 Bildirishnomalar	Android 12 da ruxsat so'ralmaydi, darhol ✓
3	⏰ Aniq vaqtli eslatma → Yoqish	Tizim oynasi ochiladi, yoqib orqaga qayting, ✓ chiqadi
4	💬 Bank SMS → Yoqish	2 ta ruxsat so'raladi
5	📲 Click / Payme → Sozlamalarni ochish	Ro'yxatdan «Agent Lumen bank» ni yoqing
6	⌚ Health Connect	S10 da odatda o'rnatilmagan: tugma Play Market'ni ochadi
7	Dorilar → dori qo'shing, vaqtni hozirdan 2 daqiqa keyinga qo'ying	2 daqiqadan keyin bildirishnoma
8	Bildirishnomadagi «Ichdim»	Ilovani ochganda dori belgilangan bo'ladi
9	Kartadan kichik xarid qiling	Ilovani ochganda «YANGI TO'LOV» kartasi
10	Health Connect o'rnatib, Samsung Health'ni ulang, Sog'liq → «⌚ Soat / Health Connect»	Ruxsat oynasi, keyin grafikda yashil ustunlar
11	Ovozli suhbat → 🔧 Tekshirish	Qurilma, ruxsatlar va HC holati ro'yxati
12	Sozlamalar → Obuna → promo-kod LUMEN30	Obuna 30 kunga faollashadi

Rost gaplar

Qism	Holati
Kotlin va Java kodi	Hech qayerda kompilyatsiya qilinmagan. Birinchi yig'ishda xato chiqishi ehtimoli bor
Health Connect	connect-client:1.1.0-alpha11 alpha versiya. API nomlari versiyaga qarab o'zgarishi mumkin
Bank SMS shablonlari	Haqiqiy namunalarsiz yozilgan. Birinchi SMS tanilmasa, matnini yuboring
Click/Payme paket nomlari	uz.click.evo, com.payme.app tekshirilmagan
Promo-kodlar	LUMEN30 va LUMEN365 kod ichida ochiq. APK'ni ochgan odam ularni ko'radi, shuning uchun bu faqat sinov uchun
Telegram to'lov havolasi	t.me/agentlumen_pay taxminiy, o'zingizning Telegram username'ingizga almashtiring (config.js da)
Google Play'ga yuklash	SMS ruxsati sababli Play qoidalaridan o'tmaydi. APK faqat to'g'ridan-to'g'ri o'rnatish uchun

Keyingi qadamlar

1. setup.sh ni yuklang va workflow'ni yangilang, APK yig'ilishini kuting.
2. Qizil xato chiqsa, «APK yigish» qadamining oxirgi 30 qatori skrinshotini yuboring. Kotlin xatolari odatda e: file:///...HealthConnectKt.kt:123 ko'rinishida bo'ladi, aynan shu qatorni ko'rishim kerak.
3. config.js dagi telegramPay ni o'z Telegram havolangizga almashtiring.
4. 3–5 ta haqiqiy bank SMS va Click/Payme bildirishnoma matnini yuboring (karta raqamini yashirib), SMS tahlilini aniqlashtiraman.