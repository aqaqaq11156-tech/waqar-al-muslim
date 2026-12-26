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
        versionCode 6
        versionName '2.1'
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
        <item name="android:statusBarColor">#07271F</item>
        <item name="android:navigationBarColor">#06211A</item>
        <item name="android:fitsSystemWindows">true</item>
    </style>
</resources>
EOF

cat <<'EOF' > "$ROOT_DIR/app/src/main/AndroidManifest.xml"
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
    <uses-permission android:name="android.permission.ACCESS_NOTIFICATION_POLICY" />
    <uses-permission android:name="android.permission.MODIFY_AUDIO_SETTINGS" />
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
import android.app.AlarmManager;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.content.pm.PackageManager;
import android.location.Address;
import android.location.Geocoder;
import android.location.Location;
import android.location.LocationListener;
import android.location.LocationManager;
import android.os.Build;
import android.os.Bundle;
import android.os.Looper;
import android.os.VibrationEffect;
import android.os.Vibrator;
import android.provider.Settings;
import android.view.ViewGroup;
import android.webkit.GeolocationPermissions;
import android.webkit.JavascriptInterface;
import android.webkit.WebChromeClient;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.FrameLayout;
import androidx.annotation.NonNull;
import androidx.appcompat.app.AppCompatActivity;
import androidx.core.app.ActivityCompat;
import androidx.core.content.ContextCompat;
import androidx.core.graphics.Insets;
import androidx.core.view.ViewCompat;
import androidx.core.view.WindowInsetsCompat;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;

public class MainActivity extends AppCompatActivity {
    private WebView webView;
    private static final int REQ_PERMS = 101;
    public static final String PREFS = "waqar_prefs";

    @SuppressLint("SetJavaScriptEnabled")
    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);

        FrameLayout container = new FrameLayout(this);
        container.setBackgroundColor(0xFF07271F);

        webView = new WebView(this);
        WebSettings settings = webView.getSettings();
        settings.setJavaScriptEnabled(true);
        settings.setDomStorageEnabled(true);
        settings.setAllowFileAccess(true);
        settings.setGeolocationEnabled(true);
        webView.setBackgroundColor(0xFF07271F);
        webView.setWebChromeClient(new WebChromeClient() {
            @Override
            public void onGeolocationPermissionsShowPrompt(String origin, GeolocationPermissions.Callback callback) {
                callback.invoke(origin, hasLocationPerm(), false);
            }
        });
        webView.setWebViewClient(new WebViewClient() {
            @Override
            public void onPageFinished(WebView view, String url) {
                if (hasLocationPerm()) fetchLocation();
                notifyDndState();
            }
        });
        webView.addJavascriptInterface(new AndroidBridge(), "Android");
        webView.loadUrl("file:///android_asset/index.html");

        container.addView(webView, new FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.MATCH_PARENT));

        ViewCompat.setOnApplyWindowInsetsListener(container, (v, insets) -> {
            Insets sys = insets.getInsets(WindowInsetsCompat.Type.systemBars());
            v.setPadding(sys.left, sys.top, sys.right, sys.bottom);
            return insets;
        });

        setContentView(container);
        requestNeededPermissions();
    }

    @Override
    protected void onResume() {
        super.onResume();
        if (webView != null) notifyDndState();
    }

    private void notifyDndState() {
        boolean granted = hasDndAccess();
        final String js = "window.onDndState && window.onDndState(" + (granted ? "true" : "false") + ");";
        runOnUiThread(() -> webView.evaluateJavascript(js, null));
    }

    private boolean hasDndAccess() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            NotificationManager nm = (NotificationManager) getSystemService(Context.NOTIFICATION_SERVICE);
            return nm != null && nm.isNotificationPolicyAccessGranted();
        }
        return true;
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
        } else if (requestCode == REQ_PERMS) {
            sendError("يرجى السماح بصلاحية الموقع من إعدادات التطبيق");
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
        String[] allProviders = new String[]{
                LocationManager.GPS_PROVIDER,
                LocationManager.NETWORK_PROVIDER,
                LocationManager.PASSIVE_PROVIDER
        };
        for (String p : allProviders) {
            try {
                Location l = lm.getLastKnownLocation(p);
                if (l != null && (best == null || l.getTime() > best.getTime())) {
                    best = l;
                }
            } catch (Exception ignored) { }
        }
        if (best != null) {
            sendLocation(best);
        }

        boolean gpsOn = false, netOn = false;
        try { gpsOn = lm.isProviderEnabled(LocationManager.GPS_PROVIDER); } catch (Exception ignored) { }
        try { netOn = lm.isProviderEnabled(LocationManager.NETWORK_PROVIDER); } catch (Exception ignored) { }

        if (!gpsOn && !netOn) {
            if (best == null) sendError("فعّل زر الموقع (GPS) من شريط الهاتف العلوي ثم أعد المحاولة");
            return;
        }

        final boolean hasBest = (best != null);
        String[] activeProviders = (gpsOn && netOn)
                ? new String[]{LocationManager.NETWORK_PROVIDER, LocationManager.GPS_PROVIDER}
                : new String[]{gpsOn ? LocationManager.GPS_PROVIDER : LocationManager.NETWORK_PROVIDER};

        for (String prov : activeProviders) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                try {
                    lm.getCurrentLocation(prov, null, ContextCompat.getMainExecutor(this), location -> {
                        if (location != null) {
                            sendLocation(location);
                        } else if (!hasBest) {
                            sendError("لم يُلتقط الموقع بعد، تأكد من تفعيل GPS في الهاتف");
                        }
                    });
                } catch (Exception e) {
                    if (!hasBest) sendError("تعذر تحديث الموقع");
                }
            } else {
                try {
                    lm.requestSingleUpdate(prov, new LocationListener() {
                        @Override
                        public void onLocationChanged(@NonNull Location location) {
                            sendLocation(location);
                        }
                    }, Looper.getMainLooper());
                } catch (Exception e) {
                    if (!hasBest) sendError("تعذر تحديث الموقع");
                }
            }
        }
    }

    private void sendLocation(Location loc) {
        final double lat = loc.getLatitude();
        final double lon = loc.getLongitude();
        final String immediateJs = String.format(Locale.US,
                "window.onNativeLocation && window.onNativeLocation(%.6f, %.6f, '');", lat, lon);
        runOnUiThread(() -> webView.evaluateJavascript(immediateJs, null));

        new Thread(() -> {
            String city = "";
            try {
                Geocoder g = new Geocoder(this, new Locale("ar"));
                List<Address> list = g.getFromLocation(lat, lon, 1);
                if (list != null && !list.isEmpty()) {
                    Address a = list.get(0);
                    String c = a.getLocality() != null ? a.getLocality()
                            : (a.getSubAdminArea() != null ? a.getSubAdminArea() : a.getAdminArea());
                    String country = a.getCountryName();
                    if (c != null && country != null) city = c + "، " + country;
                    else if (c != null) city = c;
                    else if (country != null) city = country;
                }
            } catch (Exception ignored) { }
            if (!city.isEmpty()) {
                final String safeCity = city.replace("'", "");
                final String js = String.format(Locale.US,
                        "window.onNativeLocation && window.onNativeLocation(%.6f, %.6f, '%s');",
                        lat, lon, safeCity);
                runOnUiThread(() -> webView.evaluateJavascript(js, null));
            }
        }).start();
    }

    private void sendError(String msg) {
        final String safe = msg.replace("'", "");
        runOnUiThread(() -> webView.evaluateJavascript(
                "window.onNativeLocationError && window.onNativeLocationError('" + safe + "');", null));
    }

    private void scheduleAlarm(int requestCode, long triggerAtMillis, String type, String prayerName,
                               boolean adhanOn, String mode, int durationMin) {
        AlarmManager am = (AlarmManager) getSystemService(Context.ALARM_SERVICE);
        if (am == null) return;
        Intent intent = new Intent(this, PrayerAlarmReceiver.class);
        intent.putExtra(PrayerAlarmReceiver.EXTRA_TYPE, type);
        intent.putExtra(AdhanService.EXTRA_PRAYER, prayerName);
        intent.putExtra(PrayerAlarmReceiver.EXTRA_ADHAN_ON, adhanOn);
        intent.putExtra(PrayerAlarmReceiver.EXTRA_MODE, mode);
        intent.putExtra(PrayerAlarmReceiver.EXTRA_DURATION, durationMin);
        PendingIntent pi = PendingIntent.getBroadcast(
                this, requestCode, intent, PendingIntent.FLAG_IMMUTABLE | PendingIntent.FLAG_UPDATE_CURRENT);
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAtMillis, pi);
            } else {
                am.set(AlarmManager.RTC_WAKEUP, triggerAtMillis, pi);
            }
        } catch (Exception ignored) { }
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
        public void openDndSettings() {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                try {
                    startActivity(new Intent(Settings.ACTION_NOTIFICATION_POLICY_ACCESS_SETTINGS));
                } catch (Exception ignored) { }
            }
        }

        @JavascriptInterface
        public void schedulePrayer(int idx, long adhanMillis, String prayerName,
                                   boolean adhanOn, String mode, int durationMin) {
            long now = System.currentTimeMillis();
            if (adhanMillis > now) {
                scheduleAlarm(200 + idx, adhanMillis, PrayerAlarmReceiver.TYPE_ADHAN,
                        prayerName, adhanOn, mode, durationMin);
            }
            long preMillis = adhanMillis - (30L * 60L * 1000L);
            if (preMillis > now) {
                scheduleAlarm(300 + idx, preMillis, PrayerAlarmReceiver.TYPE_REMINDER,
                        prayerName, false, "none", 0);
            }
            SharedPreferences sp = getSharedPreferences(PREFS, Context.MODE_PRIVATE);
            sp.edit()
                    .putLong("adhan_" + idx, adhanMillis)
                    .putString("name_" + idx, prayerName)
                    .putBoolean("on_" + idx, adhanOn)
                    .putString("mode_" + idx, mode)
                    .putInt("dur_" + idx, durationMin)
                    .apply();
        }

        @JavascriptInterface
        public void triggerAdhan(String prayerName, String mode, int durationMin) {
            Intent intent = new Intent(MainActivity.this, AdhanService.class);
            intent.setAction(AdhanService.ACTION_START_ADHAN);
            intent.putExtra(AdhanService.EXTRA_PRAYER, prayerName);
            intent.putExtra(PrayerAlarmReceiver.EXTRA_MODE, mode);
            intent.putExtra(PrayerAlarmReceiver.EXTRA_DURATION, durationMin);
            intent.putExtra(PrayerAlarmReceiver.EXTRA_ADHAN_ON, true);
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

import android.app.AlarmManager;
import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.app.Service;
import android.content.Context;
import android.content.Intent;
import android.content.pm.ServiceInfo;
import android.media.AudioManager;
import android.media.Ringtone;
import android.media.RingtoneManager;
import android.net.Uri;
import android.os.Build;
import android.os.IBinder;
import androidx.core.app.NotificationCompat;

public class AdhanService extends Service {
    public static final String CHANNEL_ADHAN = "waqar_adhan_channel";
    public static final String CHANNEL_REMINDER = "waqar_reminder_channel";
    public static final String ACTION_START_ADHAN = "com.waqar.almuslim.START_ADHAN";
    public static final String ACTION_STOP_ADHAN = "com.waqar.almuslim.STOP_ADHAN";
    public static final String ACTION_RESTORE_RINGER = "com.waqar.almuslim.RESTORE_RINGER";
    public static final String EXTRA_PRAYER = "prayer_name";
    private static final int NOTIF_ID = 1001;
    private Ringtone ringtone;

    @Override
    public void onCreate() {
        super.onCreate();
        createChannels();
    }

    @Override
    public int onStartCommand(Intent intent, int flags, int startId) {
        String action = intent != null ? intent.getAction() : null;
        if (ACTION_STOP_ADHAN.equals(action) || ACTION_RESTORE_RINGER.equals(action)) {
            stopRingtone();
            restoreNormalRinger();
            stopForeground(true);
            stopSelf();
            return START_NOT_STICKY;
        }

        String prayer = intent != null ? intent.getStringExtra(EXTRA_PRAYER) : null;
        if (prayer == null || prayer.isEmpty()) prayer = "الصلاة";
        String mode = intent != null ? intent.getStringExtra(PrayerAlarmReceiver.EXTRA_MODE) : "none";
        int durationMin = intent != null ? intent.getIntExtra(PrayerAlarmReceiver.EXTRA_DURATION, 25) : 25;
        boolean adhanOn = intent == null || intent.getBooleanExtra(PrayerAlarmReceiver.EXTRA_ADHAN_ON, true);

        Notification notification = buildNotification(prayer, mode, durationMin);
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(NOTIF_ID, notification, ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK);
        } else {
            startForeground(NOTIF_ID, notification);
        }

        if (adhanOn) playAlert();
        applyRingerMode(mode, durationMin);
        return START_NOT_STICKY;
    }

    private void applyRingerMode(String mode, int durationMin) {
        if (mode == null || "none".equals(mode) || durationMin <= 0) return;
        AudioManager am = (AudioManager) getSystemService(Context.AUDIO_SERVICE);
        NotificationManager nm = (NotificationManager) getSystemService(Context.NOTIFICATION_SERVICE);
        if (am == null) return;
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M &&
                    nm != null && !nm.isNotificationPolicyAccessGranted()) {
                return;
            }
            if ("silent".equals(mode)) {
                am.setRingerMode(AudioManager.RINGER_MODE_SILENT);
            } else if ("vibrate".equals(mode)) {
                am.setRingerMode(AudioManager.RINGER_MODE_VIBRATE);
            }
            AlarmManager alm = (AlarmManager) getSystemService(Context.ALARM_SERVICE);
            if (alm != null) {
                Intent restore = new Intent(this, AdhanService.class);
                restore.setAction(ACTION_RESTORE_RINGER);
                PendingIntent pi = PendingIntent.getService(
                        this, 505, restore, PendingIntent.FLAG_IMMUTABLE | PendingIntent.FLAG_UPDATE_CURRENT);
                long at = System.currentTimeMillis() + (durationMin * 60L * 1000L);
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                    alm.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pi);
                } else {
                    alm.set(AlarmManager.RTC_WAKEUP, at, pi);
                }
            }
        } catch (Exception ignored) { }
    }

    private void restoreNormalRinger() {
        try {
            AudioManager am = (AudioManager) getSystemService(Context.AUDIO_SERVICE);
            NotificationManager nm = (NotificationManager) getSystemService(Context.NOTIFICATION_SERVICE);
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M &&
                    nm != null && !nm.isNotificationPolicyAccessGranted()) {
                return;
            }
            if (am != null) am.setRingerMode(AudioManager.RINGER_MODE_NORMAL);
        } catch (Exception ignored) { }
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

    private Notification buildNotification(String prayer, String mode, int durationMin) {
        Intent openIntent = new Intent(this, MainActivity.class);
        PendingIntent openPending = PendingIntent.getActivity(
                this, 0, openIntent, PendingIntent.FLAG_IMMUTABLE | PendingIntent.FLAG_UPDATE_CURRENT);

        Intent stopIntent = new Intent(this, AdhanService.class);
        stopIntent.setAction(ACTION_STOP_ADHAN);
        PendingIntent stopPending = PendingIntent.getService(
                this, 1, stopIntent, PendingIntent.FLAG_IMMUTABLE | PendingIntent.FLAG_UPDATE_CURRENT);

        String modeText = "silent".equals(mode) ? " • صامت " + durationMin + " د"
                : ("vibrate".equals(mode) ? " • هزاز " + durationMin + " د" : "");

        return new NotificationCompat.Builder(this, CHANNEL_ADHAN)
                .setContentTitle("وقار المسلم — " + prayer)
                .setContentText("حان الآن وقت الصلاة" + modeText)
                .setSmallIcon(android.R.drawable.ic_lock_idle_alarm)
                .setContentIntent(openPending)
                .addAction(android.R.drawable.ic_menu_close_clear_cancel, "إيقاف وإرجاع الصوت", stopPending)
                .setPriority(NotificationCompat.PRIORITY_HIGH)
                .setOngoing(false)
                .setAutoCancel(true)
                .build();
    }

    private void createChannels() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            NotificationManager nm = getSystemService(NotificationManager.class);
            if (nm == null) return;
            NotificationChannel ch1 = new NotificationChannel(
                    CHANNEL_ADHAN, "تنبيهات الأذان", NotificationManager.IMPORTANCE_HIGH);
            ch1.setDescription("إشعارات دخول وقت الصلاة ووضع الصمت");
            nm.createNotificationChannel(ch1);

            NotificationChannel ch2 = new NotificationChannel(
                    CHANNEL_REMINDER, "تذكير قبل الصلاة", NotificationManager.IMPORTANCE_DEFAULT);
            ch2.setDescription("إشعار لطيف قبل الأذان بنصف ساعة");
            nm.createNotificationChannel(ch2);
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

import android.app.AlarmManager;
import android.app.PendingIntent;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.os.Build;

public class BootReceiver extends BroadcastReceiver {
    @Override
    public void onReceive(Context context, Intent intent) {
        if (!Intent.ACTION_BOOT_COMPLETED.equals(intent.getAction())) return;
        SharedPreferences sp = context.getSharedPreferences(MainActivity.PREFS, Context.MODE_PRIVATE);
        AlarmManager am = (AlarmManager) context.getSystemService(Context.ALARM_SERVICE);
        if (am == null) return;
        long now = System.currentTimeMillis();
        for (int i = 0; i < 5; i++) {
            long at = sp.getLong("adhan_" + i, 0L);
            if (at <= now) continue;
            String name = sp.getString("name_" + i, "الصلاة");
            boolean on = sp.getBoolean("on_" + i, true);
            String mode = sp.getString("mode_" + i, "silent");
            int dur = sp.getInt("dur_" + i, i == 0 ? 35 : 25);

            Intent a = new Intent(context, PrayerAlarmReceiver.class);
            a.putExtra(PrayerAlarmReceiver.EXTRA_TYPE, PrayerAlarmReceiver.TYPE_ADHAN);
            a.putExtra(AdhanService.EXTRA_PRAYER, name);
            a.putExtra(PrayerAlarmReceiver.EXTRA_ADHAN_ON, on);
            a.putExtra(PrayerAlarmReceiver.EXTRA_MODE, mode);
            a.putExtra(PrayerAlarmReceiver.EXTRA_DURATION, dur);
            PendingIntent pi = PendingIntent.getBroadcast(
                    context, 200 + i, a, PendingIntent.FLAG_IMMUTABLE | PendingIntent.FLAG_UPDATE_CURRENT);
            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                    am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pi);
                } else {
                    am.set(AlarmManager.RTC_WAKEUP, at, pi);
                }
            } catch (Exception ignored) { }
        }
    }
}
EOF

cat <<'EOF' > "$ROOT_DIR/app/src/main/java/com/waqar/almuslim/PrayerAlarmReceiver.java"
package com.waqar.almuslim;

import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.os.Build;
import androidx.core.app.NotificationCompat;
import androidx.core.content.ContextCompat;

public class PrayerAlarmReceiver extends BroadcastReceiver {
    public static final String EXTRA_TYPE = "alarm_type";
    public static final String TYPE_ADHAN = "adhan";
    public static final String TYPE_REMINDER = "reminder";
    public static final String EXTRA_ADHAN_ON = "adhan_on";
    public static final String EXTRA_MODE = "ringer_mode";
    public static final String EXTRA_DURATION = "duration_min";

    @Override
    public void onReceive(Context context, Intent intent) {
        String type = intent != null ? intent.getStringExtra(EXTRA_TYPE) : TYPE_ADHAN;
        String prayer = intent != null ? intent.getStringExtra(AdhanService.EXTRA_PRAYER) : "الصلاة";

        if (TYPE_REMINDER.equals(type)) {
            showReminder(context, prayer);
            return;
        }

        Intent svc = new Intent(context, AdhanService.class);
        svc.setAction(AdhanService.ACTION_START_ADHAN);
        svc.putExtra(AdhanService.EXTRA_PRAYER, prayer);
        svc.putExtra(EXTRA_ADHAN_ON, intent == null || intent.getBooleanExtra(EXTRA_ADHAN_ON, true));
        svc.putExtra(EXTRA_MODE, intent != null ? intent.getStringExtra(EXTRA_MODE) : "silent");
        svc.putExtra(EXTRA_DURATION, intent != null ? intent.getIntExtra(EXTRA_DURATION, 25) : 25);
        ContextCompat.startForegroundService(context, svc);
    }

    private void showReminder(Context context, String prayer) {
        NotificationManager nm = (NotificationManager) context.getSystemService(Context.NOTIFICATION_SERVICE);
        if (nm == null) return;
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            NotificationChannel ch = new NotificationChannel(
                    AdhanService.CHANNEL_REMINDER, "تذكير قبل الصلاة", NotificationManager.IMPORTANCE_DEFAULT);
            nm.createNotificationChannel(ch);
        }
        Intent open = new Intent(context, MainActivity.class);
        PendingIntent pi = PendingIntent.getActivity(
                context, 900, open, PendingIntent.FLAG_IMMUTABLE | PendingIntent.FLAG_UPDATE_CURRENT);

        Notification n = new NotificationCompat.Builder(context, AdhanService.CHANNEL_REMINDER)
                .setSmallIcon(android.R.drawable.ic_lock_idle_alarm)
                .setContentTitle("تذكير بالصلاة — وقار المسلم")
                .setContentText("بقي 30 دقيقة على أذان " + prayer)
                .setContentIntent(pi)
                .setAutoCancel(true)
                .setOngoing(false)
                .setPriority(NotificationCompat.PRIORITY_DEFAULT)
                .build();
        nm.notify(1200 + Math.abs(prayer.hashCode() % 50), n);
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
  :root{--bg:#07271f;--card:#0f4234;--card2:#135140;--gold:#d4af37;--gold2:#f5de93;--text:#f8f5ec;--muted:#b4cbc2;}
  *{box-sizing:border-box;-webkit-tap-highlight-color:transparent;}
  body{margin:0;background:radial-gradient(circle at top,#145c48 0%,var(--bg) 60%);color:var(--text);font-family:system-ui,-apple-system,"Segoe UI",Tahoma,sans-serif;min-height:100vh;padding-top:10px;padding-bottom:84px;}
  .header{padding:14px 16px 12px;border-bottom:1px solid rgba(212,175,55,.25);display:flex;align-items:center;justify-content:space-between;gap:8px;}
  .brand-wrap{text-align:right;}
  .brand{font-size:22px;font-weight:800;color:var(--gold2);margin:0;}
  .date-line{font-size:12px;color:var(--muted);margin-top:3px;}
  .about-btn{background:rgba(212,175,55,.15);color:var(--gold2);border:1px solid rgba(212,175,55,.45);border-radius:10px;padding:7px 11px;font-size:12px;font-weight:700;white-space:nowrap;}
  .loc-bar{margin:12px 14px 0;background:var(--card);border:1px solid rgba(212,175,55,.32);border-radius:14px;padding:10px 12px;display:flex;align-items:center;justify-content:space-between;gap:8px;}
  .loc-info{font-size:12px;color:var(--muted);line-height:1.45;}
  .loc-info strong{color:var(--gold2);display:block;font-size:13px;}
  .gps-btn{background:linear-gradient(135deg,var(--gold),var(--gold2));color:#07271f;border:none;border-radius:10px;padding:8px 12px;font-size:12px;font-weight:800;white-space:nowrap;}
  .dnd-bar{margin:8px 14px 0;background:rgba(212,175,55,.12);border:1px solid rgba(212,175,55,.4);border-radius:12px;padding:9px 12px;display:none;align-items:center;justify-content:space-between;gap:8px;font-size:12px;color:var(--gold2);}
  .dnd-bar.show{display:flex;}
  .dnd-btn{background:var(--gold);color:#07271f;border:none;border-radius:8px;padding:6px 10px;font-size:12px;font-weight:800;}
  .hero{margin:10px 14px;background:linear-gradient(135deg,#155c48,#0b352a);border:1px solid rgba(212,175,55,.45);border-radius:16px;padding:12px;text-align:center;}
  .next-label{font-size:12px;color:var(--muted);}
  .next-row{display:flex;align-items:center;justify-content:center;gap:12px;margin-top:2px;}
  .next-name{font-size:22px;font-weight:800;color:var(--gold2);}
  .countdown{font-size:24px;font-weight:800;font-variant-numeric:tabular-nums;direction:ltr;}
  .gates{padding:2px 14px 10px;display:flex;flex-direction:column;gap:10px;}
  .gate{background:var(--card);border:1px solid rgba(212,175,55,.28);border-radius:16px;padding:14px 15px;display:flex;align-items:center;justify-content:space-between;gap:10px;box-shadow:0 4px 14px rgba(0,0,0,.18);}
  .gate.active{border-color:var(--gold2);background:linear-gradient(135deg,#17634d,#0f4234);}
  .gate-title{font-size:18px;font-weight:800;color:var(--text);margin:0 0 4px;}
  .gate-meta{font-size:12px;color:var(--muted);display:flex;flex-wrap:wrap;gap:6px;}
  .badge{background:rgba(212,175,55,.15);color:var(--gold2);border:1px solid rgba(212,175,55,.3);border-radius:999px;padding:2px 8px;font-size:11px;font-weight:700;}
  .badge.off{background:rgba(255,255,255,.07);color:var(--muted);border-color:rgba(255,255,255,.12);}
  .gate-time{font-size:22px;font-weight:800;color:var(--gold2);direction:ltr;font-variant-numeric:tabular-nums;}
  .gate-edit-hint{font-size:11px;color:var(--muted);text-align:center;margin-top:2px;}
  .tab{display:none;}
  .tab.active{display:block;}
  .dhikr-card{margin:10px 14px;background:var(--card);border:1px solid rgba(212,175,55,.25);border-radius:16px;padding:14px;}
  .dhikr-text{font-size:15px;line-height:1.85;margin-bottom:8px;}
  .dhikr-foot{display:flex;justify-content:space-between;align-items:center;}
  .count-pill{background:rgba(212,175,55,.2);color:var(--gold2);padding:5px 13px;border-radius:999px;font-weight:700;font-size:13px;}
  .tasbih-box{text-align:center;padding:20px 14px;}
  .tasbih-btn{width:185px;height:185px;border-radius:999px;background:radial-gradient(circle,#197057,#0c382c);border:4px solid var(--gold);color:var(--gold2);font-size:48px;font-weight:800;box-shadow:0 10px 28px rgba(0,0,0,.35);margin:16px auto;display:flex;align-items:center;justify-content:center;}
  select{width:100%;background:#0b352a;color:var(--text);border:1px solid rgba(212,175,55,.35);border-radius:10px;padding:10px;font-size:14px;font-weight:600;}
  .btn-row{margin:10px 14px;display:flex;gap:10px;}
  button{border:none;border-radius:12px;padding:11px 13px;font-size:14px;font-weight:700;cursor:pointer;}
  .btn-gold{flex:1;background:linear-gradient(135deg,var(--gold),var(--gold2));color:#07271f;}
  .btn-dark{flex:1;background:var(--card);color:var(--text);border:1px solid rgba(212,175,55,.35);}
  .nav{position:fixed;bottom:0;left:0;right:0;background:#06211a;border-top:1px solid rgba(212,175,55,.3);display:flex;height:66px;}
  .nav button{flex:1;background:none;color:var(--muted);border-radius:0;font-size:14px;font-weight:700;}
  .nav button.active{color:var(--gold2);background:rgba(212,175,55,.1);}
  .modal-bg{position:fixed;inset:0;background:rgba(0,0,0,.72);display:none;align-items:flex-end;justify-content:center;z-index:50;}
  .modal-bg.show{display:flex;}
  .modal{width:100%;max-height:92vh;overflow-y:auto;background:#0c382c;border-top:2px solid var(--gold);border-radius:22px 22px 0 0;padding:18px 16px 26px;}
  .modal h2{margin:0 0 14px;color:var(--gold2);font-size:21px;text-align:center;}
  .field{background:#092b22;border:1px solid rgba(212,175,55,.25);border-radius:14px;padding:12px;margin-bottom:11px;}
  .field-label{font-size:13px;color:var(--muted);margin-bottom:8px;display:block;font-weight:700;}
  .stepper{display:flex;align-items:center;justify-content:space-between;gap:10px;}
  .stepper button{background:var(--card2);color:var(--gold2);border:1px solid rgba(212,175,55,.35);padding:8px 16px;font-size:16px;}
  .stepper-val{font-size:20px;font-weight:800;color:var(--gold2);direction:ltr;}
  .mode-row{display:flex;gap:8px;}
  .mode-opt{flex:1;background:var(--card);color:var(--text);border:1px solid rgba(212,175,55,.25);padding:10px 6px;font-size:13px;border-radius:10px;}
  .mode-opt.sel{background:var(--gold);color:#07271f;border-color:var(--gold2);}
  .about-text{font-size:15px;line-height:1.9;color:var(--text);margin:0 0 14px;}
  .sunrise-line{margin:0 14px 6px;font-size:12px;color:var(--muted);text-align:center;}
</style>
</head>
<body>
  <div class="header">
    <div class="brand-wrap">
      <h1 class="brand">وقار المسلم</h1>
      <div class="date-line" id="dateLine"></div>
    </div>
    <button class="about-btn" type="button" onclick="openAbout()">نبذة التطبيق</button>
  </div>

  <div id="tab-prayers" class="tab active">
    <div class="loc-bar">
      <div class="loc-info">
        <strong id="locTitle">الموقع: باتنة (افتراضي)</strong>
        <span id="locSub">فعّل GPS لضبط الوقت تلقائياً لمكانك</span>
      </div>
      <button class="gps-btn" type="button" onclick="detectLocation()">تحديد GPS</button>
    </div>

    <div class="dnd-bar" id="dndBar">
      <span>لتفعيل الصمت التلقائي داخل المسجد، اسمح بصلاحية «عدم الإزعاج»</span>
      <button class="dnd-btn" type="button" onclick="openDnd()">سماح</button>
    </div>

    <div class="hero">
      <div class="next-label">الصلاة القادمة</div>
      <div class="next-row">
        <span class="next-name" id="nextName">—</span>
        <span class="countdown" id="countdown">--:--:--</span>
      </div>
    </div>

    <div class="sunrise-line" id="sunriseLine"></div>
    <div class="gates" id="gatesList"></div>
  </div>

  <div id="tab-adhkar" class="tab">
    <div class="btn-row">
      <button class="btn-gold" type="button" onclick="renderAdhkar('morning')">أذكار الصباح</button>
      <button class="btn-dark" type="button" onclick="renderAdhkar('evening')">أذكار المساء</button>
    </div>
    <div id="adhkarList"></div>
  </div>

  <div id="tab-tasbih" class="tab">
    <div class="tasbih-box">
      <select id="dhikrSelect"></select>
      <div class="tasbih-btn" id="tasbihCount" onclick="incTasbih()">0</div>
      <div class="btn-row">
        <button class="btn-dark" type="button" onclick="resetTasbih()">تصفير العداد</button>
      </div>
    </div>
  </div>

  <nav class="nav">
    <button type="button" class="active" onclick="showTab('prayers',this)">البوابات</button>
    <button type="button" onclick="showTab('adhkar',this)">الأذكار</button>
    <button type="button" onclick="showTab('tasbih',this)">المسبحة</button>
  </nav>

  <div class="modal-bg" id="gateModal">
    <div class="modal">
      <h2 id="mTitle">إعدادات الصلاة</h2>
      <div class="field">
        <span class="field-label">تعديل وقت الأذان يدوياً (دقائق عن الوقت التلقائي)</span>
        <div class="stepper">
          <button type="button" onclick="adjOffset(-1)">-1</button>
          <span class="stepper-val" id="mTimeVal">--:--</span>
          <button type="button" onclick="adjOffset(1)">+1</button>
        </div>
        <div style="text-align:center;margin-top:6px;font-size:12px;color:var(--muted);" id="mOffsetLbl">0 دقيقة</div>
      </div>

      <div class="field">
        <span class="field-label">الأذان في هذه الصلاة</span>
        <div class="mode-row">
          <button type="button" class="mode-opt" id="adhanOnBtn" onclick="setMAdhan(true)">مفعّل</button>
          <button type="button" class="mode-opt" id="adhanOffBtn" onclick="setMAdhan(false)">معطّل</button>
        </div>
      </div>

      <div class="field">
        <span class="field-label">وضع الهاتف بعد الأذان مباشرة</span>
        <div class="mode-row">
          <button type="button" class="mode-opt" id="modeSilent" onclick="setMMode('silent')">صامت</button>
          <button type="button" class="mode-opt" id="modeVibrate" onclick="setMMode('vibrate')">هزاز</button>
          <button type="button" class="mode-opt" id="modeNone" onclick="setMMode('none')">بدون</button>
        </div>
      </div>

      <div class="field">
        <span class="field-label">مدة الصمت / الهزاز بعد الأذان (دقيقة)</span>
        <div class="stepper">
          <button type="button" onclick="adjDur(-5)">-5</button>
          <span class="stepper-val" id="mDurVal">25 د</span>
          <button type="button" onclick="adjDur(5)">+5</button>
        </div>
      </div>

      <div class="btn-row" style="margin:6px 0 0;">
        <button class="btn-gold" type="button" onclick="saveGate()">حفظ والعودة</button>
        <button class="btn-dark" type="button" onclick="testCurrentGate()">اختبار الآن</button>
      </div>
      <div class="btn-row" style="margin:8px 0 0;">
        <button class="btn-dark" type="button" onclick="closeGate()">إلغاء</button>
      </div>
    </div>
  </div>

  <div class="modal-bg" id="aboutModal">
    <div class="modal">
      <h2>نبذة عن تطبيق وقار المسلم</h2>
      <p class="about-text">
        صُمّم تطبيق <strong>وقار المسلم</strong> لحفظ <strong>وقار المسجد وحرمته وخشوع المصلين</strong> أثناء أداء الصلاة، وذلك بتحويل الهاتف تلقائياً إلى وضع <strong>الصامت أو الهزاز</strong> مباشرة بعد الأذان ولمدة يحددها المستخدم (25 دقيقة افتراضياً و35 دقيقة لصلاة الفجر)، ثم إعادة الصوت تلقائياً بعد انتهاء الصلاة.
      </p>
      <p class="about-text">
        يعتمد التطبيق على موقعك الجغرافي المحلي (GPS) والمنطقة الزمنية لهاتفك لحساب مواقيت الصلاة في أي مكان بالعالم دون إنترنت، مع إشعار لطيف قابل للإزالة قبل كل أذان بنصف ساعة.
      </p>
      <button class="btn-gold" style="width:100%;" type="button" onclick="closeAbout()">إغلاق</button>
    </div>
  </div>

<script>
function getStore(k, d){ try{ var v=localStorage.getItem(k); return v===null?d:v; }catch(e){ return d; } }
function setStore(k, v){ try{ localStorage.setItem(k, String(v)); }catch(e){} }

var NAMES = ['الفجر','الظهر','العصر','المغرب','العشاء'];
var DEFAULT_DUR = [35, 25, 25, 25, 25];

var ADHKAR = {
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
var TASBIH_LIST = ['سبحان الله','الحمد لله','الله أكبر','لا إله إلا الله','أستغفر الله العظيم'];

function loadSettings(){
  var raw = getStore('waqar_gates_v2','');
  if(raw){ try{ var p=JSON.parse(raw); if(p && p.length===5) return p; }catch(e){} }
  var arr=[];
  for(var i=0;i<5;i++) arr.push({offset:0, adhanOn:true, mode:'silent', dur:DEFAULT_DUR[i]});
  return arr;
}
var gates = loadSettings();
function saveSettings(){ setStore('waqar_gates_v2', JSON.stringify(gates)); }

function d2r(d){return d*Math.PI/180;}
function r2d(r){return r*180/Math.PI;}
function fixHour(a){return a-24*Math.floor(a/24);}
function two(n){return n<10?'0'+n:String(n);}

function julian(y,m,d){
  if(m<=2){y-=1;m+=12;}
  var A=Math.floor(y/100), B=2-A+Math.floor(A/4);
  return Math.floor(365.25*(y+4716))+Math.floor(30.6001*(m+1))+d+B-1524.5;
}
function sunPos(jd){
  var D=jd-2451545.0;
  var g=(357.529+0.98560028*D)%360;
  var q=(280.459+0.98564736*D)%360;
  var L=(q+1.915*Math.sin(d2r(g))+0.020*Math.sin(d2r(2*g)))%360;
  var e=23.439-0.00000036*D;
  var RA=r2d(Math.atan2(Math.cos(d2r(e))*Math.sin(d2r(L)),Math.cos(d2r(L))))/15;
  var decl=r2d(Math.asin(Math.sin(d2r(e))*Math.sin(d2r(L))));
  var eqt=q/15-fixHour(RA);
  return {decl:decl,eqt:eqt};
}
function calcAuto(date,lat,lng,tz){
  var jd=julian(date.getFullYear(),date.getMonth()+1,date.getDate())-lng/(15*24);
  var sp=sunPos(jd+0.5);
  var noon=fixHour(12+tz-lng/15-sp.eqt);
  function angleTime(ang){
    var x=(-Math.sin(d2r(ang))-Math.sin(d2r(lat))*Math.sin(d2r(sp.decl)))/(Math.cos(d2r(lat))*Math.cos(d2r(sp.decl)));
    if(x>1) x=1; if(x<-1) x=-1;
    return r2d(Math.acos(x))/15;
  }
  var asrAngle=-r2d(Math.atan(1/(1+Math.tan(d2r(Math.abs(lat-sp.decl))))));
  return {
    sunrise: noon-angleTime(0.833),
    prayers: [
      noon-angleTime(18),
      noon,
      noon+angleTime(asrAngle),
      noon+angleTime(0.833),
      noon+angleTime(17)
    ]
  };
}
function fmtMin(totalMin){
  var m=((Math.round(totalMin)%1440)+1440)%1440;
  return two(Math.floor(m/60))+':'+two(m%60);
}
function modeLabel(mode,dur){
  if(mode==='silent') return 'صامت • '+dur+' د';
  if(mode==='vibrate') return 'هزاز • '+dur+' د';
  return 'بدون تغيير';
}

var savedLat=getStore('waqar_lat','');
var savedLng=getStore('waqar_lng','');
var savedCity=getStore('waqar_city','');
var hasSaved=(savedLat!=='' && savedLng!=='');
var userLat=hasSaved?parseFloat(savedLat):35.5559;
var userLng=hasSaved?parseFloat(savedLng):6.1741;
var userCity=savedCity;

function updateLocLabel(){
  var t=document.getElementById('locTitle');
  var s=document.getElementById('locSub');
  if(hasSaved){
    t.textContent=userCity ? ('الموقع: '+userCity) : 'تم تحديد موقعك (GPS)';
    s.textContent=userLat.toFixed(3)+', '+userLng.toFixed(3)+' • التوقيت المحلي التلقائي';
  }else{
    t.textContent='الموقع: افتراضي (باتنة)';
    s.textContent='فعّل GPS من شريط الهاتف ثم اضغط التحديث';
  }
}

window.onNativeLocation=function(lat,lng,city){
  userLat=lat; userLng=lng; hasSaved=true;
  if(city) userCity=city;
  setStore('waqar_lat',lat); setStore('waqar_lng',lng);
  if(city) setStore('waqar_city',city);
  updateLocLabel(); renderGates(); scheduleAll();
};

window.onNativeLocationError=function(msg){
  document.getElementById('locSub').textContent=msg;
};
window.onDndState=function(granted){
  var bar=document.getElementById('dndBar');
  if(bar) bar.className=granted?'dnd-bar':'dnd-bar show';
};
function openDnd(){ try{ if(window.Android) window.Android.openDndSettings(); }catch(e){} }

function detectLocation(){
  document.getElementById('locSub').textContent='جاري تحديد موقعك...';
  try{ if(window.Android && window.Android.requestLocation){ window.Android.requestLocation(); return; } }catch(e){}
  if(navigator.geolocation){
    navigator.geolocation.getCurrentPosition(
      function(p){window.onNativeLocation(p.coords.latitude,p.coords.longitude,'');},
      function(){window.onNativeLocationError('يرجى السماح بصلاحية الموقع');},
      {enableHighAccuracy:false,timeout:12000}
    );
  }
}

function getTodayAuto(){
  var now=new Date();
  var tz=-now.getTimezoneOffset()/60;
  return calcAuto(now,userLat,userLng,tz);
}

var lastScheduleKey='';
function scheduleAll(){
  if(!window.Android || !window.Android.schedulePrayer) return;
  var now=new Date();
  var auto=getTodayAuto();
  for(var i=0;i<5;i++){
    var totalMin=Math.round(auto.prayers[i]*60)+gates[i].offset;
    var target=new Date(now.getFullYear(),now.getMonth(),now.getDate(),Math.floor(totalMin/60),totalMin%60,0,0);
    if(target.getTime()<=now.getTime()){ target.setDate(target.getDate()+1); }
    try{
      window.Android.schedulePrayer(i, target.getTime(), NAMES[i], gates[i].adhanOn, gates[i].mode, gates[i].dur);
    }catch(e){}
  }
}

function renderGates(){
  var now=new Date();
  var auto=getTodayAuto();
  document.getElementById('sunriseLine').textContent='الشروق اليوم: '+fmtMin(auto.sunrise*60);
  var nowSec=now.getHours()*3600+now.getMinutes()*60+now.getSeconds();
  var nextIdx=-1, mins=[];
  for(var i=0;i<5;i++){
    var m=Math.round(auto.prayers[i]*60)+gates[i].offset;
    mins.push(m);
    if(nextIdx<0 && m*60>nowSec) nextIdx=i;
  }
  if(nextIdx<0) nextIdx=0;
  document.getElementById('nextName').textContent=NAMES[nextIdx];
  var diff=mins[nextIdx]*60-nowSec;
  if(diff<0) diff+=86400;
  document.getElementById('countdown').textContent=
    two(Math.floor(diff/3600))+':'+two(Math.floor((diff%3600)/60))+':'+two(diff%60);

  var html='';
  for(var j=0;j<5;j++){
    var g=gates[j];
    var adhanBadge=g.adhanOn?'<span class="badge">الأذان مفعّل</span>':'<span class="badge off">الأذان معطّل</span>';
    var modeBadge='<span class="badge'+(g.mode==='none'?' off':'')+'">'+modeLabel(g.mode,g.dur)+'</span>';
    html+='<div class="gate'+(j===nextIdx?' active':'')+'" onclick="openGate('+j+')">'+
      '<div><div class="gate-title">بوابة '+NAMES[j]+'</div>'+
      '<div class="gate-meta">'+adhanBadge+modeBadge+'</div></div>'+
      '<div><div class="gate-time">'+fmtMin(mins[j])+'</div>'+
      '<div class="gate-edit-hint">اضغط للتعديل</div></div></div>';
  }
  document.getElementById('gatesList').innerHTML=html;

  var sk=now.getDate()+'_'+userLat.toFixed(2)+'_'+userLng.toFixed(2);
  if(sk!==lastScheduleKey){ lastScheduleKey=sk; scheduleAll(); }
}

var editIdx=0, editObj=null, editBaseMin=0;
function openGate(idx){
  editIdx=idx;
  var g=gates[idx];
  editObj={offset:g.offset, adhanOn:g.adhanOn, mode:g.mode, dur:g.dur};
  var auto=getTodayAuto();
  editBaseMin=Math.round(auto.prayers[idx]*60);
  document.getElementById('mTitle').textContent='بوابة صلاة '+NAMES[idx];
  refreshModal();
  document.getElementById('gateModal').className='modal-bg show';
}
function closeGate(){ document.getElementById('gateModal').className='modal-bg'; }
function refreshModal(){
  document.getElementById('mTimeVal').textContent=fmtMin(editBaseMin+editObj.offset);
  var sign=editObj.offset>0?'+':'';
  document.getElementById('mOffsetLbl').textContent='تعديل يدوي: '+sign+editObj.offset+' دقيقة';
  document.getElementById('adhanOnBtn').className='mode-opt'+(editObj.adhanOn?' sel':'');
  document.getElementById('adhanOffBtn').className='mode-opt'+(!editObj.adhanOn?' sel':'');
  document.getElementById('modeSilent').className='mode-opt'+(editObj.mode==='silent'?' sel':'');
  document.getElementById('modeVibrate').className='mode-opt'+(editObj.mode==='vibrate'?' sel':'');
  document.getElementById('modeNone').className='mode-opt'+(editObj.mode==='none'?' sel':'');
  document.getElementById('mDurVal').textContent=editObj.dur+' د';
}
function adjOffset(d){ editObj.offset+=d; refreshModal(); }
function setMAdhan(v){ editObj.adhanOn=v; refreshModal(); }
function setMMode(m){ editObj.mode=m; refreshModal(); }
function adjDur(d){ editObj.dur=Math.max(5,Math.min(120,editObj.dur+d)); refreshModal(); }
function saveGate(){
  gates[editIdx]=editObj;
  saveSettings();
  closeGate();
  renderGates();
  scheduleAll();
}
function testCurrentGate(){
  try{ if(window.Android) window.Android.triggerAdhan(NAMES[editIdx], editObj.mode, editObj.dur); }catch(e){}
}
function openAbout(){ document.getElementById('aboutModal').className='modal-bg show'; }
function closeAbout(){ document.getElementById('aboutModal').className='modal-bg'; }

function updateDate(){
  var now=new Date(), hijri='', greg='';
  try{hijri=new Intl.DateTimeFormat('ar-u-ca-islamic',{day:'numeric',month:'long',year:'numeric'}).format(now);}catch(e){}
  try{greg=now.toLocaleDateString('ar',{weekday:'long',day:'numeric',month:'long',year:'numeric'});}catch(e){greg=now.toDateString();}
  document.getElementById('dateLine').textContent=(hijri?hijri+' • ':'')+greg;
}
function renderAdhkar(kind){
  var list=ADHKAR[kind]||ADHKAR.morning, html='';
  for(var i=0;i<list.length;i++){
    html+='<div class="dhikr-card" onclick="tapDhikr(this)"><div class="dhikr-text">'+list[i].t+'</div><div class="dhikr-foot"><span style="color:var(--muted);font-size:12px;">اضغط للعد</span><span class="count-pill" data-left="'+list[i].c+'">'+list[i].c+'</span></div></div>';
  }
  document.getElementById('adhkarList').innerHTML=html;
}
function tapDhikr(el){
  var p=el.querySelector('.count-pill'), l=parseInt(p.getAttribute('data-left'),10);
  if(l>0){l--;p.setAttribute('data-left',l);p.textContent=l===0?'✓ تم':l;vibe();}
}
function showTab(name,btn){
  var ts=document.querySelectorAll('.tab'); for(var i=0;i<ts.length;i++) ts[i].classList.remove('active');
  document.getElementById('tab-'+name).classList.add('active');
  var bs=document.querySelectorAll('.nav button'); for(var j=0;j<bs.length;j++) bs[j].classList.remove('active');
  btn.classList.add('active');
}
function vibe(){ try{ if(window.Android) window.Android.vibrate(); }catch(e){} }

var tasbih=parseInt(getStore('waqar_tasbih','0'),10)||0;
function incTasbih(){ tasbih++; setStore('waqar_tasbih',tasbih); document.getElementById('tasbihCount').textContent=tasbih; vibe(); }
function resetTasbih(){ tasbih=0; setStore('waqar_tasbih',0); document.getElementById('tasbihCount').textContent=0; }

var dSel=document.getElementById('dhikrSelect');
for(var k=0;k<TASBIH_LIST.length;k++){ var o=document.createElement('option'); o.textContent=TASBIH_LIST[k]; dSel.appendChild(o); }
document.getElementById('tasbihCount').textContent=tasbih;

updateDate();
updateLocLabel();
renderGates();
renderAdhkar('morning');
setInterval(renderGates,1000);
</script>
</body>
</html>
EOF

echo "Generated $ROOT_DIR successfully."
