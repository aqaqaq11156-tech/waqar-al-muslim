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
            Uri uri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_
