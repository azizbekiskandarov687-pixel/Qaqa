#!/usr/bin/env python3
# Agent Lumen — login + 7 kunlik sinov + obuna patch
# Google login → har bir email uchun 7 kun bepul sinov
# Muddati o'tsa → Telegram orqali obuna

import io
import os
import sys

ok = []
fail = []

TG_PAY = "iskandarovvff"
PRICE = "49 000 so'm/oy"
TRIAL_DAYS = 7

def read(path):
    with io.open(path, "r", encoding="utf-8") as f:
        return f.read()

def write(path, text):
    with io.open(path, "w", encoding="utf-8") as f:
        f.write(text)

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


# ---------------------------------------------------------------------
# 1. AuthBridge.java
# ---------------------------------------------------------------------
auth_bridge = r'''package uz.lumen.agent;

import android.accounts.AccountManager;
import android.app.Activity;
import android.content.Intent;
import android.webkit.JavascriptInterface;
import android.webkit.WebView;

public class AuthBridge {

    public static final int REQ_GOOGLE = 107;

    private final Activity activity;
    private final WebView web;

    public AuthBridge(Activity activity, WebView web) {
        this.activity = activity;
        this.web = web;
    }

    @JavascriptInterface
    public void googleSignIn() {
        activity.runOnUiThread(new Runnable() {
            @Override
            public void run() {
                try {
                    Intent intent = AccountManager.newChooseAccountIntent(
                            null, null,
                            new String[]{"com.google"},
                            null, null, null, null
                    );
                    activity.startActivityForResult(intent, REQ_GOOGLE);
                } catch (Throwable t) {
                    sendResult("", "Google akkaunt oynasi ochilmadi");
                }
            }
        });
    }

    @JavascriptInterface
    public void openTelegram(String username) {
        try {
            String url = "https://t.me/" + username;
            Intent intent = new Intent(Intent.ACTION_VIEW, android.net.Uri.parse(url));
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            activity.startActivity(intent);
        } catch (Throwable ignored) {
        }
    }

    public void sendResult(final String email, final String error) {
        try {
            final String safeEmail = email == null ? "" : email.replace("'", "");
            final String safeError = error == null ? "" : error.replace("'", "");
            activity.runOnUiThread(new Runnable() {
                @Override
                public void run() {
                    if (web != null) {
                        web.evaluateJavascript(
                                "window.onGoogleAuth && window.onGoogleAuth('"
                                        + safeEmail + "','" + safeError + "')",
                                null
                        );
                    }
                }
            });
        } catch (Throwable ignored) {
        }
    }
}
'''

os.makedirs("app/src/main/java/uz/lumen/agent", exist_ok=True)
write("app/src/main/java/uz/lumen/agent/AuthBridge.java", auth_bridge)
ok.append("1. AuthBridge.java qo'shildi")


# ---------------------------------------------------------------------
# 2. MainActivity: AuthBridge ni ulash
# ---------------------------------------------------------------------
MAIN = "app/src/main/java/uz/lumen/agent/MainActivity.java"

if os.path.exists(MAIN):
    src = read(MAIN)

    # sinf maydoni
    if "private AuthBridge authBridge;" not in src:
        if "public class MainActivity extends Activity {" in src:
            src = src.replace(
                "public class MainActivity extends Activity {",
                "public class MainActivity extends Activity {\n\n    private AuthBridge authBridge;",
                1
            )
            ok.append("2a. authBridge maydoni qo'shildi")
        else:
            fail.append("2a. MainActivity sinf anchor topilmadi")

    # WebView'ga ulash
    anchor_bridge = '        web.addJavascriptInterface(new NativeBridge(), "LumenNative");'
    marker_bridge = 'addJavascriptInterface(authBridge, "LumenAuth")'
    if marker_bridge not in src and anchor_bridge in src:
        src = src.replace(
            anchor_bridge,
            "        authBridge = new AuthBridge(this, web);\n"
            "        web.addJavascriptInterface(authBridge, \"LumenAuth\");\n"
            + anchor_bridge,
            1
        )
        ok.append("2b. LumenAuth bridge qo'shildi")
    elif marker_bridge in src:
        ok.append("2b. LumenAuth bridge allaqachon bor")
    else:
        fail.append("2b. bridge anchor topilmadi")

    # onActivityResult
    result_marker = "AuthBridge.REQ_GOOGLE"
    result_anchor = "super.onActivityResult(requestCode, resultCode, data);"
    result_block = r'''
        if (requestCode == AuthBridge.REQ_GOOGLE) {
            String email = "";
            try {
                if (data != null) {
                    email = data.getStringExtra(android.accounts.AccountManager.KEY_ACCOUNT_NAME);
                }
            } catch (Throwable ignored) {
            }
            if (authBridge != null) {
                if (email != null && email.length() > 0) {
                    authBridge.sendResult(email, "");
                } else {
                    authBridge.sendResult("", "Akkaunt tanlanmadi");
                }
            }
            return;
        }
'''
    if result_marker not in src and result_anchor in src:
        src = src.replace(result_anchor, result_anchor + result_block, 1)
        ok.append("2c. Google natijasi onActivityResult ga qo'shildi")
    elif result_marker in src:
        ok.append("2c. onActivityResult allaqachon bor")
    else:
        fail.append("2c. onActivityResult anchor topilmadi")

    write(MAIN, src)
else:
    fail.append("2. MainActivity topilmadi")


# ---------------------------------------------------------------------
# 3. index.html: login + sinov + obuna ekranlari
# ---------------------------------------------------------------------
INDEX = "app/src/main/assets/index.html"

LOGIN_MARKER = "id=\"lgWrap\""

login_html = (r'''
<style id="lg-css">
/* ===== umumiy qatlam ===== */
.lgLayer{position:fixed;inset:0;z-index:99999;display:flex;flex-direction:column;
  background:radial-gradient(120% 90% at 50% 0%,#1b2340 0%,#0b0f1c 60%,#060810 100%);
  color:#eef1f8;font-family:-apple-system,system-ui,'Segoe UI',Roboto,sans-serif;
  overflow-y:auto;padding:28px 22px 36px;box-sizing:border-box}
.lgLayer.off{display:none}
/* ===== orb ===== */
.lgOrb{width:88px;height:88px;border-radius:50%;position:relative;
  background:conic-gradient(from 210deg,#7c5cff,#2fd6c3,#ffd166,#7c5cff);
  box-shadow:0 0 44px rgba(124,92,255,.5);animation:lgSpin 9s linear infinite;
  margin:0 auto 20px}
.lgOrb::after{content:'';position:absolute;inset:7px;border-radius:50%;
  background:#0c1020}
.lgOrb span{position:absolute;inset:0;display:flex;align-items:center;
  justify-content:center;font-size:32px;z-index:2}
@keyframes lgSpin{to{transform:rotate(360deg)}}
/* ===== tipografiya ===== */
.lgH1{font-size:28px;font-weight:700;text-align:center;margin:0 0 8px;letter-spacing:-.4px}
.lgSub{font-size:14px;line-height:1.6;color:#a9b2c9;text-align:center;
  max-width:300px;margin:0 auto 20px}
.lgFeat{display:flex;gap:14px;flex-wrap:wrap;justify-content:center;margin-bottom:28px}
.lgFeat span{font-size:12px;color:#8f9ab4;display:flex;align-items:center;gap:5px}
/* ===== tugmalar ===== */
.lgCard{width:100%;max-width:390px;margin:0 auto}
.lgBtn{width:100%;border:0;border-radius:14px;padding:16px 18px;font-size:16px;
  font-weight:600;display:flex;align-items:center;justify-content:center;gap:11px;
  cursor:pointer;margin-bottom:12px;font-family:inherit;transition:transform .1s,opacity .1s}
.lgBtn:active{transform:scale(.975);opacity:.85}
.lgGoogle{background:#fff;color:#1f1f1f}
.lgTg{background:linear-gradient(135deg,#2ea6e0,#1a8fc7);color:#fff}
.lgPay{background:linear-gradient(135deg,#7c5cff,#4f35cc);color:#fff;font-size:17px;
  padding:18px;margin-bottom:16px}
/* ===== xato / info ===== */
.lgErr{background:rgba(255,86,86,.12);border:1px solid rgba(255,86,86,.3);
  color:#ff9b9b;font-size:13px;padding:11px 14px;border-radius:11px;
  margin-bottom:14px;display:none;line-height:1.5}
.lgInfo{background:rgba(46,166,224,.1);border:1px solid rgba(46,166,224,.25);
  color:#a9d9f0;font-size:13px;padding:11px 14px;border-radius:11px;
  margin-bottom:14px;line-height:1.5}
.lgNote{font-size:11px;color:#5d6880;text-align:center;margin:-4px 0 14px;line-height:1.5}
.lgLegal{font-size:11px;color:#5d6880;text-align:center;line-height:1.6;
  max-width:330px;margin:16px auto 0}
/* ===== sinov progressi ===== */
.lgTrial{background:rgba(124,92,255,.12);border:1px solid rgba(124,92,255,.25);
  border-radius:14px;padding:16px;margin-bottom:20px;text-align:center}
.lgTrial .lgTd{font-size:36px;font-weight:700;color:#a78bff;line-height:1}
.lgTrial .lgTl{font-size:12px;color:#8f9ab4;margin-top:4px}
.lgBar{height:6px;background:rgba(255,255,255,.1);border-radius:99px;
  margin:12px 0 4px;overflow:hidden}
.lgBar div{height:100%;border-radius:99px;
  background:linear-gradient(90deg,#7c5cff,#2fd6c3);transition:width .4s}
/* ===== spinner ===== */
.lgSpin{text-align:center;color:#8f9ab4;font-size:14px;padding:10px;
  display:none}
</style>

<!-- ===== LOGIN EKRANI ===== -->
<div id="lgWrap" class="lgLayer">
  <div style="flex:1;display:flex;flex-direction:column;justify-content:center;align-items:center;text-align:center;min-height:48vh">
    <div class="lgOrb"><span>✦</span></div>
    <h1 class="lgH1">Agent Lumen</h1>
    <p class="lgSub">Shaxsiy yordamchingiz. Moliya, dorilar, sog'liq va kun rejangiz bir joyda.</p>
    <div class="lgFeat">
      <span>🔒 Ma'lumot telefonda</span>
      <span>🎙 Ovozli suhbat</span>
      <span>📊 Haftalik hisobot</span>
    </div>
  </div>
  <div class="lgCard">
    <div class="lgErr" id="lgErr"></div>
    <div class="lgSpin" id="lgSpin">Kutilmoqda…</div>
    <button class="lgBtn lgGoogle" id="lgGBtn">
      <svg width="20" height="20" viewBox="0 0 48 48">
        <path fill="#EA4335" d="M24 9.5c3.5 0 6.6 1.2 9 3.6l6.7-6.7C35.6 2.6 30.2.5 24 .5 14.6.5 6.5 5.9 2.6 13.8l7.8 6C12.3 14.2 17.6 10 24 9.5z"/>
        <path fill="#4285F4" d="M46.5 24.5c0-1.6-.1-3.2-.4-4.7H24v9h12.7c-.6 3-2.3 5.5-4.8 7.2l7.5 5.8c4.4-4.1 7.1-10.1 7.1-17.3z"/>
        <path fill="#FBBC05" d="M10.4 28.2a14.6 14.6 0 0 1 0-8.4l-7.8-6a23.6 23.6 0 0 0 0 20.4l7.8-6z"/>
        <path fill="#34A853" d="M24 47.5c6.2 0 11.5-2 15.4-5.6l-7.5-5.8c-2.1 1.4-4.8 2.2-7.9 2.2-6.4 0-11.7-4.2-13.6-9.9l-7.8 6C6.5 42.1 14.6 47.5 24 47.5z"/>
      </svg>
      Google bilan kirish
    </button>
    <p class="lgLegal">Davom etish orqali ma'lumotlaringiz faqat shu telefonda saqlanishiga rozilik bildirasiz.</p>
  </div>
</div>

<!-- ===== OBUNA EKRANI ===== -->
<div id="lgPayWall" class="lgLayer off">
  <div style="flex:1;display:flex;flex-direction:column;justify-content:center;align-items:center;text-align:center">
    <div class="lgOrb"><span>🔑</span></div>
    <h1 class="lgH1">Sinov muddati tugadi</h1>
    <p class="lgSub">''' + str(TRIAL_DAYS) + r''' kunlik bepul sinov yakunlandi. Davom etish uchun obuna oling.</p>
  </div>
  <div class="lgCard">
    <div class="lgTrial">
      <div class="lgTd">''' + PRICE + r'''</div>
      <div class="lgTl">oylik obuna · istalgan vaqt bekor qilish mumkin</div>
    </div>
    <div class="lgInfo">
      ✅ AI chat cheksiz<br>
      ✅ Ovozli suhbat<br>
      ✅ Monitoring (7 bo'lim)<br>
      ✅ Dori va vazifa eslatmalari<br>
      ✅ Haftalik hisobotlar
    </div>
    <button class="lgBtn lgPay" id="lgPayBtn">
      <svg width="22" height="22" viewBox="0 0 24 24" fill="white">
        <path d="M21.9 4.3 18.7 19c-.2 1-.9 1.3-1.8.8l-4.9-3.6-2.4 2.3c-.3.3-.5.5-1 .5l.4-5 9.1-8.2c.4-.3-.1-.5-.6-.2L6.3 12.1 1.5 10.6c-1-.3-1-1 .2-1.5L20.6 2.8c.9-.3 1.6.2 1.3 1.5z"/>
      </svg>
      Telegram orqali obuna olish
    </button>
    <p class="lgNote">@''' + TG_PAY + r''' ga murojaat qiling</p>
    <button class="lgBtn" style="background:rgba(255,255,255,.07);color:#a9b2c9;font-size:14px" id="lgPromoBtn">
      Promo kodni bormi?
    </button>
    <div id="lgPromoBox" style="display:none;margin-top:4px">
      <input id="lgPromoIn" type="text" placeholder="Promo kod" autocomplete="off"
        style="width:100%;box-sizing:border-box;background:rgba(255,255,255,.07);
        border:1px solid rgba(255,255,255,.14);border-radius:13px;padding:14px 16px;
        color:#fff;font-size:16px;font-family:inherit;margin-bottom:10px">
      <button class="lgBtn lgGoogle" id="lgPromoOk" style="color:#1f1f1f">Tekshirish</button>
    </div>
    <div class="lgErr" id="lgPayErr"></div>
    <p class="lgLegal">Obuna olgandan keyin qurilma xotirasida tasdiqlash belgisi qo'yiladi. Ilova qayta yuklanadi.</p>
  </div>
</div>

<script>
(function () {
  /* ===== SOZLAMALAR ===== */
  var TG_PAY = '''' + TG_PAY + r'''';
  var TRIAL_MS = ''' + str(TRIAL_DAYS) + r''' * 24 * 60 * 60 * 1000;
  var KEY_AUTH  = 'lumen_auth';
  var KEY_TRIAL = 'lumen_trial';
  var KEY_SUB   = 'lumen_sub';

  /* Promo kodlar: kod → qo'shimcha kunlar.
     Keyinchalik setup.sh config.js ga qo'shiladi.
     Hozircha to'g'ridan-to'g'ri bu yerda. */
  var PROMOS = {
    'LUMEN30':  30,
    'LUMEN365': 365
  };

  /* ===== YORDAMCHI FUNKSIYALAR ===== */
  function el(id) { return document.getElementById(id); }

  function lsGet(k) {
    try { return JSON.parse(localStorage.getItem(k) || 'null'); } catch(e) { return null; }
  }

  function lsSet(k, v) {
    try { localStorage.setItem(k, JSON.stringify(v)); } catch(e) {}
  }

  function hide(id) { var e = el(id); if (e) { e.classList.add('off'); } }
  function show(id) { var e = el(id); if (e) { e.classList.remove('off'); } }

  function showErr(id, msg) {
    var e = el(id);
    if (!e) { return; }
    e.textContent = msg;
    e.style.display = msg ? 'block' : 'none';
  }

  function busy(on) {
    var s = el('lgSpin');
    var g = el('lgGBtn');
    if (s) { s.style.display = on
