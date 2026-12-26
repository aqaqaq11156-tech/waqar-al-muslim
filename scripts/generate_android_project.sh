#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="android_build"
PKG_DIR="$ROOT_DIR/app/src/main/java/com/waqar/almuslim"
RES_DIR="$ROOT_DIR/app/src/main/res/values"
WRAPPER_DIR="$ROOT_DIR/gradle/wrapper"

mkdir -p "$PKG_DIR" "$RES_DIR" "$WRAPPER_DIR"

if [ -f "gradlew" ] && [ -f "gradle/wrapper/gradle-wrapper.jar" ]; then
    cp "gradlew" "$ROOT_DIR/gradlew"
    cp "gradle/wrapper/gradle-wrapper.jar" "$WRAPPER_DIR/gradle-wrapper.jar"
    chmod +x "$ROOT_DIR/gradlew"
fi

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
rootProject.name = "WaqarAlMuslim"
include(":app")
EOF

cat <<'EOF' > "$ROOT_DIR/build.gradle"
plugins {
    id 'com.android.application' version '8.2.2' apply false
}
EOF

cat <<'EOF' > "$ROOT_DIR/gradle/wrapper/gradle-wrapper.properties"
distributionBase=GRADLE_USER_HOME
distributionPath=wrapper/dists
distributionUrl=https\://services.gradle.org/distributions/gradle-8.4-bin.zip
networkTimeout=10000
validateDistributionUrl=true
zipStoreBase=GRADLE_USER_HOME
zipStorePath=wrapper/dists
EOF

cat <<'EOF' > "$ROOT_DIR/app/build.gradle"
plugins {
    id 'com.android.application'
}

android {
    namespace 'com.waqar.almuslim'
    compileSdk 34

    defaultConfig {
        applicationId "com.waqar.almuslim"
        minSdk 23
        targetSdk 34
        versionCode 1
        versionName "1.0"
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
}

dependencies {
    implementation 'androidx.appcompat:appcompat:1.6.1'
    implementation 'androidx.core:core:1.12.0'
    implementation 'androidx.activity:activity:1.8.2'
}
EOF

cat <<'EOF' > "$ROOT_DIR/app/src/main/AndroidManifest.xml"
<manifest xmlns:android="http://schemas.android.com/apk/res/android">

    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
    <uses-permission android:name="android.permission.VIBRATE" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK" />
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />

    <application
        android:label="@string/app_name"
        android:allowBackup="true"
        android:supportsRtl="true"
        android:theme="@style/Theme.AppCompat.Light.NoActionBar">

        <activity
            android:name=".MainActivity"
            android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>

        <receiver
            android:name=".PrayerAlarmReceiver"
            android:exported="false" />

        <service
            android:name=".AdhanService"
            android:exported="false"
            android:foregroundServiceType="mediaPlayback" />
    </application>
</manifest>
EOF

cat <<'EOF' > "$RES_DIR/strings.xml"
<resources>
    <string name="app_name">Waqar AlMuslim</string>
</resources>
EOF

cat <<'EOF' > "$PKG_DIR/PrayerAlarmReceiver.java"
package com.waqar.almuslim;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;

import androidx.core.content.ContextCompat;

public class PrayerAlarmReceiver extends BroadcastReceiver {
    public static final String EXTRA_MODE = "extra_mode";
    public static final String EXTRA_DURATION = "extra_duration";
    public static final String EXTRA_ADHAN_ON = "extra_adhan_on";

    @Override
    public void onReceive(Context context, Intent intent) {
        if (context == null || intent == null) return;
        Intent serviceIntent = new Intent(context, AdhanService.class);
        serviceIntent.setAction(AdhanService.ACTION_START_ADHAN);
        serviceIntent.putExtras(intent);
        ContextCompat.startForegroundService(context, serviceIntent);
    }
}
EOF

cat <<'EOF' > "$PKG_DIR/AdhanService.java"
package com.waqar.almuslim;

import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.app.Service;
import android.content.Context;
import android.content.Intent;
import android.content.pm.ServiceInfo;
import android.media.AudioAttributes;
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
    private int previousRingerMode = -1;
    private boolean ringerChanged = false;

    @Override
    public void onCreate() {
        super.onCreate();
        createChannels();
    }

    @Override
    public int onStartCommand(Intent intent, int flags, int startId) {
        if (intent == null) {
            stopSelf();
            return START_NOT_STICKY;
        }

        String action = intent.getAction();
        if (ACTION_STOP_ADHAN.equals(action) || ACTION_RESTORE_RINGER.equals(action)) {
            stopRingtone();
            restoreNormalRinger();
            ensureForeground("إيقاف التنبيه");
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                stopForeground(Service.STOP_FOREGROUND_REMOVE);
            } else {
                stopForeground(true);
            }
            stopSelf();
            return START_NOT_STICKY;
        }

        String prayer = intent.getStringExtra(EXTRA_PRAYER);
        if (prayer == null || prayer.trim().isEmpty()) {
            prayer = "الصلاة";
        }

        ensureForeground(prayer);

        String mode = intent.getStringExtra(PrayerAlarmReceiver.EXTRA_MODE);
        if ("silent".equals(mode) || "vibrate".equals(mode)) {
            applyRingerMode(mode);
        }

        boolean adhanOn = intent.getBooleanExtra(PrayerAlarmReceiver.EXTRA_ADHAN_ON, true);
        if (adhanOn && ACTION_START_ADHAN.equals(action)) {
            playAdhanSound();
        }
        return START_NOT_STICKY;
    }

    private void ensureForeground(String prayer) {
        Notification notification = buildNotification(prayer);
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(NOTIF_ID, notification, ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK);
        } else {
            startForeground(NOTIF_ID, notification);
        }
    }

    private Notification buildNotification(String prayer) {
        Intent stopIntent = new Intent(this, AdhanService.class);
        stopIntent.setAction(ACTION_STOP_ADHAN);

        int flags = PendingIntent.FLAG_UPDATE_CURRENT;
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            flags |= PendingIntent.FLAG_IMMUTABLE;
        }
        PendingIntent stopPendingIntent = PendingIntent.getService(this, 10, stopIntent, flags);

        return new NotificationCompat.Builder(this, CHANNEL_ADHAN)
                .setContentTitle("الأذان - " + prayer)
                .setContentText("حان وقت الصلاة")
                .setSmallIcon(android.R.drawable.ic_lock_idle_alarm)
                .setOngoing(true)
                .addAction(android.R.drawable.ic_menu_close_clear_cancel, "إيقاف", stopPendingIntent)
                .build();
    }

    private void playAdhanSound() {
        stopRingtone();
        Uri uri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM);
        if (uri == null) uri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION);
        if (uri == null) return;

        ringtone = RingtoneManager.getRingtone(this, uri);
        if (ringtone != null) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                ringtone.setAudioAttributes(new AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_ALARM)
                        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                        .build());
            }
            ringtone.play();
        }
    }

    private void stopRingtone() {
        if (ringtone != null && ringtone.isPlaying()) {
            ringtone.stop();
        }
        ringtone = null;
    }

    private void applyRingerMode(String mode) {
        AudioManager am = (AudioManager) getSystemService(Context.AUDIO_SERVICE);
        if (am == null) return;

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            NotificationManager nm = (NotificationManager) getSystemService(Context.NOTIFICATION_SERVICE);
            if (nm != null && !nm.isNotificationPolicyAccessGranted()) {
                return;
            }
        }

        if (!ringerChanged) {
            previousRingerMode = am.getRingerMode();
            ringerChanged = true;
        }

        if ("silent".equals(mode)) {
            am.setRingerMode(AudioManager.RINGER_MODE_SILENT);
        } else if ("vibrate".equals(mode)) {
            am.setRingerMode(AudioManager.RINGER_MODE_VIBRATE);
        }
    }

    private void restoreNormalRinger() {
        if (!ringerChanged || previousRingerMode == -1) return;
        AudioManager am = (AudioManager) getSystemService(Context.AUDIO_SERVICE);
        if (am != null) {
            try {
                am.setRingerMode(previousRingerMode);
            } catch (SecurityException ignored) {
            }
        }
        ringerChanged = false;
        previousRingerMode = -1;
    }

    private void createChannels() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            NotificationManager nm = (NotificationManager) getSystemService(Context.NOTIFICATION_SERVICE);
            if (nm == null) return;

            nm.createNotificationChannel(new NotificationChannel(
                    CHANNEL_ADHAN, "تنبيه الأذان", NotificationManager.IMPORTANCE_HIGH));
            nm.createNotificationChannel(new NotificationChannel(
                    CHANNEL_REMINDER, "تذكير الصلاة", NotificationManager.IMPORTANCE_DEFAULT));
        }
    }

    @Override
    public void onDestroy() {
        stopRingtone();
        restoreNormalRinger();
        super.onDestroy();
    }

    @Override
    public IBinder onBind(Intent intent) {
        return null;
    }
}
EOF

cat <<'EOF' > "$PKG_DIR/MainActivity.java"
package com.waqar.almuslim;

import android.Manifest;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.content.pm.PackageManager;
import android.os.Build;
import android.os.Bundle;
import android.os.VibrationEffect;
import android.os.Vibrator;
import android.webkit.JavascriptInterface;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;

import androidx.activity.result.ActivityResultLauncher;
import androidx.activity.result.contract.ActivityResultContracts;
import androidx.appcompat.app.AppCompatActivity;
import androidx.core.content.ContextCompat;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

public class MainActivity extends AppCompatActivity {

    private static final String PREFS_NAME = "waqar_prefs";
    private static final String KEY_FIRST_LAUNCH_PERM_ASKED = "first_launch_perm_asked";

    private WebView webView;
    private ActivityResultLauncher<String[]> permissionLauncher;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);

        permissionLauncher = registerForActivityResult(
                new ActivityResultContracts.RequestMultiplePermissions(),
                (Map<String, Boolean> result) -> notifyLocationStatusToWeb()
        );

        webView = new WebView(this);
        setContentView(webView);

        WebSettings settings = webView.getSettings();
        settings.setJavaScriptEnabled(true);
        settings.setDomStorageEnabled(true);
        settings.setGeolocationEnabled(true);
        webView.setWebViewClient(new WebViewClient() {
            @Override
            public void onPageFinished(WebView view, String url) {
                super.onPageFinished(view, url);
                notifyLocationStatusToWeb();
            }
        });
        webView.addJavascriptInterface(new Bridge(), "AndroidBridge");
        webView.loadUrl("about:blank");

        requestInitialPermissionsIfNeeded();
    }

    private void requestInitialPermissionsIfNeeded() {
        SharedPreferences prefs = getSharedPreferences(PREFS_NAME, MODE_PRIVATE);
        boolean alreadyAsked = prefs.getBoolean(KEY_FIRST_LAUNCH_PERM_ASKED, false);

        List<String> needed = new ArrayList<>();
        if (ContextCompat.checkSelfPermission(this, Manifest.permission.ACCESS_FINE_LOCATION)
                != PackageManager.PERMISSION_GRANTED) {
            needed.add(Manifest.permission.ACCESS_FINE_LOCATION);
        }
        if (ContextCompat.checkSelfPermission(this, Manifest.permission.ACCESS_COARSE_LOCATION)
                != PackageManager.PERMISSION_GRANTED) {
            needed.add(Manifest.permission.ACCESS_COARSE_LOCATION);
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU
                && ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS)
                != PackageManager.PERMISSION_GRANTED) {
            needed.add(Manifest.permission.POST_NOTIFICATIONS);
        }

        if (!alreadyAsked && !needed.isEmpty()) {
            prefs.edit().putBoolean(KEY_FIRST_LAUNCH_PERM_ASKED, true).apply();
            permissionLauncher.launch(needed.toArray(new String[0]));
        } else {
            notifyLocationStatusToWeb();
        }
    }

    private boolean isLocationGranted() {
        return ContextCompat.checkSelfPermission(this, Manifest.permission.ACCESS_FINE_LOCATION)
                == PackageManager.PERMISSION_GRANTED
                || ContextCompat.checkSelfPermission(this, Manifest.permission.ACCESS_COARSE_LOCATION)
                == PackageManager.PERMISSION_GRANTED;
    }

    private void notifyLocationStatusToWeb() {
        if (webView == null) return;
        boolean granted = isLocationGranted();
        String js = "if (window.onAndroidLocationPermission) { window.onAndroidLocationPermission(" + granted + "); }";
        webView.post(() -> webView.evaluateJavascript(js, null));
    }

    public class Bridge {
        @JavascriptInterface
        public void requestLocationPermission() {
            runOnUiThread(() -> {
                List<String> needed = new ArrayList<>();
                needed.add(Manifest.permission.ACCESS_FINE_LOCATION);
                needed.add(Manifest.permission.ACCESS_COARSE_LOCATION);
                permissionLauncher.launch(needed.toArray(new String[0]));
            });
        }

        @JavascriptInterface
        public boolean hasLocationPermission() {
            return isLocationGranted();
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
