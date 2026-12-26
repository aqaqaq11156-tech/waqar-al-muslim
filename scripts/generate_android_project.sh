#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="android_build"

mkdir -p \
  "$ROOT_DIR/gradle/wrapper" \
  "$ROOT_DIR/app/src/main/java/com/waqar/almuslim" \
  "$ROOT_DIR/app/src/main/res/values" \
  "$ROOT_DIR/app/src/main/assets"

cat <<'EOF' > "$ROOT_DIR/gradlew"
#!/usr/bin/env sh
set -eu

DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
GRADLE_VERSION="${GRADLE_VERSION:-8.2}"

if [ -f "$DIR/gradle/wrapper/gradle-wrapper.jar" ]; then
  exec java -jar "$DIR/gradle/wrapper/gradle-wrapper.jar" "$@"
fi

if command -v gradle >/dev/null 2>&1; then
  exec gradle "$@"
fi

CACHE_DIR="${RUNNER_TEMP:-/tmp}/gradle-cli-${GRADLE_VERSION}"
DIST_ZIP="$CACHE_DIR/gradle-${GRADLE_VERSION}-bin.zip"
DIST_DIR="$CACHE_DIR/gradle-${GRADLE_VERSION}"

if [ ! -x "$DIST_DIR/bin/gradle" ]; then
  mkdir -p "$CACHE_DIR"
  curl -fsSL "https://services.gradle.org/distributions/gradle-${GRADLE_VERSION}-bin.zip" -o "$DIST_ZIP"
  unzip -qo "$DIST_ZIP" -d "$CACHE_DIR"
fi

exec "$DIST_DIR/bin/gradle" "$@"
EOF
chmod +x "$ROOT_DIR/gradlew"

cat <<'EOF' > "$ROOT_DIR/gradle/wrapper/gradle-wrapper.properties"
distributionBase=GRADLE_USER_HOME
distributionPath=wrapper/dists
distributionUrl=https\://services.gradle.org/distributions/gradle-8.2-bin.zip
zipStoreBase=GRADLE_USER_HOME
zipStorePath=wrapper/dists
EOF

cat <<'EOF' > "$ROOT_DIR/gradle.properties"
org.gradle.jvmargs=-Xmx2048m -Dfile.encoding=UTF-8
android.useAndroidX=true
android.nonTransitiveRClass=true
EOF

cat <<'EOF' > "$ROOT_DIR/settings.gradle"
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

rootProject.name = 'waqar-al-muslim'
include ':app'
EOF

cat <<'EOF' > "$ROOT_DIR/build.gradle"
plugins {
    id 'com.android.application' version '8.2.2' apply false
}
EOF

cat <<'EOF' > "$ROOT_DIR/app/build.gradle"
plugins {
    id 'com.android.application'
}

android {
    namespace 'com.waqar.almuslim'
    compileSdk 34

    defaultConfig {
        applicationId 'com.waqar.almuslim'
        minSdk 23
        targetSdk 34
        versionCode 2
        versionName '1.1'
    }

    buildTypes {
        debug {
            debuggable true
        }
        release {
            minifyEnabled false
            proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'
        }
    }

    compileOptions {
        sourceCompatibility JavaVersion.VERSION_17
        targetCompatibility JavaVersion.VERSION_17
    }
}

dependencies {
    implementation 'androidx.appcompat:appcompat:1.6.1'
}
EOF

cat <<'EOF' > "$ROOT_DIR/app/proguard-rules.pro"
# Add project-specific ProGuard rules here.
EOF

cat <<'EOF' > "$ROOT_DIR/app/src/main/res/values/strings.xml"
<resources>
    <string name="app_name">وقار المسلم</string>
</resources>
EOF

cat <<'EOF' > "$ROOT_DIR/app/src/main/res/values/themes.xml"
<resources>
    <style name="Theme.WaqarAlMuslim" parent="Theme.AppCompat.DayNight.NoActionBar">
        <item name="android:statusBarColor">#0B3D30</item>
        <item name="android:navigationBarColor">#0B3D30</item>
    </style>
</resources>
EOF

cat <<'EOF' > "$ROOT_DIR/app/src/main/AndroidManifest.xml"
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />
    <uses-permission android:name="android.permission.WAKE_LOCK" />
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK" />
    <uses-permission android:name="android.permission.VIBRATE" />

    <application
        android:label="@string/app_name"
        android:theme="@style/Theme.WaqarAlMuslim"
        android:usesCleartextTraffic="true">
        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:configChanges="orientation|screenSize|keyboardHidden">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>

        <service
            android:name=".AdhanService"
            android:exported="false"
            android:foregroundServiceType="mediaPlayback" />

        <receiver
            android:name=".BootReceiver"
            android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED" />
            </intent-filter>
        </receiver>

        <receiver
            android:name=".PrayerAlarmReceiver"
            android:exported="false" />
    </application>
</manifest>
EOF

cat <<'EOF' > "$ROOT_DIR/app/src/main/java/com/waqar/almuslim/MainActivity.java"
package com.waqar.almuslim;

import android.Manifest;
import android.annotation.SuppressLint;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.os.Build;
import android.os.Bundle;
import android.os.VibrationEffect;
import android.os.Vibrator;
import android.webkit.JavascriptInterface;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import androidx.appcompat.app.AppCompatActivity;
import androidx.core.app.ActivityCompat;
import androidx.core.content.ContextCompat;

public class MainActivity extends AppCompatActivity {
    private WebView webView;

    @SuppressLint("SetJavaScriptEnabled")
    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);

        if (Build.VERSION.SDK_INT >= 33) {
            if (ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS)
                    != PackageManager.PERMISSION_GRANTED) {
                ActivityCompat.requestPermissions(this,
                        new String[]{Manifest.permission.POST_NOTIFICATIONS}, 101);
            }
        }

        webView = new WebView(this);
        WebSettings settings = webView.getSettings();
        settings.setJavaScriptEnabled(true);
        settings.setDomStorageEnabled(true);
        settings.setAllowFileAccess(true);
        webView.setBackgroundColor(0xFF0B3D30);
        webView.setWebViewClient(new WebViewClient());
        webView.addJavascriptInterface(new AndroidBridge(), "Android");
        webView.loadUrl("file:///android_asset/index.html");
        setContentView(webView);
    }

    @Override
    public void onBackPressed() {
        if (webView != null && webView.canGoBack()) {
            webView.goBack();
        } else {
            super.onBackPressed();
        }
    }

    public class AndroidBridge {
        @JavascriptInterface
        public void triggerAdhan(String prayerName) {
            Intent intent = new Intent(MainActivity.this, AdhanService.class);
            intent.setAction(AdhanService.ACTION_START_ADHAN);
            intent.putExtra(AdhanService.EXTRA_PRAYER, prayerName);
            ContextCompat.startForegroundService(MainActivity.this, intent);
        }

        @JavascriptInterface
        public void stopAdhan() {
            Intent intent = new Intent(MainActivity.this, AdhanService.class);
            intent.setAction(AdhanService.ACTION_STOP_ADHAN);
            startService(intent);
        }

        @JavascriptInterface
        public void vibrate() {
            Vibrator v = (Vibrator) getSystemService(Context.VIBRATOR_SERVICE);
            if (v == null || !v.hasVibrator()) return;
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                v.vibrate(VibrationEffect.createOneShot(35, VibrationEffect.DEFAULT_AMPLITUDE));
            } else {
                v.vibrate(35);
            }
        }
    }
}
EOF

cat <<'EOF' > "$ROOT_DIR/app/src/main/java/com/waqar/almuslim/AdhanService.java"
package com.waqar.almuslim;

import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.app.Service;
import android.content.Intent;
import android.content.pm.ServiceInfo;
import android.media.Ringtone;
import android.media.RingtoneManager;
import android.net.Uri;
import android.os.Build;
import android.os.IBinder;
import androidx.core.app.NotificationCompat;

public class AdhanService extends Service {
    public static final String CHANNEL_ID = "waqar_adhan_channel";
    public static final String ACTION_START_ADHAN = "com.waqar.almuslim.START_ADHAN";
    public static final String ACTION_STOP_ADHAN = "com.waqar.almuslim.STOP_ADHAN";
    public static final String EXTRA_PRAYER = "prayer_name";
    private static final int NOTIF_ID = 1001;
    private Ringtone ringtone;

    @Override
    public void onCreate() {
        super.onCreate();
        createChannel();
    }

    @Override
    public int onStartCommand(Intent intent, int flags, int startId) {
        String action = intent != null ? intent.getAction() : null;
        if (ACTION_STOP_ADHAN.equals(action)) {
            stopRingtone();
            stopForeground(true);
            stopSelf();
            return START_NOT_STICKY;
        }

        String prayer = intent != null ? intent.getStringExtra(EXTRA_PRAYER) : null;
        if (prayer == null || prayer.isEmpty()) {
            prayer = "الصلاة";
        }

        Notification notification = buildNotification(prayer);
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(NOTIF_ID, notification, ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK);
        } else {
            startForeground(NOTIF_ID, notification);
        }

        if (ACTION_START_ADHAN.equals(action)) {
            playAlert();
        }
        return START_NOT_STICKY;
    }

    private void playAlert() {
        try {
            stopRingtone();
            Uri uri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION);
            ringtone = RingtoneManager.getRingtone(getApplicationContext(), uri);
            if (ringtone != null) ringtone.play();
        } catch (Exception ignored) { }
    }

    private void stopRingtone() {
        try {
            if (ringtone != null && ringtone.isPlaying()) ringtone.stop();
        } catch (Exception ignored) { }
    }

    private Notification buildNotification(String prayer) {
        Intent openIntent = new Intent(this, MainActivity.class);
        PendingIntent openPending = PendingIntent.getActivity(
                this, 0, openIntent, PendingIntent.FLAG_IMMUTABLE | PendingIntent.FLAG_UPDATE_CURRENT);

        Intent stopIntent = new Intent(this, AdhanService.class);
        stopIntent.setAction(ACTION_STOP_ADHAN);
        PendingIntent stopPending = PendingIntent.getService(
                this, 1, stopIntent, PendingIntent.FLAG_IMMUTABLE | PendingIntent.FLAG_UPDATE_CURRENT);

        return new NotificationCompat.Builder(this, CHANNEL_ID)
                .setContentTitle("وقار المسلم")
                .setContentText("حان الآن موعد " + prayer)
                .setSmallIcon(android.R.drawable.ic_lock_idle_alarm)
                .setContentIntent(openPending)
                .addAction(android.R.drawable.ic_menu_close_clear_cancel, "إيقاف", stopPending)
                .setPriority(NotificationCompat.PRIORITY_HIGH)
                .setOngoing(true)
                .build();
    }

    private void createChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            NotificationChannel channel = new NotificationChannel(
                    CHANNEL_ID, "تنبيهات الأذان", NotificationManager.IMPORTANCE_HIGH);
            channel.setDescription("إشعارات مواقيت الصلاة والأذان");
            NotificationManager nm = getSystemService(NotificationManager.class);
            if (nm != null) nm.createNotificationChannel(channel);
        }
    }

    @Override
    public void onDestroy() {
        stopRingtone();
        super.onDestroy();
    }

    @Override
    public IBinder onBind(Intent intent) {
        return null;
    }
}
EOF

cat <<'EOF' > "$ROOT_DIR/app/src/main/java/com/waqar/almuslim/BootReceiver.java"
package com.waqar.almuslim;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;

public class BootReceiver extends BroadcastReceiver {
    @Override
    public void onReceive(Context context, Intent intent) {
        if (Intent.ACTION_BOOT_COMPLETED.equals(intent.getAction())) {
            // Ready for AlarmManager rescheduling in next milestone.
        }
    }
}
EOF

cat <<'EOF' > "$ROOT_DIR/app/src/main/java/com/waqar/almuslim/PrayerAlarmReceiver.java"
package com.waqar.almuslim;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import androidx.core.content.ContextCompat;

public class PrayerAlarmReceiver extends BroadcastReceiver {
    @Override
    public void onReceive(Context context, Intent intent) {
        String prayer = intent != null ? intent.getStringExtra(AdhanService.EXTRA_PRAYER) : "الصلاة";
        Intent svc = new Intent(context, AdhanService.class);
        svc.setAction(AdhanService.ACTION_START_ADHAN);
        svc.putExtra(AdhanService.EXTRA_PRAYER, prayer);
        ContextCompat.startForegroundService(context, svc);
    }
}
EOF

cat <<'EOF' > "$ROOT_DIR/app/src/main/assets/index.html"
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no">
<title>وقار المسلم</title>
<style>
  :root{--bg:#082c23;--card:#104637;--card2:#0d3b2f;--gold:#d4af37;--gold2:#f4dc8c;--text:#f8f5ec;--muted:#b9cfc6;}
  *{box-sizing:border-box;-webkit-tap-highlight-color:transparent;}
  body{margin:0;background:radial-gradient(circle at top,#145c48 0%,var(--bg) 55%);color:var(--text);font-family:system-ui,-apple-system,"Segoe UI",Tahoma,sans-serif;min-height:100vh;padding-bottom:84px;}
  .header{padding:20px 18px 14px;text-align:center;border-bottom:1px solid rgba(212,175,55,.25);}
  .brand{font-size:26px;font-weight:800;color:var(--gold2);letter-spacing:.3px;margin:0;}
  .date-line{font-size:13px;color:var(--muted);margin-top:6px;}
  .city-row{margin:14px 16px 0;display:flex;gap:8px;align-items:center;}
  select{flex:1;background:var(--card);color:var(--text);border:1px solid rgba(212,175,55,.45);border-radius:12px;padding:10px 12px;font-size:15px;font-weight:600;}
  .hero{margin:14px 16px;background:linear-gradient(135deg,#145946,#0c382c);border:1px solid rgba(212,175,55,.5);border-radius:18px;padding:16px;text-align:center;box-shadow:0 8px 20px rgba(0,0,0,.25);}
  .next-label{font-size:13px;color:var(--muted);}
  .next-name{font-size:26px;font-weight:800;color:var(--gold2);margin:4px 0;}
  .countdown{font-size:30px;font-weight:800;font-variant-numeric:tabular-nums;letter-spacing:1px;}
  .card{margin:12px 16px;background:var(--card);border:1px solid rgba(212,175,55,.22);border-radius:16px;overflow:hidden;}
  .prayer-row{display:flex;justify-content:space-between;align-items:center;padding:14px 16px;border-bottom:1px solid rgba(255,255,255,.07);font-size:16px;}
  .prayer-row:last-child{border-bottom:none;}
  .prayer-row.active{background:rgba(212,175,55,.16);color:var(--gold2);font-weight:800;}
  .time{font-variant-numeric:tabular-nums;font-weight:700;direction:ltr;}
  .btn-row{margin:14px 16px;display:flex;gap:10px;}
  button{border:none;border-radius:12px;padding:12px 14px;font-size:15px;font-weight:700;cursor:pointer;}
  .btn-gold{flex:1;background:linear-gradient(135deg,var(--gold),var(--gold2));color:#082c23;}
  .btn-dark{flex:1;background:var(--card);color:var(--text);border:1px solid rgba(212,175,55,.35);}
  .tab{display:none;}
  .tab.active{display:block;}
  .dhikr-card{margin:12px 16px;background:var(--card);border:1px solid rgba(212,175,55,.25);border-radius:16px;padding:15px;}
  .dhikr-text{font-size:16px;line-height:1.85;margin-bottom:10px;}
  .dhikr-foot{display:flex;justify-content:space-between;align-items:center;}
  .count-pill{background:rgba(212,175,55,.2);color:var(--gold2);padding:6px 14px;border-radius:999px;font-weight:700;font-size:14px;}
  .tasbih-box{text-align:center;padding:24px 16px;}
  .tasbih-btn{width:190px;height:190px;border-radius:999px;background:radial-gradient(circle,#197057,#0c382c);border:4px solid var(--gold);color:var(--gold2);font-size:48px;font-weight:800;box-shadow:0 10px 28px rgba(0,0,0,.35);margin:18px auto;display:flex;align-items:center;justify-content:center;}
  .tasbih-btn:active{transform:scale(.95);}
  .nav{position:fixed;bottom:0;left:0;right:0;background:#07251d;border-top:1px solid rgba(212,175,55,.3);display:flex;height:66px;}
  .nav button{flex:1;background:none;color:var(--muted);border-radius:0;font-size:14px;font-weight:700;}
  .nav button.active{color:var(--gold2);background:rgba(212,175,55,.1);}
</style>
</head>
<body>
  <div class="header">
    <h1 class="brand">وقار المسلم</h1>
    <div class="date-line" id="dateLine"></div>
  </div>

  <div id="tab-prayers" class="tab active">
    <div class="city-row">
      <select id="citySelect"></select>
    </div>
    <div class="hero">
      <div class="next-label">الصلاة القادمة</div>
      <div class="next-name" id="nextName">—</div>
      <div class="countdown" id="countdown">--:--:--</div>
    </div>
    <div class="card" id="prayerList"></div>
    <div class="btn-row">
      <button class="btn-gold" onclick="testAdhan()">اختبار إشعار الأذان</button>
      <button class="btn-dark" onclick="stopAdhan()">إيقاف</button>
    </div>
  </div>

  <div id="tab-adhkar" class="tab">
    <div class="btn-row">
      <button class="btn-gold" onclick="renderAdhkar('morning')">أذكار الصباح</button>
      <button class="btn-dark" onclick="renderAdhkar('evening')">أذكار المساء</button>
    </div>
    <div id="adhkarList"></div>
  </div>

  <div id="tab-tasbih" class="tab">
    <div class="tasbih-box">
      <select id="dhikrSelect" onchange="resetLabel()"></select>
      <div class="tasbih-btn" id="tasbihCount" onclick="incTasbih()">0</div>
      <div class="btn-row">
        <button class="btn-dark" onclick="resetTasbih()">تصفير العداد</button>
      </div>
    </div>
  </div>

  <nav class="nav">
    <button class="active" onclick="showTab('prayers',this)">المواقيت</button>
    <button onclick="showTab('adhkar',this)">الأذكار</button>
    <button onclick="showTab('tasbih',this)">المسبحة</button>
  </nav>

<script>
const CITIES = [
  {name:'باتنة',lat:35.5559,lng:6.1741,tz:1},
  {name:'الجزائر العاصمة',lat:36.7538,lng:3.0588,tz:1},
  {name:'وهران',lat:35.6971,lng:-0.6308,tz:1},
  {name:'قسنطينة',lat:36.3650,lng:6.6147,tz:1},
  {name:'سطيف',lat:36.1898,lng:5.4108,tz:1},
  {name:'عنابة',lat:36.9000,lng:7.7667,tz:1},
  {name:'تلمسان',lat:34.8783,lng:-1.3150,tz:1},
  {name:'بسكرة',lat:34.8500,lng:5.7333,tz:1},
  {name:'ورقلة',lat:31.9493,lng:5.3250,tz:1},
  {name:'تمنراست',lat:22.7850,lng:5.5228,tz:1}
];

const ADHKAR = {
  morning: [
    {t:'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ.',c:1},
    {t:'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، عَدَدَ خَلْقِهِ، وَرِضَا نَفْسِهِ، وَزِنَةَ عَرْشِهِ، وَمِدَادَ كَلِمَاتِهِ.',c:3},
    {t:'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ.',c:3},
    {t:'حَسْبِيَ اللَّهُ لَا إِلَهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ.',c:7}
  ],
  evening: [
    {t:'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ.',c:1},
    {t:'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ.',c:3},
    {t:'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ ﷺ نَبِيًّا.',c:3},
    {t:'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ.',c:1}
  ]
};

const TASBIH_LIST = ['سبحان الله','الحمد لله','الله أكبر','لا إله إلا الله','أستغفر الله العظيم'];

function d2r(d){return d*Math.PI/180;}
function r2d(r){return r*180/Math.PI;}
function fixHour(a){return a-24*Math.floor(a/24);}

function julian(y,m,d){
  if(m<=2){y-=1;m+=12;}
  const A=Math.floor(y/100), B=2-A+Math.floor(A/4);
  return Math.floor(365.25*(y+4716))+Math.floor(30.6001*(m+1))+d+B-1524.5;
}

function sunPos(jd){
  const D=jd-2451545.0;
  const g=(357.529+0.98560028*D)%360;
  const q=(280.459+0.98564736*D)%360;
  const L=(q+1.915*Math.sin(d2r(g))+0.020*Math.sin(d2r(2*g)))%360;
  const e=23.439-0.00000036*D;
  const RA=r2d(Math.atan2(Math.cos(d2r(e))*Math.sin(d2r(L)),Math.cos(d2r(L))))/15;
  const decl=r2d(Math.asin(Math.sin(d2r(e))*Math.sin(d2r(L))));
  const eqt=q/15-fixHour(RA);
  return {decl,eqt};
}

function calcTimes(date,lat,lng,tz){
  const jd=julian(date.getFullYear(),date.getMonth()+1,date.getDate())-lng/(15*24);
  const {decl,eqt}=sunPos(jd+0.5);
  const noon=fixHour(12+tz-lng/15-eqt);
  const angleTime=(ang)=>r2d(Math.acos((-Math.sin(d2r(ang))-Math.sin(d2r(lat))*Math.sin(d2r(decl)))/(Math.cos(d2r(lat))*Math.cos(d2r(decl)))))/15;
  const asrAngle=-r2d(Math.atan(1/(1+Math.tan(d2r(Math.abs(lat-decl))))));
  return [
    {name:'الفجر',h:noon-angleTime(18)},
    {name:'الشروق',h:noon-angleTime(0.833)},
    {name:'الظهر',h:noon},
    {name:'العصر',h:noon+angleTime(asrAngle)},
    {name:'المغرب',h:noon+angleTime(0.833)},
    {name:'العشاء',h:noon+angleTime(17)}
  ];
}

function fmt(h){
  h=fixHour(h);
  const hh=Math.floor(h), mm=Math.floor((h-hh)*60);
  return String(hh).padStart(2,'0')+':'+String(mm).padStart(2,'0');
}

let currentTimes=[];
function updateDate(){
  const now=new Date();
  let hijri='';
  try{hijri=new Intl.DateTimeFormat('ar-DZ-u-ca-islamic',{day:'numeric',month:'long',year:'numeric'}).format(now);}catch(e){}
  const greg=now.toLocaleDateString('ar-DZ',{weekday:'long',day:'numeric',month:'long',year:'numeric'});
  document.getElementById('dateLine').textContent=(hijri?hijri+' • ':'')+greg;
}

function renderPrayers(){
  const idx=parseInt(localStorage.getItem('waqar_city')||'0',10);
  const city=CITIES[idx]||CITIES[0];
  const now=new Date();
  currentTimes=calcTimes(now,city.lat,city.lng,city.tz);
  const nowSec=now.getHours()*3600+now.getMinutes()*60+now.getSeconds();
  let nextIdx=currentTimes.findIndex(p=>p.name!=='الشروق' && p.h*3600>nowSec);
  if(nextIdx<0) nextIdx=0;
  document.getElementById('nextName').textContent=currentTimes[nextIdx].name;
  let diff=Math.floor(currentTimes[nextIdx].h*3600-nowSec);
  if(diff<0) diff+=86400;
  const ch=Math.floor(diff/3600), cm=Math.floor((diff%3600)/60), cs=diff%60;
  document.getElementById('countdown').textContent=
    String(ch).padStart(2,'0')+':'+String(cm).padStart(2,'0')+':'+String(cs).padStart(2,'0');
  document.getElementById('prayerList').innerHTML=currentTimes.map((p,i)=>
    `<div class="prayer-row ${i===nextIdx?'active':''}"><span>${p.name}</span><span class="time">${fmt(p.h)}</span></div>`
  ).join('');
}

function renderAdhkar(kind){
  const list=ADHKAR[kind]||ADHKAR.morning;
  document.getElementById('adhkarList').innerHTML=list.map((a,i)=>
    `<div class="dhikr-card" onclick="tapDhikr(this)">
       <div class="dhikr-text">${a.t}</div>
       <div class="dhikr-foot"><span style="color:var(--muted);font-size:13px;">اضغط للعد</span>
       <span class="count-pill" data-left="${a.c}">${a.c}</span></div>
     </div>`
  ).join('');
}

function tapDhikr(el){
  const pill=el.querySelector('.count-pill');
  let left=parseInt(pill.dataset.left,10);
  if(left>0){left--;pill.dataset.left=left;pill.textContent=left===0?'✓ تم':left;vibe();}
}

function showTab(name,btn){
  document.querySelectorAll('.tab').forEach(t=>t.classList.remove('active'));
  document.getElementById('tab-'+name).classList.add('active');
  document.querySelectorAll('.nav button').forEach(b=>b.classList.remove('active'));
  btn.classList.add('active');
}

function vibe(){try{if(window.Android)window.Android.vibrate();}catch(e){}}
function testAdhan(){try{if(window.Android)window.Android.triggerAdhan('الاختبار');}catch(e){alert('إشعار الأذان يعمل على التطبيق');}}
function stopAdhan(){try{if(window.Android)window.Android.stopAdhan();}catch(e){}}

let tasbih=parseInt(localStorage.getItem('waqar_tasbih')||'0',10);
function incTasbih(){tasbih++;localStorage.setItem('waqar_tasbih',tasbih);document.getElementById('tasbihCount').textContent=tasbih;vibe();}
function resetTasbih(){tasbih=0;localStorage.setItem('waqar_tasbih',0);document.getElementById('tasbihCount').textContent=0;}
function resetLabel(){}

const citySel=document.getElementById('citySelect');
CITIES.forEach((c,i)=>{const o=document.createElement('option');o.value=i;o.textContent=c.name;citySel.appendChild(o);});
citySel.value=localStorage.getItem('waqar_city')||'0';
citySel.onchange=()=>{localStorage.setItem('waqar_city',citySel.value);renderPrayers();};

const dhikrSel=document.getElementById('dhikrSelect');
TASBIH_LIST.forEach(d=>{const o=document.createElement('option');o.textContent=d;dhikrSel.appendChild(o);});
document.getElementById('tasbihCount').textContent=tasbih;

updateDate();renderPrayers();renderAdhkar('morning');
setInterval(renderPrayers,1000);
</script>
</body>
</html>
EOF

echo "Generated $ROOT_DIR successfully."
