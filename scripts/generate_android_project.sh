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
        versionCode 3
        versionName '1.2'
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
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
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
import android.location.Location;
import android.location.LocationListener;
import android.location.LocationManager;
import android.os.Build;
import android.os.Bundle;
import android.os.Looper;
import android.os.VibrationEffect;
import android.os.Vibrator;
import android.webkit.JavascriptInterface;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import androidx.annotation.NonNull;
import androidx.appcompat.app.AppCompatActivity;
import androidx.core.app.ActivityCompat;
import androidx.core.content.ContextCompat;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;

public class MainActivity extends AppCompatActivity {
    private WebView webView;
    private static final int REQ_PERMS = 101;

    @SuppressLint("SetJavaScriptEnabled")
    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);

        webView = new WebView(this);
        WebSettings settings = webView.getSettings();
        settings.setJavaScriptEnabled(true);
        settings.setDomStorageEnabled(true);
        settings.setAllowFileAccess(true);
        settings.setGeolocationEnabled(true);
        webView.setBackgroundColor(0xFF0B3D30);
        webView.setWebViewClient(new WebViewClient() {
            @Override
            public void onPageFinished(WebView view, String url) {
                if (hasLocationPerm()) fetchLocation();
            }
        });
        webView.addJavascriptInterface(new AndroidBridge(), "Android");
        webView.loadUrl("file:///android_asset/index.html");
        setContentView(webView);

        requestNeededPermissions();
    }

    private void requestNeededPermissions() {
        List<String> perms = new ArrayList<>();
        if (!hasLocationPerm()) {
            perms.add(Manifest.permission.ACCESS_FINE_LOCATION);
            perms.add(Manifest.permission.ACCESS_COARSE_LOCATION);
        }
        if (Build.VERSION.SDK_INT >= 33 &&
                ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS)
                        != PackageManager.PERMISSION_GRANTED) {
            perms.add(Manifest.permission.POST_NOTIFICATIONS);
        }
        if (!perms.isEmpty()) {
            ActivityCompat.requestPermissions(this, perms.toArray(new String[0]), REQ_PERMS);
        }
    }

    private boolean hasLocationPerm() {
        return ContextCompat.checkSelfPermission(this, Manifest.permission.ACCESS_FINE_LOCATION)
                == PackageManager.PERMISSION_GRANTED
                || ContextCompat.checkSelfPermission(this, Manifest.permission.ACCESS_COARSE_LOCATION)
                == PackageManager.PERMISSION_GRANTED;
    }

    @Override
    public void onRequestPermissionsResult(int requestCode, @NonNull String[] permissions, @NonNull int[] grantResults) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults);
        if (requestCode == REQ_PERMS && hasLocationPerm()) {
            fetchLocation();
        }
    }

    @SuppressLint("MissingPermission")
    private void fetchLocation() {
        if (!hasLocationPerm()) {
            ActivityCompat.requestPermissions(this, new String[]{
                    Manifest.permission.ACCESS_FINE_LOCATION,
                    Manifest.permission.ACCESS_COARSE_LOCATION
            }, REQ_PERMS);
            return;
        }
        LocationManager lm = (LocationManager) getSystemService(Context.LOCATION_SERVICE);
        if (lm == null) {
            sendError("تعذر الوصول إلى خدمة الموقع");
            return;
        }
        Location best = null;
        try {
            if (lm.isProviderEnabled(LocationManager.GPS_PROVIDER)) {
                best = lm.getLastKnownLocation(LocationManager.GPS_PROVIDER);
            }
            if (best == null && lm.isProviderEnabled(LocationManager.NETWORK_PROVIDER)) {
                best = lm.getLastKnownLocation(LocationManager.NETWORK_PROVIDER);
            }
            if (best == null && lm.isProviderEnabled(LocationManager.PASSIVE_PROVIDER)) {
                best = lm.getLastKnownLocation(LocationManager.PASSIVE_PROVIDER);
            }
        } catch (Exception ignored) { }

        if (best != null) {
            sendLocation(best);
        }

        String provider = lm.isProviderEnabled(LocationManager.NETWORK_PROVIDER)
                ? LocationManager.NETWORK_PROVIDER
                : (lm.isProviderEnabled(LocationManager.GPS_PROVIDER) ? LocationManager.GPS_PROVIDER : null);
        if (provider == null) {
            if (best == null) sendError("يرجى تفعيل GPS في إعدادات الهاتف");
            return;
        }
        try {
            lm.requestSingleUpdate(provider, new LocationListener() {
                @Override
                public void onLocationChanged(@NonNull Location location) {
                    sendLocation(location);
                }
            }, Looper.getMainLooper());
        } catch (Exception e) {
            if (best == null) sendError("تعذر تحديث الموقع");
        }
    }

    private void sendLocation(Location loc) {
        final String js = String.format(Locale.US,
                "window.onNativeLocation && window.onNativeLocation(%.6f, %.6f);",
                loc.getLatitude(), loc.getLongitude());
        runOnUiThread(() -> webView.evaluateJavascript(js, null));
    }

    private void sendError(String msg) {
        final String safe = msg.replace("'", "");
        runOnUiThread(() -> webView.evaluateJavascript(
                "window.onNativeLocationError && window.onNativeLocationError('" + safe + "');", null));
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
        public void requestLocation() {
            runOnUiThread(MainActivity.this::fetchLocation);
        }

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
            // Ready for AlarmManager rescheduling.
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
  :root{--bg:#082c23;--card:#104637;--gold:#d4af37;--gold2:#f4dc8c;--text:#f8f5ec;--muted:#b9cfc6;}
  *{box-sizing:border-box;-webkit-tap-highlight-color:transparent;}
  body{margin:0;background:radial-gradient(circle at top,#145c48 0%,var(--bg) 55%);color:var(--text);font-family:system-ui,-apple-system,"Segoe UI",Tahoma,sans-serif;min-height:100vh;padding-bottom:84px;}
  .header{padding:20px 18px 14px;text-align:center;border-bottom:1px solid rgba(212,175,55,.25);}
  .brand{font-size:26px;font-weight:800;color:var(--gold2);margin:0;}
  .date-line{font-size:13px;color:var(--muted);margin-top:6px;}
  .loc-box{margin:12px 16px 0;background:var(--card);border:1px solid rgba(212,175,55,.35);border-radius:14px;padding:12px;}
  .loc-top{display:flex;justify-content:space-between;align-items:center;gap:8px;margin-bottom:8px;}
  .loc-status{font-size:13px;color:var(--gold2);font-weight:700;}
  .gps-btn{background:linear-gradient(135deg,var(--gold),var(--gold2));color:#082c23;border:none;border-radius:10px;padding:8px 12px;font-size:13px;font-weight:800;}
  select{width:100%;background:#0b352a;color:var(--text);border:1px solid rgba(212,175,55,.35);border-radius:10px;padding:9px 10px;font-size:14px;font-weight:600;}
  .hero{margin:12px 16px;background:linear-gradient(135deg,#145946,#0c382c);border:1px solid rgba(212,175,55,.5);border-radius:18px;padding:16px;text-align:center;box-shadow:0 8px 20px rgba(0,0,0,.25);}
  .next-label{font-size:13px;color:var(--muted);}
  .next-name{font-size:26px;font-weight:800;color:var(--gold2);margin:4px 0;}
  .countdown{font-size:30px;font-weight:800;font-variant-numeric:tabular-nums;letter-spacing:1px;}
  .card{margin:12px 16px;background:var(--card);border:1px solid rgba(212,175,55,.22);border-radius:16px;overflow:hidden;}
  .prayer-row{display:flex;justify-content:space-between;align-items:center;padding:13px 16px;border-bottom:1px solid rgba(255,255,255,.07);font-size:16px;}
  .prayer-row:last-child{border-bottom:none;}
  .prayer-row.active{background:rgba(212,175,55,.16);color:var(--gold2);font-weight:800;}
  .time{font-variant-numeric:tabular-nums;font-weight:700;direction:ltr;}
  .btn-row{margin:12px 16px;display:flex;gap:10px;}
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
    <div class="loc-box">
      <div class="loc-top">
        <div class="loc-status" id="locStatus">جاري تحديد موقعك...</div>
        <button class="gps-btn" onclick="detectLocation()">تحديد موقعي GPS</button>
      </div>
      <select id="methodSelect" onchange="saveMethod()">
        <option value="mwl">طريقة الحساب: رابطة العالم الإسلامي (عالمي)</option>
        <option value="egypt">الهيئة المصرية العامة للمساحة</option>
        <option value="makkah">أم القرى (مكة المكرمة)</option>
        <option value="isna">ISNA (أمريكا الشمالية)</option>
      </select>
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
      <select id="dhikrSelect"></select>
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
const METHODS = {
  mwl:   {fajr:18,   isha:17},
  egypt: {fajr:19.5, isha:17.5},
  makkah:{fajr:18.5, ishaMin:90},
  isna:  {fajr:15,   isha:15}
};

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
function fixHour(a){return a-24*Math.floor
