#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="android_build"
TIMESTAMP="$(date +%Y%m%d_%H%M%S)"

# 1. Safe backup of existing project and workflow files before any modification
if [ -d "$ROOT_DIR" ]; then
  cp -r "$ROOT_DIR" "${ROOT_DIR}_backup_${TIMESTAMP}"
  echo "Backup created: ${ROOT_DIR}_backup_${TIMESTAMP}"
fi
if [ -f ".github/workflows/android.yml" ]; then
  mkdir -p ".backup_${TIMESTAMP}"
  cp ".github/workflows/android.yml" ".backup_${TIMESTAMP}/android.yml"
fi
if [ -f "README.md" ]; then
  mkdir -p ".backup_${TIMESTAMP}"
  cp "README.md" ".backup_${TIMESTAMP}/README.md"
fi

mkdir -p \
  "$ROOT_DIR/gradle/wrapper" \
  "$ROOT_DIR/app/src/main/java/com/waqar/almuslim" \
  "$ROOT_DIR/app/src/main/res/layout" \
  "$ROOT_DIR/app/src/main/res/values" \
  "$ROOT_DIR/app/src/main/res/drawable" \
  "$ROOT_DIR/app/src/main/res/raw" \
  "$ROOT_DIR/app/src/main/res/mipmap-anydpi-v26" \
  "$ROOT_DIR/app/src/main/res/mipmap-mdpi" \
  "$ROOT_DIR/app/src/main/res/mipmap-hdpi" \
  "$ROOT_DIR/app/src/main/res/mipmap-xhdpi" \
  "$ROOT_DIR/app/src/main/res/mipmap-xxhdpi" \
  "$ROOT_DIR/app/src/main/res/mipmap-xxxhdpi" \
  "$ROOT_DIR/app/src/test/java/com/waqar/almuslim" \
  ".github/workflows" \
  "assets/audio"

# 2. Genuine Adhan audio copy (never generate synthetic tones)
rm -f "$ROOT_DIR/app/src/main/res/raw/adhan."*
if [ -s "assets/audio/adhan.mp3" ]; then
  cp "assets/audio/adhan.mp3" "$ROOT_DIR/app/src/main/res/raw/adhan.mp3"
  echo "Copied genuine Adhan audio: assets/audio/adhan.mp3"
elif [ -s "assets/audio/adhan.ogg" ]; then
  cp "assets/audio/adhan.ogg" "$ROOT_DIR/app/src/main/res/raw/adhan.ogg"
  echo "Copied genuine Adhan audio: assets/audio/adhan.ogg"
else
  echo "NOTICE: No genuine Adhan recording found at assets/audio/adhan.mp3 (or .ogg)."
  echo "Project compiles cleanly without errors; add your licensed Adhan file to assets/audio/adhan.mp3 and rebuild."
fi

cat <<'EOF' > "assets/audio/README.txt"
ضع تسجيل الأذان الصوتي الحقيقي الذي تملك حق استخدامه في هذا المجلد باسم:
adhan.mp3
أو
adhan.ogg
ثم أعد تشغيل scripts/generate_android_project.sh أو ادفع التغيير إلى GitHub.
EOF

cat <<'EOF' > "$ROOT_DIR/gradle/wrapper/gradle-wrapper.properties"
distributionBase=GRADLE_USER_HOME
distributionPath=wrapper/dists
distributionUrl=https\://services.gradle.org/distributions/gradle-8.7-bin.zip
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
    id 'com.android.application' version '8.6.1' apply false
}
EOF

cat <<'EOF' > "$ROOT_DIR/app/build.gradle"
plugins {
    id 'com.android.application'
}

android {
    namespace 'com.waqar.almuslim'
    compileSdk 35

    defaultConfig {
        applicationId 'com.waqar.almuslim'
        minSdk 23
        targetSdk 35
        versionCode 12
        versionName '2.7'
        buildConfigField "String", "WEBSITE_URL", "\"[WEBSITE_URL]\""
    }

    buildFeatures {
        buildConfig true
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
    implementation 'androidx.appcompat:appcompat:1.7.0'
    implementation 'androidx.core:core:1.13.1'
    testImplementation 'junit:junit:4.13.2'
}
EOF

cat <<'EOF' > "$ROOT_DIR/app/proguard-rules.pro"
# ProGuard rules
EOF

cat <<'EOF' > "$ROOT_DIR/app/src/main/res/values/strings.xml"
<resources>
    <string name="app_name">وقار المسلم</string>
</resources>
EOF

cat <<'EOF' > "$ROOT_DIR/app/src/main/res/values/themes.xml"
<resources>
    <style name="Theme.WaqarAlMuslim" parent="Theme.AppCompat.DayNight.NoActionBar">
        <item name="android:statusBarColor">#082C23</item>
        <item name="android:navigationBarColor">#082C23</item>
    </style>
</resources>
EOF

cat <<'EOF' > "$ROOT_DIR/app/src/main/res/drawable/ic_launcher_background.xml"
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="108"
    android:viewportHeight="108">
    <path android:fillColor="#082C23" android:pathData="M0,0h108v108h-108z"/>
    <path android:fillColor="#124E3E" android:pathData="M54,10L98,54L54,98L10,54Z"/>
    <path android:fillColor="#0D3B2F" android:pathData="M54,18L90,54L54,90L18,54Z"/>
</vector>
EOF

cat <<'EOF' > "$ROOT_DIR/app/src/main/res/drawable/ic_launcher_foreground.xml"
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="108"
    android:viewportHeight="108">
    <path
        android:fillColor="#D4AF37"
        android:pathData="M54,26C39,26 28,37 28,52C28,67 39,78 54,78C61,78 67,75 72,71C64,73 56,69 52,62C47,53 50,41 59,36C63,34 67,33 71,34C66,29 60,26 54,26Z"/>
</vector>
EOF

# Legacy launcher icons for Android 6.0 - 7.1 (API 23-25) across all density buckets
for DENSITY_DIR in mipmap-mdpi mipmap-hdpi mipmap-xhdpi mipmap-xxhdpi mipmap-xxxhdpi; do
  cat <<'EOF' > "$ROOT_DIR/app/src/main/res/${DENSITY_DIR}/ic_launcher.xml"
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="48dp"
    android:height="48dp"
    android:viewportWidth="108"
    android:viewportHeight="108">
    <path android:fillColor="#082C23" android:pathData="M0,0h108v108h-108z"/>
    <path android:fillColor="#124E3E" android:pathData="M54,10L98,54L54,98L10,54Z"/>
    <path
        android:fillColor="#D4AF37"
        android:pathData="M54,26C39,26 28,37 28,52C28,67 39,78 54,78C61,78 67,75 72,71C64,73 56,69 52,62C47,53 50,41 59,36C63,34 67,33 71,34C66,29 60,26 54,26Z"/>
</vector>
EOF
  cp "$ROOT_DIR/app/src/main/res/${DENSITY_DIR}/ic_launcher.xml" "$ROOT_DIR/app/src/main/res/${DENSITY_DIR}/ic_launcher_round.xml"
done

cat <<'EOF' > "$ROOT_DIR/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml"
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@drawable/ic_launcher_background"/>
    <foreground android:drawable="@drawable/ic_launcher_foreground"/>
</adaptive-icon>
EOF

cat <<'EOF' > "$ROOT_DIR/app/src/main/res/mipmap-anydpi-v26/ic_launcher_round.xml"
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@drawable/ic_launcher_background"/>
    <foreground android:drawable="@drawable/ic_launcher_foreground"/>
</adaptive-icon>
EOF

cat <<'EOF' > "$ROOT_DIR/app/src/main/res/drawable/bg_card.xml"
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#104637"/>
    <corners android:radius="16dp"/>
    <stroke android:width="1dp" android:color="#55D4AF37"/>
</shape>
EOF

cat <<'EOF' > "$ROOT_DIR/app/src/main/res/drawable/bg_gold_btn.xml"
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <gradient android:startColor="#D4AF37" android:endColor="#F4DC8C" android:angle="45"/>
    <corners android:radius="12dp"/>
</shape>
EOF

cat <<'EOF' > "$ROOT_DIR/app/src/main/res/drawable/ic_compass_needle.xml"
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="72dp"
    android:height="72dp"
    android:viewportWidth="72"
    android:viewportHeight="72">
    <path android:fillColor="#D4AF37" android:pathData="M36,6L44,36L36,32L28,36Z"/>
    <path android:fillColor="#55F8F5EC" android:pathData="M36,66L44,36L36,40L28,36Z"/>
</vector>
EOF

cat <<'EOF' > "$ROOT_DIR/app/src/main/res/layout/activity_main.xml"
<?xml version="1.0" encoding="utf-8"?>
<FrameLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="#082C23"
    android:layoutDirection="rtl">

    <!-- Mandatory GPS Gate Screen -->
    <LinearLayout
        android:id="@+id/gateContainer"
        android:layout_width="match_parent"
        android:layout_height="match_parent"
        android:gravity="center"
        android:orientation="vertical"
        android:padding="24dp">

        <TextView
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:text="وقار المسلم"
            android:textColor="#F4DC8C"
            android:textSize="30sp"
            android:textStyle="bold" />

        <ProgressBar
            android:id="@+id/gateProgress"
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:layout_marginTop="20dp" />

        <TextView
            android:id="@+id/gateStatusText"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:layout_marginTop="16dp"
            android:gravity="center"
            android:lineSpacingExtra="5dp"
            android:text="جاري التحقق من خدمة الموقع والصلاحيات..."
            android:textColor="#F8F5EC"
            android:textSize="16sp" />

        <Button
            android:id="@+id/btnRetryGate"
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:layout_marginTop="18dp"
            android:background="@drawable/bg_gold_btn"
            android:paddingLeft="24dp"
            android:paddingRight="24dp"
            android:text="إعادة المحاولة"
            android:textColor="#082C23"
            android:textStyle="bold"
            android:visibility="gone" />
    </LinearLayout>

    <!-- Main Native Dashboard -->
    <ScrollView
        android:id="@+id/mainDashboard"
        android:layout_width="match_parent"
        android:layout_height="match_parent"
        android:visibility="gone">

        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:orientation="vertical"
            android:padding="16dp">

            <TextView
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:gravity="center"
                android:text="وقار المسلم"
                android:textColor="#F4DC8C"
                android:textSize="26sp"
                android:textStyle="bold" />

            <TextView
                android:id="@+id/tvHijriDate"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="4dp"
                android:gravity="center"
                android:textColor="#F4DC8C"
                android:textSize="14sp"
                android:textStyle="bold" />

            <TextView
                android:id="@+id/tvGregDate"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="2dp"
                android:gravity="center"
                android:textColor="#B9CFC6"
                android:textSize="13sp" />

            <!-- Location & Calculation Methods -->
            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="12dp"
                android:background="@drawable/bg_card"
                android:orientation="vertical"
                android:padding="14dp">

                <TextView
                    android:id="@+id/tvLocation"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:textColor="#F4DC8C"
                    android:textSize="14sp"
                    android:textStyle="bold" />

                <Spinner
                    android:id="@+id/spinnerMethod"
                    android:layout_width="match_parent"
                    android:layout_height="44dp"
                    android:layout_marginTop="8dp" />

                <Spinner
                    android:id="@+id/spinnerAsr"
                    android:layout_width="match_parent"
                    android:layout_height="44dp"
                    android:layout_marginTop="6dp" />
            </LinearLayout>

            <!-- Next Prayer Hero -->
            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="12dp"
                android:background="@drawable/bg_card"
                android:gravity="center"
                android:orientation="vertical"
                android:padding="16dp">

                <TextView
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:text="الصلاة القادمة"
                    android:textColor="#B9CFC6"
                    android:textSize="13sp" />

                <TextView
                    android:id="@+id/tvNextPrayer"
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="4dp"
                    android:textColor="#F4DC8C"
                    android:textSize="24sp"
                    android:textStyle="bold" />

                <TextView
                    android:id="@+id/tvCountdown"
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="4dp"
                    android:textColor="#F8F5EC"
                    android:textSize="28sp"
                    android:textStyle="bold" />

                <TextView
                    android:id="@+id/tvAlarmStatus"
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="6dp"
                    android:textColor="#B9CFC6"
                    android:textSize="12sp" />
            </LinearLayout>

            <!-- Interactive Prayer Times List -->
            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="12dp"
                android:background="@drawable/bg_card"
                android:orientation="vertical"
                android:padding="12dp">

                <TextView
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:paddingBottom="6dp"
                    android:text="مواقيت الصلاة (اضغط على أي صلاة لضبط إعداداتها)"
                    android:textColor="#B9CFC6"
                    android:textSize="12sp" />

                <LinearLayout
                    android:id="@+id/prayerTimesContainer"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:orientation="vertical" />

                <LinearLayout
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="8dp"
                    android:orientation="horizontal">

                    <Button
                        android:id="@+id/btnTestAdhan"
                        android:layout_width="0dp"
                        android:layout_height="44dp"
                        android:layout_weight="1"
                        android:background="@drawable/bg_gold_btn"
                        android:text="تجربة الأذان"
                        android:textColor="#082C23"
                        android:textStyle="bold" />

                    <Button
                        android:id="@+id/btnStopAdhan"
                        android:layout_width="0dp"
                        android:layout_height="44dp"
                        android:layout_marginRight="8dp"
                        android:layout_weight="1"
                        android:text="إيقاف الأذان" />
                </LinearLayout>
            </LinearLayout>

            <!-- Daily Quran Verse -->
            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="12dp"
                android:background="@drawable/bg_card"
                android:orientation="vertical"
                android:padding="14dp">

                <LinearLayout
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:gravity="center_vertical"
                    android:orientation="horizontal">

                    <TextView
                        android:layout_width="0dp"
                        android:layout_height="wrap_content"
                        android:layout_weight="1"
                        android:text="آية اليوم"
                        android:textColor="#F4DC8C"
                        android:textSize="15sp"
                        android:textStyle="bold" />

                    <Button
                        android:id="@+id/btnCopyVerse"
                        android:layout_width="wrap_content"
                        android:layout_height="38dp"
                        android:text="نسخ الآية"
                        android:textSize="12sp" />
                </LinearLayout>

                <TextView
                    android:id="@+id/tvDailyVerse"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="8dp"
                    android:lineSpacingExtra="5dp"
                    android:textColor="#F8F5EC"
                    android:textSize="16sp" />
            </LinearLayout>

            <!-- Live Qibla Compass -->
            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="12dp"
                android:background="@drawable/bg_card"
                android:gravity="center"
                android:orientation="vertical"
                android:padding="14dp">

                <TextView
                    android:id="@+id/tvQibla"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:gravity="center"
                    android:textColor="#F4DC8C"
                    android:textSize="15sp"
                    android:textStyle="bold" />

                <ImageView
                    android:id="@+id/ivCompassNeedle"
                    android:layout_width="80dp"
                    android:layout_height="80dp"
                    android:layout_marginTop="8dp"
                    android:contentDescription="بوصلة القبلة"
                    android:src="@drawable/ic_compass_needle" />

                <TextView
                    android:id="@+id/tvCompassStatus"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="4dp"
                    android:gravity="center"
                    android:textColor="#B9CFC6"
                    android:textSize="12sp" />
            </LinearLayout>

            <!-- Tasbih Card -->
            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="12dp"
                android:background="@drawable/bg_card"
                android:orientation="vertical"
                android:padding="14dp">

                <Spinner
                    android:id="@+id/spinnerTasbih"
                    android:layout_width="match_parent"
                    android:layout_height="44dp" />

                <LinearLayout
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="10dp"
                    android:gravity="center_vertical"
                    android:orientation="horizontal">

                    <Button
                        android:id="@+id/btnTasbih"
                        android:layout_width="0dp"
                        android:layout_height="52dp"
                        android:layout_weight="1"
                        android:background="@drawable/bg_gold_btn"
                        android:text="0"
                        android:textColor="#082C23"
                        android:textSize="20sp"
                        android:textStyle="bold" />

                    <Button
                        android:id="@+id/btnResetTasbih"
                        android:layout_width="wrap_content"
                        android:layout_height="52dp"
                        android:layout_marginRight="8dp"
                        android:text="تصفير" />
                </LinearLayout>
            </LinearLayout>

            <!-- Navigation & Utility Buttons -->
            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="12dp"
                android:orientation="horizontal">

                <Button
                    android:id="@+id/btnAdhkar"
                    android:layout_width="0dp"
                    android:layout_height="48dp"
                    android:layout_weight="1"
                    android:text="الأذكار" />

                <Button
                    android:id="@+id/btnPhoneSettings"
                    android:layout_width="0dp"
                    android:layout_height="48dp"
                    android:layout_marginRight="8dp"
                    android:layout_weight="1"
                    android:text="إعدادات الهاتف" />
            </LinearLayout>

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="8dp"
                android:orientation="horizontal">

                <Button
                    android:id="@+id/btnAbout"
                    android:layout_width="0dp"
                    android:layout_height="48dp"
                    android:layout_weight="1"
                    android:text="نبذة عن التطبيق" />

                <Button
                    android:id="@+id/btnVisitWebsite"
                    android:layout_width="0dp"
                    android:layout_height="48dp"
                    android:layout_marginRight="8dp"
                    android:layout_weight="1"
                    android:background="@drawable/bg_gold_btn"
                    android:text="زيارة الموقع"
                    android:textColor="#082C23"
                    android:textStyle="bold" />
            </LinearLayout>
        </LinearLayout>
    </ScrollView>
</FrameLayout>
EOF

cat <<'EOF' > "$ROOT_DIR/app/src/main/AndroidManifest.xml"
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />
    <uses-permission android:name="android.permission.WAKE_LOCK" />
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK" />
    <uses-permission android:name="android.permission.VIBRATE" />
    <uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM" />
    <uses-permission android:name="android.permission.ACCESS_NOTIFICATION_POLICY" />

    <application
        android:icon="@mipmap/ic_launcher"
        android:roundIcon="@mipmap/ic_launcher_round"
        android:label="@string/app_name"
        android:theme="@style/Theme.WaqarAlMuslim">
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
                <action android:name="android.intent.action.TIME_SET" />
                <action android:name="android.intent.action.TIMEZONE_CHANGED" />
                <action android:name="android.intent.action.DATE_CHANGED" />
                <action android:name="android.intent.action.LOCALE_CHANGED" />
            </intent-filter>
        </receiver>

        <receiver
            android:name=".PrayerAlarmReceiver"
            android:exported="false" />
    </application>
</manifest>
EOF

cat <<'EOF' > "$ROOT_DIR/app/src/main/java/com/waqar/almuslim/DndStateManager.java"
package com.waqar.almuslim;

import android.app.AlarmManager;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.os.Build;

public class DndStateManager {
    private static final String PREFS = "waqar_dnd_state";
    private static final String KEY_ACTIVE = "dnd_managed_active";
    private static final String KEY_PREV_FILTER = "dnd_prev_filter";
    private static final String KEY_RESTORE_AT = "dnd_restore_at";
    private static final int REQ_RESTORE = 399;

    public static void enableManagedSilence(Context context, int minutes) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M || minutes <= 0) return;
        NotificationManager nm = (NotificationManager) context.getSystemService(Context.NOTIFICATION_SERVICE);
        if (nm == null || !nm.isNotificationPolicyAccessGranted()) return;

        SharedPreferences prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE);
        int current = nm.getCurrentInterruptionFilter();
        int prevToSave = prefs.getBoolean(KEY_ACTIVE, false)
                ? prefs.getInt(KEY_PREV_FILTER, current)
                : current;

        long restoreAt = System.currentTimeMillis() + (minutes * 60_000L);
        prefs.edit()
                .putBoolean(KEY_ACTIVE, true)
                .putInt(KEY_PREV_FILTER, prevToSave)
                .putLong(KEY_RESTORE_AT, restoreAt)
                .apply();

        nm.setInterruptionFilter(NotificationManager.INTERRUPTION_FILTER_PRIORITY);
        scheduleRestoreAlarm(context, restoreAt);
    }

    public static void restoreIfManaged(Context context) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return;
        SharedPreferences prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE);
        if (!prefs.getBoolean(KEY_ACTIVE, false)) return;

        int prevFilter = prefs.getInt(KEY_PREV_FILTER, NotificationManager.INTERRUPTION_FILTER_ALL);
        prefs.edit()
                .putBoolean(KEY_ACTIVE, false)
                .remove(KEY_PREV_FILTER)
                .remove(KEY_RESTORE_AT)
                .apply();

        cancelRestoreAlarm(context);

        NotificationManager nm = (NotificationManager) context.getSystemService(Context.NOTIFICATION_SERVICE);
        if (nm != null && nm.isNotificationPolicyAccessGranted()) {
            // Only restore if the user has not manually changed DND away from our priority state
            if (nm.getCurrentInterruptionFilter() == NotificationManager.INTERRUPTION_FILTER_PRIORITY) {
                nm.setInterruptionFilter(prevFilter);
            }
        }
    }

    public static void checkPendingRestoreOnBootOrLaunch(Context context) {
        SharedPreferences prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE);
        if (!prefs.getBoolean(KEY_ACTIVE, false)) return;
        long restoreAt = prefs.getLong(KEY_RESTORE_AT, 0L);
        if (System.currentTimeMillis() >= restoreAt) {
            restoreIfManaged(context);
        } else {
            scheduleRestoreAlarm(context, restoreAt);
        }
    }

    private static void scheduleRestoreAlarm(Context context, long triggerAtMs) {
        AlarmManager am = (AlarmManager) context.getSystemService(Context.ALARM_SERVICE);
        if (am == null) return;
        Intent intent = new Intent(context, PrayerAlarmReceiver.class);
        intent.setAction(PrayerAlarmReceiver.ACTION_RESTORE_DND);
        PendingIntent pi = PendingIntent.getBroadcast(
                context, REQ_RESTORE, intent, PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && !am.canScheduleExactAlarms()) {
            am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAtMs, pi);
        } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAtMs, pi);
        } else {
            am.setExact(AlarmManager.RTC_WAKEUP, triggerAtMs, pi);
        }
    }

    private static void cancelRestoreAlarm(Context context) {
        AlarmManager am = (AlarmManager) context.getSystemService(Context.ALARM_SERVICE);
        if (am == null) return;
        Intent intent = new Intent(context, PrayerAlarmReceiver.class);
        intent.setAction(PrayerAlarmReceiver.ACTION_RESTORE_DND);
        PendingIntent pi = PendingIntent.getBroadcast(
                context, REQ_RESTORE, intent, PendingIntent.FLAG_NO_CREATE | PendingIntent.FLAG_IMMUTABLE);
        if (pi != null) {
            am.cancel(pi);
            pi.cancel();
        }
    }
}
EOF

cat <<'EOF' > "$ROOT_DIR/app/src/main/java/com/waqar/almuslim/LocationPermissionManager.java"
package com.waqar.almuslim;

import android.Manifest;
import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.location.LocationManager;
import android.net.Uri;
import android.os.Build;
import android.provider.Settings;
import androidx.core.app.ActivityCompat;
import androidx.core.content.ContextCompat;

public class LocationPermissionManager {
    public static final int REQ_LOCATION = 201;

    public static boolean isLocationServiceEnabled(Context context) {
        LocationManager lm = (LocationManager) context.getSystemService(Context.LOCATION_SERVICE);
        if (lm == null) return false;
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                return lm.isLocationEnabled();
            }
            return lm.isProviderEnabled(LocationManager.GPS_PROVIDER)
                    || lm.isProviderEnabled(LocationManager.NETWORK_PROVIDER);
        } catch (Exception e) {
            return false;
        }
    }

    public static boolean hasPreciseLocation(Context context) {
        return ContextCompat.checkSelfPermission(context, Manifest.permission.ACCESS_FINE_LOCATION)
                == PackageManager.PERMISSION_GRANTED;
    }

    public static boolean hasApproximateOnly(Context context) {
        boolean coarse = ContextCompat.checkSelfPermission(context, Manifest.permission.ACCESS_COARSE_LOCATION)
                == PackageManager.PERMISSION_GRANTED;
        return coarse && !hasPreciseLocation(context);
    }

    public static void requestLocationPermissions(Activity activity) {
        ActivityCompat.requestPermissions(
                activity,
                new String[]{
                        Manifest.permission.ACCESS_FINE_LOCATION,
                        Manifest.permission.ACCESS_COARSE_LOCATION
                },
                REQ_LOCATION
        );
    }

    public static void openLocationSettings(Context context) {
        try {
            Intent intent = new Intent(Settings.ACTION_LOCATION_SOURCE_SETTINGS);
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            context.startActivity(intent);
        } catch (Exception e) {
            Intent fallback = new Intent(Settings.ACTION_SETTINGS);
            fallback.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            context.startActivity(fallback);
        }
    }

    public static void openAppPermissionSettings(Context context) {
        Intent intent = new Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS);
        intent.setData(Uri.fromParts("package", context.getPackageName(), null));
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
        context.startActivity(intent);
    }
}
EOF

cat <<'EOF' > "$ROOT_DIR/app/src/main/java/com/waqar/almuslim/LocationRepository.java"
package com.waqar.almuslim;

import android.annotation.SuppressLint;
import android.content.Context;
import android.location.Location;
import android.location.LocationListener;
import android.location.LocationManager;
import android.os.Build;
import android.os.CancellationSignal;
import android.os.Handler;
import android.os.Looper;
import androidx.annotation.NonNull;
import androidx.core.content.ContextCompat;
import java.util.concurrent.atomic.AtomicBoolean;

public class LocationRepository {
    public interface Callback {
        void onLocationAcquired(Location location);
        void onLocationFailed(String errorMessage);
    }

    private static final AtomicBoolean IN_FLIGHT = new AtomicBoolean(false);
    private static CancellationSignal activeCancellationSignal;
    private static LocationListener activeLegacyListener;
    private static LocationManager activeLocationManager;

    public static void cancelOngoing() {
        if (activeCancellationSignal != null) {
            try {
                activeCancellationSignal.cancel();
            } catch (Exception ignored) { }
            activeCancellationSignal = null;
        }
        if (activeLocationManager != null && activeLegacyListener != null) {
            try {
                activeLocationManager.removeUpdates(activeLegacyListener);
            } catch (Exception ignored) { }
            activeLegacyListener = null;
            activeLocationManager = null;
        }
        IN_FLIGHT.set(false);
    }

    @SuppressLint("MissingPermission")
    public static void acquireFreshCurrentLocation(Context context, Callback callback) {
        if (!LocationPermissionManager.isLocationServiceEnabled(context)
                || !LocationPermissionManager.hasPreciseLocation(context)) {
            callback.onLocationFailed("تعذر تحديد موقعك الحالي. تحقق من تشغيل الموقع وصلاحيات التطبيق ثم أعد المحاولة.");
            return;
        }

        if (!IN_FLIGHT.compareAndSet(false, true)) {
            return;
        }

        LocationManager lm = (LocationManager) context.getSystemService(Context.LOCATION_SERVICE);
        if (lm == null) {
            IN_FLIGHT.set(false);
            callback.onLocationFailed("تعذر تحديد موقعك الحالي. تحقق من تشغيل الموقع وصلاحيات التطبيق ثم أعد المحاولة.");
            return;
        }

        String provider = lm.isProviderEnabled(LocationManager.GPS_PROVIDER)
                ? LocationManager.GPS_PROVIDER
                : (lm.isProviderEnabled(LocationManager.NETWORK_PROVIDER) ? LocationManager.NETWORK_PROVIDER : null);

        if (provider == null) {
            IN_FLIGHT.set(false);
            callback.onLocationFailed("تعذر تحديد موقعك الحالي. تحقق من تشغيل الموقع وصلاحيات التطبيق ثم أعد المحاولة.");
            return;
        }

        final Handler timeoutHandler = new Handler(Looper.getMainLooper());
        final AtomicBoolean completed = new AtomicBoolean(false);

        Runnable timeoutTask = () -> {
            if (completed.compareAndSet(false, true)) {
                cancelOngoing();
                callback.onLocationFailed("تعذر تحديد موقعك الحالي. تحقق من تشغيل الموقع وصلاحيات التطبيق ثم أعد المحاولة.");
            }
        };
        timeoutHandler.postDelayed(timeoutTask, 15000L);

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            try {
                activeCancellationSignal = new CancellationSignal();
                lm.getCurrentLocation(provider, activeCancellationSignal, ContextCompat.getMainExecutor(context), location -> {
                    if (completed.compareAndSet(false, true)) {
                        timeoutHandler.removeCallbacks(timeoutTask);
                        activeCancellationSignal = null;
                        IN_FLIGHT.set(false);
                        if (location != null) {
                            callback.onLocationAcquired(location);
                        } else {
                            callback.onLocationFailed("تعذر تحديد موقعك الحالي. تحقق من تشغيل الموقع وصلاحيات التطبيق ثم أعد المحاولة.");
                        }
                    }
                });
            } catch (Exception e) {
                if (completed.compareAndSet(false, true)) {
                    timeoutHandler.removeCallbacks(timeoutTask);
                    cancelOngoing();
                    callback.onLocationFailed("تعذر تحديد موقعك الحالي. تحقق من تشغيل الموقع وصلاحيات التطبيق ثم أعد المحاولة.");
                }
            }
        } else {
            try {
                activeLocationManager = lm;
                activeLegacyListener = new LocationListener() {
                    @Override
                    public void onLocationChanged(@NonNull Location location) {
                        if (completed.compareAndSet(false, true)) {
                            timeoutHandler.removeCallbacks(timeoutTask);
                            activeLegacyListener = null;
                            activeLocationManager = null;
                            IN_FLIGHT.set(false);
                            callback.onLocationAcquired(location);
                        }
                    }
                };
                lm.requestSingleUpdate(provider, activeLegacyListener, Looper.getMainLooper());
            } catch (Exception e) {
                if (completed.compareAndSet(false, true)) {
                    timeoutHandler.removeCallbacks(timeoutTask);
                    cancelOngoing();
                    callback.onLocationFailed("تعذر تحديد موقعك الحالي. تحقق من تشغيل الموقع وصلاحيات التطبيق ثم أعد المحاولة.");
                }
            }
        }
    }
}
EOF

cat <<'EOF' > "$ROOT_DIR/app/src/main/java/com/waqar/almuslim/PrayerTimesCalculator.java"
package com.waqar.almuslim;

import java.util.Calendar;
import java.util.LinkedHashMap;
import java.util.Locale;
import java.util.Map;

public class PrayerTimesCalculator {
    public enum Method {
        MWL("رابطة العالم الإسلامي", 18.0, 17.0, 0),
        ALGERIA("وزارة الشؤون الدينية (الجزائر / المغرب العربي)", 18.0, 17.0, 0),
        EGYPT("الهيئة المصرية العامة للمساحة", 19.5, 17.5, 0),
        MAKKAH("أم القرى (مكة المكرمة)", 18.5, 0.0, 90),
        KARACHI("جامعة العلوم الإسلامية بكراتشي", 18.0, 18.0, 0),
        ISNA("الجمعية الإسلامية لأمريكا الشمالية", 15.0, 15.0, 0);

        public final String label;
        public final double fajrAngle;
        public final double ishaAngle;
        public final int ishaMinutes;

        Method(String label, double fajrAngle, double ishaAngle, int ishaMinutes) {
            this.label = label;
            this.fajrAngle = fajrAngle;
            this.ishaAngle = ishaAngle;
            this.ishaMinutes = ishaMinutes;
        }
    }

    public enum AsrMethod {
        SHAFII("العصر: الجمهور (الشافعي، المالكي، الحنبلي)", 1.0),
        HANAFI("العصر: المذهب الحنفي", 2.0);

        public final String label;
        public final double shadowFactor;

        AsrMethod(String label, double shadowFactor) {
            this.label = label;
            this.shadowFactor = shadowFactor;
        }
    }

    public static Map<String, Double> calculate(
            Calendar cal, double lat, double lng, double tzHours, Method method, AsrMethod asrMethod) {
        int y = cal.get(Calendar.YEAR);
        int m = cal.get(Calendar.MONTH) + 1;
        int d = cal.get(Calendar.DAY_OF_MONTH);

        double baseJd = julianDay(y, m, d) - lng / (15.0 * 24.0);

        double fajrT = 5.0 / 24.0;
        double sunriseT = 6.0 / 24.0;
        double dhuhrT = 12.0 / 24.0;
        double asrT = 15.0 / 24.0;
        double maghribT = 18.0 / 24.0;
        double ishaT = 19.5 / 24.0;

        double fajr = 0, sunrise = 0, noon = 0, asr = 0, maghrib = 0, isha = 0;

        for (int iter = 0; iter < 2; iter++) {
            double[] sNoon = sunPosition(baseJd + dhuhrT);
            noon = fixHour(12.0 + tzHours - lng / 15.0 - sNoon[1]);

            double[] sFajr = sunPosition(baseJd + fajrT);
            double noonFajr = fixHour(12.0 + tzHours - lng / 15.0 - sFajr[1]);
            fajr = noonFajr - angleTime(method.fajrAngle, lat, sFajr[0]);

            double[] sRise = sunPosition(baseJd + sunriseT);
            double noonRise = fixHour(12.0 + tzHours - lng / 15.0 - sRise[1]);
            sunrise = noonRise - angleTime(0.833, lat, sRise[0]);

            double[] sAsr = sunPosition(baseJd + asrT);
            double noonAsr = fixHour(12.0 + tzHours - lng / 15.0 - sAsr[1]);
            double asrAlt = Math.toDegrees(Math.atan(1.0 / (asrMethod.shadowFactor + Math.tan(Math.toRadians(Math.abs(lat - sAsr[0]))))));
            asr = noonAsr + angleTime(-asrAlt, lat, sAsr[0]);

            double[] sMaghrib = sunPosition(baseJd + maghribT);
            double noonMaghrib = fixHour(12.0 + tzHours - lng / 15.0 - sMaghrib[1]);
            maghrib = noonMaghrib + angleTime(0.833, lat, sMaghrib[0]);

            if (method.ishaMinutes > 0) {
                isha = maghrib + (method.ishaMinutes / 60.0);
            } else {
                double[] sIsha = sunPosition(baseJd + ishaT);
                double noonIsha = fixHour(12.0 + tzHours - lng / 15.0 - sIsha[1]);
                isha = noonIsha + angleTime(method.ishaAngle, lat, sIsha[0]);
            }

            double nightHours = fixHour(sunrise - maghrib);
            if (Double.isNaN(fajr) || (fixHour(sunrise - fajr) > nightHours * (method.fajrAngle / 60.0) && Math.abs(lat) > 48.5)) {
                fajr = fixHour(sunrise - (method.fajrAngle / 60.0) * nightHours);
            }
            if (method.ishaMinutes == 0 && (Double.isNaN(isha) || (fixHour(isha - maghrib) > nightHours * (method.ishaAngle / 60.0) && Math.abs(lat) > 48.5))) {
                isha = fixHour(maghrib + (method.ishaAngle / 60.0) * nightHours);
            }

            fajrT = fixHour(fajr) / 24.0;
            sunriseT = fixHour(sunrise) / 24.0;
            dhuhrT = fixHour(noon) / 24.0;
            asrT = fixHour(asr) / 24.0;
            maghribT = fixHour(maghrib) / 24.0;
            ishaT = fixHour(isha) / 24.0;
        }

        Map<String, Double> out = new LinkedHashMap<>();
        out.put("الفجر", fixHour(fajr));
        out.put("الشروق", fixHour(sunrise));
        out.put("الظهر", fixHour(noon));
        out.put("العصر", fixHour(asr));
        out.put("المغرب", fixHour(maghrib));
        out.put("العشاء", fixHour(isha));
        return out;
    }

    public static String formatHour(double h) {
        h = fixHour(h);
        int hh = (int) Math.floor(h);
        int mm = (int) Math.round((h - hh) * 60.0);
        if (mm == 60) {
            mm = 0;
            hh = (hh + 1) % 24;
        }
        return String.format(Locale.US, "%02d:%02d", hh, mm);
    }

    private static double julianDay(int y, int m, int d) {
        if (m <= 2) {
            y -= 1;
            m += 12;
        }
        int A = y / 100;
        int B = 2 - A + (A / 4);
        return Math.floor(365.25 * (y + 4716)) + Math.floor(30.6001 * (m + 1)) + d + B - 1524.5;
    }

    private static double[] sunPosition(double jd) {
        double D = jd - 2451545.0;
        double g = (357.529 + 0.98560028 * D) % 360.0;
        double q = (280.459 + 0.98564736 * D) % 360.0;
        double L = (q + 1.915 * Math.sin(Math.toRadians(g)) + 0.020 * Math.sin(Math.toRadians(2 * g))) % 360.0;
        double e = 23.439 - 0.00000036 * D;
        double RA = Math.toDegrees(Math.atan2(Math.cos(Math.toRadians(e)) * Math.sin(Math.toRadians(L)), Math.cos(Math.toRadians(L)))) / 15.0;
        double decl = Math.toDegrees(Math.asin(Math.sin(Math.toRadians(e)) * Math.sin(Math.toRadians(L))));
        double eqt = q / 15.0 - fixHour(RA);
        return new double[]{decl, eqt};
    }

    private static double angleTime(double angle, double lat, double decl) {
        double x = (-Math.sin(Math.toRadians(angle)) - Math.sin(Math.toRadians(lat)) * Math.sin(Math.toRadians(decl)))
                / (Math.cos(Math.toRadians(lat)) * Math.cos(Math.toRadians(decl)));
        if (x > 1.0) x = 1.0;
        if (x < -1.0) x = -1.0;
        return Math.toDegrees(Math.acos(x)) / 15.0;
    }

    private static double fixHour(double a) {
        return a - 24.0 * Math.floor(a / 24.0);
    }
}
EOF

cat <<'EOF' > "$ROOT_DIR/app/src/main/java/com/waqar/almuslim/PrayerSettingsRepository.java"
package com.waqar.almuslim;

import android.content.Context;
import android.content.SharedPreferences;

public class PrayerSettingsRepository {
    private static final String PREFS = "waqar_prayer_settings";

    public static class PrayerConfig {
        public boolean notifEnabled;
        public boolean adhanEnabled;
        public boolean silenceEnabled;
        public boolean vibrateEnabled;
        public int silenceMinutes;
        public int vibrateSeconds;
        public int offsetMinutes;
    }

    public static int defaultSilenceMinutes(String prayer) {
        if ("الفجر".equals(prayer)) return 35;
        if ("الشروق".equals(prayer)) return 0;
        return 25;
    }

    public static PrayerConfig get(Context context, String prayer) {
        SharedPreferences p = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE);
        boolean isSunrise = "الشروق".equals(prayer);
        PrayerConfig cfg = new PrayerConfig();
        cfg.notifEnabled = p.getBoolean(prayer + "_notif", true);
        cfg.adhanEnabled = p.getBoolean(prayer + "_adhan", !isSunrise);
        cfg.silenceEnabled = p.getBoolean(prayer + "_silence", false);
        cfg.vibrateEnabled = p.getBoolean(prayer + "_vibrate", false);
        cfg.silenceMinutes = p.getInt(prayer + "_silence_min", defaultSilenceMinutes(prayer));
        cfg.vibrateSeconds = p.getInt(prayer + "_vibrate_sec", 5);
        cfg.offsetMinutes = p.getInt(prayer + "_offset_min", 0);
        return cfg;
    }

    public static void save(Context context, String prayer, PrayerConfig cfg) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
                .putBoolean(prayer + "_notif", cfg.notifEnabled)
                .putBoolean(prayer + "_adhan", cfg.adhanEnabled)
                .putBoolean(prayer + "_silence", cfg.silenceEnabled)
                .putBoolean(prayer + "_vibrate", cfg.vibrateEnabled)
                .putInt(prayer + "_silence_min", cfg.silenceMinutes)
                .putInt(prayer + "_vibrate_sec", cfg.vibrateSeconds)
                .putInt(prayer + "_offset_min", cfg.offsetMinutes)
                .apply();
    }

    public static void resetPrayer(Context context, String prayer) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
                .remove(prayer + "_notif")
                .remove(prayer + "_adhan")
                .remove(prayer + "_silence")
                .remove(prayer + "_vibrate")
                .remove(prayer + "_silence_min")
                .remove(prayer + "_vibrate_sec")
                .remove(prayer + "_offset_min")
                .apply();
    }
}
EOF

cat <<'EOF' > "$ROOT_DIR/app/src/main/java/com/waqar/almuslim/QiblaCalculator.java"
package com.waqar.almuslim;

public class QiblaCalculator {
    private static final double KAABA_LAT = 21.422487;
    private static final double KAABA_LNG = 39.826206;

    public static double calculateQiblaBearing(double lat, double lng) {
        double phi1 = Math.toRadians(lat);
        double phi2 = Math.toRadians(KAABA_LAT);
        double dLambda = Math.toRadians(KAABA_LNG - lng);
        double y = Math.sin(dLambda) * Math.cos(phi2);
        double x = Math.cos(phi1) * Math.sin(phi2) - Math.sin(phi1) * Math.cos(phi2) * Math.cos(dLambda);
        double bearing = Math.toDegrees(Math.atan2(y, x));
        return (bearing + 360.0) % 360.0;
    }
}
EOF

cat <<'EOF' > "$ROOT_DIR/app/src/main/java/com/waqar/almuslim/QuranRepository.java"
package com.waqar.almuslim;

import java.util.Calendar;

public class QuranRepository {
    private static final String[] VERSES = {
            "﴿إِنَّ الصَّلَاةَ كَانَتْ عَلَى الْمُؤْمِنِينَ كِتَابًا مَوْقُوتًا﴾ — سورة النساء: آية 103",
            "﴿حَافِظُوا عَلَى الصَّلَوَاتِ وَالصَّلَاةِ الْوُسْطَى وَقُومُوا لِلَّهِ قَانِتِينَ﴾ — سورة البقرة: آية 238",
            "﴿وَأَقِمِ الصَّلَاةَ إِنَّ الصَّلَاةَ تَنْهَى عَنِ الْفَحْشَاءِ وَالْمُنكَرِ﴾ — سورة العنكبوت: آية 45",
            "﴿رَبِّ اجْعَلْنِي مُقِيمَ الصَّلَاةِ وَمِن ذُرِّيَّتِي رَبَّنَا وَتَقَبَّلْ دُعَاءِ﴾ — سورة إبراهيم: آية 40",
            "﴿قَدْ أَفْلَحَ الْمُؤْمِنُونَ * الَّذِينَ هُمْ فِي صَلَاتِهِمْ خَاشِعُونَ﴾ — سورة المؤمنون: آية 1-2",
            "﴿فَإِذَا قَضَيْتُمُ الصَّلَاةَ فَاذْكُرُوا اللَّهَ قِيَامًا وَقُعُودًا وَعَلَى جُنُوبِكُمْ﴾ — سورة النساء: آية 103",
            "﴿وَاسْتَعِينُوا بِالصَّبْرِ وَالصَّلَاةِ وَإِنَّهَا لَكَبِيرَةٌ إِلَّا عَلَى الْخَاشِعِينَ﴾ — سورة البقرة: آية 45"
    };

    public static String getDailyVerse() {
        return getVerseForDayOfYear(Calendar.getInstance().get(Calendar.DAY_OF_YEAR));
    }

    public static String getVerseForDayOfYear(int dayOfYear) {
        int idx = ((dayOfYear % VERSES.length) + VERSES.length) % VERSES.length;
        return VERSES[idx];
    }
}
EOF

cat <<'EOF' > "$ROOT_DIR/app/src/main/java/com/waqar/almuslim/AdhkarRepository.java"
package com.waqar.almuslim;

import java.util.ArrayList;
import java.util.List;

public class AdhkarRepository {
    public static class DhikrItem {
        public final String category;
        public final String text;
        public final int targetCount;
        public final String reference;

        public DhikrItem(String category, String text, int targetCount, String reference) {
            this.category = category;
            this.text = text;
            this.targetCount = targetCount;
            this.reference = reference;
        }
    }

    public static List<DhikrItem> getAll() {
        List<DhikrItem> list = new ArrayList<>();
        list.add(new DhikrItem("أذكار الصباح", "أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ.", 1, "صحيح مسلم"));
        list.add(new DhikrItem("أذكار الصباح", "بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ.", 3, "سنن أبي داود والترمذي"));
        list.add(new DhikrItem("أذكار المساء", "أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ.", 1, "صحيح مسلم"));
        list.add(new DhikrItem("أذكار المساء", "أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ.", 3, "صحيح مسلم"));
        list.add(new DhikrItem("أذكار عامة", "سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ.", 100, "صحيح البخاري"));
        return list;
    }
}
EOF

cat <<'EOF' > "$ROOT_DIR/app/src/main/java/com/waqar/almuslim/WebsiteManager.java"
package com.waqar.almuslim;

import android.app.Activity;
import android.content.Intent;
import android.net.Uri;
import android.widget.Toast;
import androidx.appcompat.app.AlertDialog;

public class WebsiteManager {
    public static boolean isValidHttpUrl(String url) {
        return url != null
                && !"[WEBSITE_URL]".equals(url)
                && (url.startsWith("http://") || url.startsWith("https://"));
    }

    public static boolean isConfigured() {
        return isValidHttpUrl(BuildConfig.WEBSITE_URL);
    }

    public static void promptAndOpenWebsite(Activity activity) {
        if (!isConfigured()) {
            Toast.makeText(activity, "رابط الموقع غير مُعدّ حالياً.", Toast.LENGTH_LONG).show();
            return;
        }

        new AlertDialog.Builder(activity)
                .setTitle("فتح الموقع الإلكتروني")
                .setMessage("هل تريد فتح الموقع الإلكتروني الآن؟ سيتم الانتقال إلى متصفح الإنترنت أو التطبيق المناسب على هاتفك.")
                .setPositiveButton("فتح الموقع", (dialog, which) -> openValidatedUrl(activity, BuildConfig.WEBSITE_URL))
                .setNegativeButton("إلغاء", (dialog, which) -> dialog.dismiss())
                .show();
    }

    private static void openValidatedUrl(Activity activity, String url) {
        if (!isValidHttpUrl(url)) {
            Toast.makeText(activity, "رابط الموقع غير صالح.", Toast.LENGTH_LONG).show();
            return;
        }
        try {
            Intent intent = new Intent(Intent.ACTION_VIEW, Uri.parse(url));
            activity.startActivity(intent);
        } catch (Exception e) {
            Toast.makeText(activity, "لا يوجد متصفح متوافق لفتح الموقع على هاتفك.", Toast.LENGTH_LONG).show();
        }
    }
}
EOF

cat <<'EOF' > "$ROOT_DIR/app/src/main/java/com/waqar/almuslim/AdhanService.java"
package com.waqar.almuslim;

import android.Manifest;
import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.app.Service;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.content.pm.ServiceInfo;
import android.media.AudioAttributes;
import android.media.MediaPlayer;
import android.os.Build;
import android.os.IBinder;
import android.os.VibrationEffect;
import android.os.Vibrator;
import androidx.core.app.NotificationCompat;
import androidx.core.content.ContextCompat;

public class AdhanService extends Service {
    public static final String CHANNEL_ID = "waqar_adhan_channel";
    public static final String ACTION_START = "com.waqar.almuslim.ACTION_START";
    public static final String ACTION_STOP = "com.waqar.almuslim.ACTION_STOP";
    public static final String EXTRA_PRAYER = "prayer_name";
    public static final String EXTRA_IS_REMINDER = "is_reminder";

    private MediaPlayer mediaPlayer;

    public static int resolveGenuineAdhanResId(Context context) {
        return context.getResources().getIdentifier("adhan", "raw", context.getPackageName());
    }

    @Override
    public int onStartCommand(Intent intent, int flags, int startId) {
        String action = intent != null ? intent.getAction() : ACTION_START;
        String prayer = intent != null ? intent.getStringExtra(EXTRA_PRAYER) : "الصلاة";
        if (prayer == null || prayer.isEmpty()) prayer = "الصلاة";
        boolean isReminder = intent != null && intent.getBooleanExtra(EXTRA_IS_REMINDER, false);

        // Immediately satisfy startForeground on every start path
        createChannel();
        Notification foregroundNotif = buildNotification(prayer, isReminder, !isReminder);
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(1001, foregroundNotif, ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK);
        } else {
            startForeground(1001, foregroundNotif);
        }

        if (ACTION_STOP.equals(action)) {
            stopEverythingAndShutdown();
            return START_NOT_STICKY;
        }

        if (isReminder) {
            stopForeground(true);
            PrayerSettingsRepository.PrayerConfig remCfg = PrayerSettingsRepository.get(this, prayer);
            if (remCfg.notifEnabled && canPostNotifications()) {
                NotificationManager nm = (NotificationManager) getSystemService(Context.NOTIFICATION_SERVICE);
                if (nm != null) {
                    nm.notify(1002 + prayer.hashCode(), buildNotification(prayer, true, false));
                }
            }
            stopSelf();
            return START_NOT_STICKY;
        }

        PrayerSettingsRepository.PrayerConfig cfg = PrayerSettingsRepository.get(this, prayer);
        boolean isTest = "الاختبار".equals(prayer);
        boolean shouldPlayAdhan = isTest || cfg.adhanEnabled;
        boolean shouldVibrate = cfg.vibrateEnabled;
        boolean shouldSilence = cfg.silenceEnabled && cfg.silenceMinutes > 0;
        boolean shouldNotify = isTest || cfg.notifEnabled;

        if (shouldVibrate) {
            triggerIndependentVibration(cfg.vibrateSeconds);
        }

        if (shouldSilence) {
            DndStateManager.enableManagedSilence(this, cfg.silenceMinutes);
        }

        int adhanResId = resolveGenuineAdhanResId(this);
        if (shouldPlayAdhan && adhanResId != 0) {
            playLocalAdhan(adhanResId);
        } else {
            stopForeground(true);
            if (shouldNotify && canPostNotifications()) {
                NotificationManager nm = (NotificationManager) getSystemService(Context.NOTIFICATION_SERVICE);
                if (nm != null) {
                    nm.notify(1003, buildNotification(prayer, false, false));
                }
            }
            stopSelf();
        }

        return START_NOT_STICKY;
    }

    private boolean canPostNotifications() {
        if (Build.VERSION.SDK_INT >= 33) {
            return ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS)
                    == PackageManager.PERMISSION_GRANTED;
        }
        return true;
    }

    private void playLocalAdhan(int resId) {
        try {
            stopAudioOnly();
            mediaPlayer = MediaPlayer.create(getApplicationContext(), resId);
            if (mediaPlayer != null) {
                mediaPlayer.setAudioAttributes(new AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_ALARM)
                        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                        .build());
                mediaPlayer.setOnCompletionListener(mp -> {
                    stopAudioOnly();
                    stopForeground(true);
                    stopSelf();
                });
                mediaPlayer.start();
            } else {
                stopForeground(true);
                stopSelf();
            }
        } catch (Exception e) {
            stopForeground(true);
            stopSelf();
        }
    }

    private void stopAudioOnly() {
        try {
            if (mediaPlayer != null) {
                if (mediaPlayer.isPlaying()) mediaPlayer.stop();
                mediaPlayer.release();
                mediaPlayer = null;
            }
        } catch (Exception ignored) { }
    }

    private void triggerIndependentVibration(int seconds) {
        Vibrator v = (Vibrator) getSystemService(Context.VIBRATOR_SERVICE);
        if (v == null || !v.hasVibrator()) return;
        long durationMs = Math.max(1, Math.min(seconds, 30)) * 1000L;
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            v.vibrate(VibrationEffect.createOneShot(durationMs, VibrationEffect.DEFAULT_AMPLITUDE));
        } else {
            v.vibrate(durationMs);
        }
    }

    private void stopEverythingAndShutdown() {
        stopAudioOnly();
        Vibrator v = (Vibrator) getSystemService(Context.VIBRATOR_SERVICE);
        if (v != null) v.cancel();
        DndStateManager.restoreIfManaged(this);
        stopForeground(true);
        stopSelf();
    }

    public static Notification createNotification(Context context, String prayer, boolean isReminder, boolean withStopAction) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            NotificationChannel ch = new NotificationChannel(CHANNEL_ID, "تنبيهات الأذان والصلاة", NotificationManager.IMPORTANCE_HIGH);
            NotificationManager nm = context.getSystemService(NotificationManager.class);
            if (nm != null) nm.createNotificationChannel(ch);
        }

        Intent openIntent = new Intent(context, MainActivity.class);
        PendingIntent openPi = PendingIntent.getActivity(context, 0, openIntent, PendingIntent.FLAG_IMMUTABLE);

        String text = isReminder ? "تذكير: بقي 30 دقيقة على صلاة " + prayer : "حان الآن موعد " + prayer;
        NotificationCompat.Builder builder = new NotificationCompat.Builder(context, CHANNEL_ID)
                .setContentTitle("وقار المسلم")
                .setContentText(text)
                .setSmallIcon(android.R.drawable.ic_lock_idle_alarm)
                .setContentIntent(openPi)
                .setPriority(NotificationCompat.PRIORITY_HIGH);

        if (withStopAction) {
            Intent stopIntent = new Intent(context, AdhanService.class);
            stopIntent.setAction(ACTION_STOP);
            PendingIntent stopPi = PendingIntent.getService(context, 1, stopIntent, PendingIntent.FLAG_IMMUTABLE);
            builder.addAction(android.R.drawable.ic_menu_close_clear_cancel, "إيقاف", stopPi);
        }
        return builder.build();
    }

    private Notification buildNotification(String prayer, boolean isReminder, boolean withStopAction) {
        return createNotification(this, prayer, isReminder, withStopAction);
    }

    private void createChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            NotificationChannel ch = new NotificationChannel(CHANNEL_ID, "تنبيهات الأذان والصلاة", NotificationManager.IMPORTANCE_HIGH);
            NotificationManager nm = getSystemService(NotificationManager.class);
            if (nm != null) nm.createNotificationChannel(ch);
        }
    }

    @Override
    public void onDestroy() {
        stopAudioOnly();
        super.onDestroy();
    }

    @Override
    public IBinder onBind(Intent intent) {
        return null;
    }
}
EOF

cat <<'EOF' > "$ROOT_DIR/app/src/main/java/com/waqar/almuslim/PrayerAlarmScheduler.java"
package com.waqar.almuslim;

import android.app.AlarmManager;
import android.app.PendingIntent;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.os.Build;
import java.util.Calendar;
import java.util.Map;
import java.util.TimeZone;

public class PrayerAlarmScheduler {
    private static final String PREFS = "waqar_native_prefs";
    private static final int REQ_DAILY_RENEW = 398;

    public static void cancelAllAlarms(Context context) {
        AlarmManager am = (AlarmManager) context.getSystemService(Context.ALARM_SERVICE);
        if (am == null) return;
        for (int reqCode = 300; reqCode < 340; reqCode++) {
            Intent intent = new Intent(context, PrayerAlarmReceiver.class);
            PendingIntent pi = PendingIntent.getBroadcast(
                    context, reqCode, intent, PendingIntent.FLAG_NO_CREATE | PendingIntent.FLAG_IMMUTABLE);
            if (pi != null) {
                am.cancel(pi);
                pi.cancel();
            }
        }
    }

    public static void scheduleForLocation(Context context, double lat, double lng) {
        cancelAllAlarms(context);

        SharedPreferences prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE);
        prefs.edit()
                .putString("last_lat", String.valueOf(lat))
                .putString("last_lng", String.valueOf(lng))
                .apply();

        int methodIdx = prefs.getInt("calc_method", 0);
        int asrIdx = prefs.getInt("asr_method", 0);
        PrayerTimesCalculator.Method method = PrayerTimesCalculator.Method.values()[methodIdx];
        PrayerTimesCalculator.AsrMethod asr = PrayerTimesCalculator.AsrMethod.values()[asrIdx];

        AlarmManager am = (AlarmManager) context.getSystemService(Context.ALARM_SERVICE);
        if (am == null) return;

        int reqCode = 300;
        for (int dayOffset = 0; dayOffset <= 1; dayOffset++) {
            Calendar dayCal = Calendar.getInstance();
            dayCal.add(Calendar.DAY_OF_YEAR, dayOffset);
            double tz = TimeZone.getDefault().getOffset(dayCal.getTimeInMillis()) / 3600000.0;
            Map<String, Double> times = PrayerTimesCalculator.calculate(dayCal, lat, lng, tz, method, asr);

            for (Map.Entry<String, Double> entry : times.entrySet()) {
                String prayer = entry.getKey();
                PrayerSettingsRepository.PrayerConfig cfg = PrayerSettingsRepository.get(context, prayer);
                if (!cfg.notifEnabled && !cfg.adhanEnabled && !cfg.silenceEnabled && !cfg.vibrateEnabled) {
                    reqCode += 2;
                    continue;
                }

                double adjustedHour = entry.getValue() + (cfg.offsetMinutes / 60.0);
                int totalMinutes = (int) Math.round(adjustedHour * 60.0);
                int hh = ((totalMinutes / 60) % 24 + 24) % 24;
                int mm = ((totalMinutes % 60) + 60) % 60;

                Calendar target = (Calendar) dayCal.clone();
                target.set(Calendar.HOUR_OF_DAY, hh);
                target.set(Calendar.MINUTE, mm);
                target.set(Calendar.SECOND, 0);
                target.set(Calendar.MILLISECOND, 0);

                if (target.getTimeInMillis() > System.currentTimeMillis()) {
                    scheduleSingle(context, am, target.getTimeInMillis(), prayer, false, reqCode);
                }
                reqCode++;

                long reminderMs = target.getTimeInMillis() - 30 * 60_000L;
                if (cfg.notifEnabled && reminderMs > System.currentTimeMillis()) {
                    scheduleSingle(context, am, reminderMs, prayer, true, reqCode);
                }
                reqCode++;
            }
        }

        // Schedule daily midnight rollover alarm so prayer schedules continue indefinitely
        scheduleDailyRenewal(context, am);
    }

    private static void scheduleDailyRenewal(Context context, AlarmManager am) {
        Calendar nextMidnight = Calendar.getInstance();
        nextMidnight.add(Calendar.DAY_OF_YEAR, 1);
        nextMidnight.set(Calendar.HOUR_OF_DAY, 0);
        nextMidnight.set(Calendar.MINUTE, 5);
        nextMidnight.set(Calendar.SECOND, 0);
        nextMidnight.set(Calendar.MILLISECOND, 0);

        Intent intent = new Intent(context, PrayerAlarmReceiver.class);
        intent.setAction(PrayerAlarmReceiver.ACTION_DAILY_RESCHEDULE);
        PendingIntent pi = PendingIntent.getBroadcast(
                context, REQ_DAILY_RENEW, intent, PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && !am.canScheduleExactAlarms()) {
            am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, nextMidnight.getTimeInMillis(), pi);
        } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, nextMidnight.getTimeInMillis(), pi);
        } else {
            am.setExact(AlarmManager.RTC_WAKEUP, nextMidnight.getTimeInMillis(), pi);
        }
    }

    public static void rescheduleFromSavedLocation(Context context) {
        SharedPreferences prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE);
        String latStr = prefs.getString("last_lat", null);
        String lngStr = prefs.getString("last_lng", null);
        if (latStr != null && lngStr != null) {
            scheduleForLocation(context, Double.parseDouble(latStr), Double.parseDouble(lngStr));
        }
    }

    private static void scheduleSingle(Context context, AlarmManager am, long triggerMs, String prayer, boolean reminder, int reqCode) {
        Intent intent = new Intent(context, PrayerAlarmReceiver.class);
        intent.setAction(PrayerAlarmReceiver.ACTION_PRAYER_ALARM);
        intent.putExtra(AdhanService.EXTRA_PRAYER, prayer);
        intent.putExtra(AdhanService.EXTRA_IS_REMINDER, reminder);
        PendingIntent pi = PendingIntent.getBroadcast(
                context, reqCode, intent, PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && !am.canScheduleExactAlarms()) {
            am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerMs, pi);
        } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerMs, pi);
        } else {
            am.setExact(AlarmManager.RTC_WAKEUP, triggerMs, pi);
        }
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
        DndStateManager.checkPendingRestoreOnBootOrLaunch(context);
        PrayerAlarmScheduler.rescheduleFromSavedLocation(context);
    }
}
EOF

cat <<'EOF' > "$ROOT_DIR/app/src/main/java/com/waqar/almuslim/PrayerAlarmReceiver.java"
package com.waqar.almuslim;

import android.Manifest;
import android.app.NotificationManager;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.os.Build;
import androidx.core.content.ContextCompat;

public class PrayerAlarmReceiver extends BroadcastReceiver {
    public static final String ACTION_PRAYER_ALARM = "com.waqar.almuslim.ACTION_PRAYER_ALARM";
    public static final String ACTION_RESTORE_DND = "com.waqar.almuslim.ACTION_RESTORE_DND";
    public static final String ACTION_DAILY_RESCHEDULE = "com.waqar.almuslim.ACTION_DAILY_RESCHEDULE";

    @Override
    public void onReceive(Context context, Intent intent) {
        String action = intent != null ? intent.getAction() : ACTION_PRAYER_ALARM;
        if (ACTION_RESTORE_DND.equals(action)) {
            DndStateManager.restoreIfManaged(context);
            return;
        }
        if (ACTION_DAILY_RESCHEDULE.equals(action)) {
            PrayerAlarmScheduler.rescheduleFromSavedLocation(context);
            return;
        }

        String prayer = intent != null ? intent.getStringExtra(AdhanService.EXTRA_PRAYER) : "الصلاة";
        if (prayer == null || prayer.isEmpty()) prayer = "الصلاة";
        boolean isReminder = intent != null && intent.getBooleanExtra(AdhanService.EXTRA_IS_REMINDER, false);

        if (isReminder) {
            PrayerSettingsRepository.PrayerConfig cfg = PrayerSettingsRepository.get(context, prayer);
            boolean canPost = Build.VERSION.SDK_INT < 33 || ContextCompat.checkSelfPermission(
                    context, Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED;
            if (cfg.notifEnabled && canPost) {
                NotificationManager nm = (NotificationManager) context.getSystemService(Context.NOTIFICATION_SERVICE);
                if (nm != null) {
                    nm.notify(1002 + prayer.hashCode(), AdhanService.createNotification(context, prayer, true, false));
                }
            }
            return;
        }

        // Roll forward future days whenever a prayer alarm fires
        PrayerAlarmScheduler.rescheduleFromSavedLocation(context);

        Intent svc = new Intent(context, AdhanService.class);
        svc.setAction(AdhanService.ACTION_START);
        svc.putExtra(AdhanService.EXTRA_PRAYER, prayer);
        svc.putExtra(AdhanService.EXTRA_IS_REMINDER, false);
        ContextCompat.startForegroundService(context, svc);
    }
}
EOF

cat <<'EOF' > "$ROOT_DIR/app/src/main/java/com/waqar/almuslim/MainActivity.java"
package com.waqar.almuslim;

import android.Manifest;
import android.app.NotificationManager;
import android.content.ClipData;
import android.content.ClipboardManager;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.content.pm.PackageManager;
import android.hardware.Sensor;
import android.hardware.SensorEvent;
import android.hardware.SensorEventListener;
import android.hardware.SensorManager;
import android.icu.util.IslamicCalendar;
import android.location.Location;
import android.os.Build;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.provider.Settings;
import android.text.InputType;
import android.view.View;
import android.widget.AdapterView;
import android.widget.ArrayAdapter;
import android.widget.Button;
import android.widget.CheckBox;
import android.widget.EditText;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.ScrollView;
import android.widget.Spinner;
import android.widget.TextView;
import android.widget.Toast;
import androidx.annotation.NonNull;
import androidx.appcompat.app.AlertDialog;
import androidx.appcompat.app.AppCompatActivity;
import androidx.core.app.ActivityCompat;
import androidx.core.content.ContextCompat;
import java.text.SimpleDateFormat;
import java.util.Calendar;
import java.util.Date;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.TimeZone;

public class MainActivity extends AppCompatActivity implements SensorEventListener {
    private static final String PREFS = "waqar_native_prefs";
    private static final String KEY_WELCOME_SHOWN = "welcome_shown";
    private static final String KEY_NOTIF_PROMPTED = "notif_prompted";
    private static final String KEY_TASBIH_PREFIX = "tasbih_item_";
    private static final String KEY_METHOD = "calc_method";
    private static final String KEY_ASR = "asr_method";
    private static final int REQ_NOTIF_PERM = 202;

    private static final String WELCOME_TEXT =
            "وقار المسلم رفيقك في المحافظة على حرمة الصلاة وطمأنينة المسجد. يساعدك على معرفة مواقيت الصلاة حسب موقعك، والاستعداد لها، وتشغيل الأذان في وقته، وضبط تنبيهات الصمت أو الهزاز وفق الصلاحيات التي يسمح بها هاتفك. صُمم ليجنبك حرج رنين الهاتف أثناء الصلاة، ويحفظ للمسجد سكينته، وللمصلين خشوعهم. فاحترام بيوت الله يبدأ من احترام لحظات العبادة.";

    private LinearLayout gateContainer;
    private ScrollView mainDashboard;
    private ProgressBar gateProgress;
    private TextView gateStatusText;
    private Button btnRetryGate;

    private Location currentLocation;
    private AlertDialog activeGateDialog;
    private boolean gatePassed = false;
    private final Handler clockHandler = new Handler(Looper.getMainLooper());
    private Map<String, Double> latestTimes;

    private SensorManager sensorManager;
    private Sensor accelSensor;
    private Sensor magnetSensor;
    private final float[] gravity = new float[3];
    private final float[] geomagnetic = new float[3];
    private boolean hasGravity = false;
    private boolean hasMagnet = false;
    private double qiblaAngle = 0.0;
    private int selectedTasbihIdx = 0;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_main);
        DndStateManager.checkPendingRestoreOnBootOrLaunch(this);

        gateContainer = findViewById(R.id.gateContainer);
        mainDashboard = findViewById(R.id.mainDashboard);
        gateProgress = findViewById(R.id.gateProgress);
        gateStatusText = findViewById(R.id.gateStatusText);
        btnRetryGate = findViewById(R.id.btnRetryGate);

        sensorManager = (SensorManager) getSystemService(Context.SENSOR_SERVICE);
        if (sensorManager != null) {
            accelSensor = sensorManager.getDefaultSensor(Sensor.TYPE_ACCELEROMETER);
            magnetSensor = sensorManager.getDefaultSensor(Sensor.TYPE_MAGNETIC_FIELD);
        }

        btnRetryGate.setOnClickListener(v -> runLocationGate());
        setupDashboardControls();
    }

    @Override
    protected void onResume() {
        super.onResume();
        if (sensorManager != null && accelSensor != null && magnetSensor != null) {
            sensorManager.registerListener(this, accelSensor, SensorManager.SENSOR_DELAY_UI);
            sensorManager.registerListener(this, magnetSensor, SensorManager.SENSOR_DELAY_UI);
        }
        runLocationGate();
    }

    @Override
    protected void onPause() {
        super.onPause();
        LocationRepository.cancelOngoing();
        clockHandler.removeCallbacksAndMessages(null);
        if (sensorManager != null) {
            sensorManager.unregisterListener(this);
        }
    }

    @Override
    public void onBackPressed() {
        if (!gatePassed) return;
        super.onBackPressed();
    }

    private void lockDashboard(String message, boolean showRetry) {
        gatePassed = false;
        mainDashboard.setVisibility(View.GONE);
        gateContainer.setVisibility(View.VISIBLE);
        gateProgress.setVisibility(showRetry ? View.GONE : View.VISIBLE);
        gateStatusText.setText(message);
        btnRetryGate.setVisibility(showRetry ? View.VISIBLE : View.GONE);
    }

    private void dismissActiveDialog() {
        if (activeGateDialog != null && activeGateDialog.isShowing()) {
            activeGateDialog.dismiss();
        }
        activeGateDialog = null;
    }

    private void requestNotificationPermissionIfNeeded() {
        if (Build.VERSION.SDK_INT >= 33) {
            SharedPreferences prefs = getSharedPreferences(PREFS, MODE_PRIVATE);
            if (ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS)
                    != PackageManager.PERMISSION_GRANTED && !prefs.getBoolean(KEY_NOTIF_PROMPTED, false)) {
                prefs.edit().putBoolean(KEY_NOTIF_PROMPTED, true).apply();
                new AlertDialog.Builder(this)
                        .setTitle("صلاحية الإشعارات")
                        .setMessage("لإظهار تنبيهات مواقيت الصلاة والأذان بوضوح، يرجى السماح بالإشعارات في الخطوة التالية.")
                        .setPositiveButton("متابعة", (d, w) -> ActivityCompat.requestPermissions(
                                this, new String[]{Manifest.permission.POST_NOTIFICATIONS}, REQ_NOTIF_PERM))
                        .setNegativeButton("لاحقاً", null)
                        .show();
            }
        }
    }

    private void runLocationGate() {
        dismissActiveDialog();

        if (!LocationPermissionManager.isLocationServiceEnabled(this)) {
            lockDashboard("خدمة الموقع مغلقة. يجب تفعيل الموقع للمتابعة.", false);
            activeGateDialog = new AlertDialog.Builder(this)
                    .setTitle("تفعيل الموقع مطلوب")
                    .setMessage("يحتاج تطبيق وقار المسلم إلى تفعيل خدمة الموقع لتحديد مواقيت الصلاة بدقة حسب موقعك الحالي. يرجى فتح إعدادات الموقع وتفعيلها للمتابعة.")
                    .setCancelable(false)
                    .setPositiveButton("فتح إعدادات الموقع", (d, w) -> LocationPermissionManager.openLocationSettings(this))
                    .setNegativeButton("إغلاق التطبيق", (d, w) -> finishAffinity())
                    .create();
            activeGateDialog.setCanceledOnTouchOutside(false);
            activeGateDialog.show();
            return;
        }

        if (!LocationPermissionManager.hasPreciseLocation(this)) {
            if (LocationPermissionManager.hasApproximateOnly(this)) {
                lockDashboard("تم منح الموقع التقريبي فقط. يرجى تفعيل الموقع الدقيق من إعدادات التطبيق.", false);
                activeGateDialog = new AlertDialog.Builder(this)
                        .setTitle("الموقع الدقيق مطلوب")
                        .setMessage("تطبيق وقار المسلم يحتاج إلى صلاحية الموقع الدقيق لحساب مواقيت الصلاة واتجاه القبلة بدقة. يرجى تفعيل الموقع الدقيق من إعدادات الأذونات.")
                        .setCancelable(false)
                        .setPositiveButton("إعدادات التطبيق", (d, w) -> LocationPermissionManager.openAppPermissionSettings(this))
                        .setNegativeButton("إغلاق التطبيق", (d, w) -> finishAffinity())
                        .create();
                activeGateDialog.setCanceledOnTouchOutside(false);
                activeGateDialog.show();
            } else {
                lockDashboard("يرجى منح صلاحية الموقع الدقيق للمتابعة...", false);
                LocationPermissionManager.requestLocationPermissions(this);
            }
            return;
        }

        if (!gatePassed) {
            lockDashboard("جاري تحديد موقعك الحالي بدقة...", false);
        }

        LocationRepository.acquireFreshCurrentLocation(this, new LocationRepository.Callback() {
            @Override
            public void onLocationAcquired(Location location) {
                boolean locationChanged = currentLocation == null
                        || currentLocation.distanceTo(location) > 500f;
                currentLocation = location;
                gatePassed = true;
                gateContainer.setVisibility(View.GONE);
                mainDashboard.setVisibility(View.VISIBLE);
                if (locationChanged) {
                    PrayerAlarmScheduler.scheduleForLocation(MainActivity.this, location.getLatitude(), location.getLongitude());
                }
                updateDashboard();
                showWelcomeOnce();
                requestNotificationPermissionIfNeeded();
            }

            @Override
            public void onLocationFailed(String errorMessage) {
                if (!gatePassed) {
                    lockDashboard(errorMessage, true);
                }
            }
        });
    }

    @Override
    public void onRequestPermissionsResult(int requestCode, @NonNull String[] permissions, @NonNull int[] grantResults) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults);
        if (requestCode == LocationPermissionManager.REQ_LOCATION) {
            if (LocationPermissionManager.hasPreciseLocation(this)) {
                runLocationGate();
            } else {
                lockDashboard("لم يتم منح صلاحية الموقع الدقيق. افتح إعدادات التطبيق لمنحها.", false);
                activeGateDialog = new AlertDialog.Builder(this)
                        .setTitle("صلاحية الموقع مطلوبة")
                        .setMessage("بدون صلاحية الموقع الدقيق لا يمكن الدخول إلى التطبيق. افتح إعدادات التطبيق وفعّل إذن الموقع الدقيق.")
                        .setCancelable(false)
                        .setPositiveButton("إعدادات التطبيق", (d, w) -> LocationPermissionManager.openAppPermissionSettings(this))
                        .setNegativeButton("إغلاق التطبيق", (d, w) -> finishAffinity())
                        .create();
                activeGateDialog.setCanceledOnTouchOutside(false);
                activeGateDialog.show();
            }
        }
    }

    private void setupDashboardControls() {
        SharedPreferences prefs = getSharedPreferences(PREFS, MODE_PRIVATE);

        Spinner spinnerMethod = findViewById(R.id.spinnerMethod);
        PrayerTimesCalculator.Method[] methods = PrayerTimesCalculator.Method.values();
        String[] methodLabels = new String[methods.length];
        for (int i = 0; i < methods.length; i++) methodLabels[i] = methods[i].label;
        spinnerMethod.setAdapter(new ArrayAdapter<>(this, android.R.layout.simple_spinner_dropdown_item, methodLabels));
        spinnerMethod.setSelection(prefs.getInt(KEY_METHOD, 0));
        spinnerMethod.setOnItemSelectedListener(new AdapterView.OnItemSelectedListener() {
            @Override
            public void onItemSelected(AdapterView<?> parent, View view, int pos, long id) {
                prefs.edit().putInt(KEY_METHOD, pos).apply();
                if (gatePassed && currentLocation != null) {
                    PrayerAlarmScheduler.scheduleForLocation(MainActivity.this, currentLocation.getLatitude(), currentLocation.getLongitude());
                    updateDashboard();
                }
            }

            @Override
            public void onNothingSelected(AdapterView<?> parent) { }
        });

        Spinner spinnerAsr = findViewById(R.id.spinnerAsr);
        PrayerTimesCalculator.AsrMethod[] asrMethods = PrayerTimesCalculator.AsrMethod.values();
        String[] asrLabels = new String[asrMethods.length];
        for (int i = 0; i < asrMethods.length; i++) asrLabels[i] = asrMethods[i].label;
        spinnerAsr.setAdapter(new ArrayAdapter<>(this, android.R.layout.simple_spinner_dropdown_item, asrLabels));
        spinnerAsr.setSelection(prefs.getInt(KEY_ASR, 0));
        spinnerAsr.setOnItemSelectedListener(new AdapterView.OnItemSelectedListener() {
            @Override
            public void onItemSelected(AdapterView<?> parent, View view, int pos, long id) {
                prefs.edit().putInt(KEY_ASR, pos).apply();
                if (gatePassed && currentLocation != null) {
                    PrayerAlarmScheduler.scheduleForLocation(MainActivity.this, currentLocation.getLatitude(), currentLocation.getLongitude());
                    updateDashboard();
                }
            }

            @Override
            public void onNothingSelected(AdapterView<?> parent) { }
        });

        findViewById(R.id.btnTestAdhan).setOnClickListener(v -> {
            if (AdhanService.resolveGenuineAdhanResId(this) == 0) {
                Toast.makeText(this, "لم يُضف تسجيل الأذان الحقيقي بعد في assets/audio/adhan.mp3", Toast.LENGTH_LONG).show();
                return;
            }
            Intent svc = new Intent(this, AdhanService.class);
            svc.setAction(AdhanService.ACTION_START);
            svc.putExtra(AdhanService.EXTRA_PRAYER, "الاختبار");
            ContextCompat.startForegroundService(this, svc);
        });

        findViewById(R.id.btnStopAdhan).setOnClickListener(v -> {
            Intent svc = new Intent(this, AdhanService.class);
            svc.setAction(AdhanService.ACTION_STOP);
            startService(svc);
        });

        findViewById(R.id.btnCopyVerse).setOnClickListener(v -> {
            ClipboardManager cm = (ClipboardManager) getSystemService(Context.CLIPBOARD_SERVICE);
            if (cm != null) {
                cm.setPrimaryClip(ClipData.newPlainText("آية اليوم", QuranRepository.getDailyVerse()));
                Toast.makeText(this, "تم نسخ الآية الكريمة", Toast.LENGTH_SHORT).show();
            }
        });

        Spinner spinnerTasbih = findViewById(R.id.spinnerTasbih);
        Button btnTasbih = findViewById(R.id.btnTasbih);
        Button btnReset = findViewById(R.id.btnResetTasbih);
        String[] tasbihPhrases = {"سبحان الله", "الحمد لله", "الله أكبر", "لا إله إلا الله", "أستغفر الله"};
        spinnerTasbih.setAdapter(new ArrayAdapter<>(this, android.R.layout.simple_spinner_dropdown_item, tasbihPhrases));
        spinnerTasbih.setOnItemSelectedListener(new AdapterView.OnItemSelectedListener() {
            @Override
            public void onItemSelected(AdapterView<?> parent, View view, int pos, long id) {
                selectedTasbihIdx = pos;
                btnTasbih.setText(String.valueOf(prefs.getInt(KEY_TASBIH_PREFIX + selectedTasbihIdx, 0)));
            }

            @Override
            public void onNothingSelected(AdapterView<?> parent) { }
        });

        btnTasbih.setText(String.valueOf(prefs.getInt(KEY_TASBIH_PREFIX + selectedTasbihIdx, 0)));
        btnTasbih.setOnClickListener(v -> {
            String key = KEY_TASBIH_PREFIX + selectedTasbihIdx;
            int next = prefs.getInt(key, 0) + 1;
            prefs.edit().putInt(key, next).apply();
            btnTasbih.setText(String.valueOf(next));
        });
        btnReset.setOnClickListener(v -> {
            String key = KEY_TASBIH_PREFIX + selectedTasbihIdx;
            prefs.edit().putInt(key, 0).apply();
            btnTasbih.setText("0");
        });

        findViewById(R.id.btnAdhkar).setOnClickListener(v -> showAdhkarDialog());
        findViewById(R.id.btnPhoneSettings).setOnClickListener(v -> showSystemShortcutsDialog());

        findViewById(R.id.btnAbout).setOnClickListener(v -> new AlertDialog.Builder(this)
                .setTitle("نبذة عن التطبيق")
                .setMessage(WELCOME_TEXT)
                .setPositiveButton("حسناً", null)
                .show());

        Button btnWebsite = findViewById(R.id.btnVisitWebsite);
        if (!WebsiteManager.isConfigured()) {
            btnWebsite.setEnabled(false);
            btnWebsite.setAlpha(0.5f);
        }
        btnWebsite.setOnClickListener(v -> WebsiteManager.promptAndOpenWebsite(this));
    }

    private void showAdhkarDialog() {
        List<AdhkarRepository.DhikrItem> items = AdhkarRepository.getAll();
        StringBuilder sb = new StringBuilder();
        for (AdhkarRepository.DhikrItem item : items) {
            sb.append("[").append(item.category).append(" — التكرار: ").append(item.targetCount).append("]\n")
              .append(item.text).append("\n(").append(item.reference).append(")\n\n");
        }
        new AlertDialog.Builder(this)
                .setTitle("الأذكار اليومية")
                .setMessage(sb.toString().trim())
                .setPositiveButton("إغلاق", null)
                .show();
    }

    private void showSystemShortcutsDialog() {
        String[] options = {
                "إعدادات الموقع (GPS)",
                "أذونات التطبيق",
                "إعدادات الإشعارات",
                "إعدادات الهاتف العامة"
        };
        new AlertDialog.Builder(this)
                .setTitle("إعدادات الهاتف")
                .setItems(options, (dialog, which) -> {
                    if (which == 0) LocationPermissionManager.openLocationSettings(this);
                    else if (which == 1) LocationPermissionManager.openAppPermissionSettings(this);
                    else if (which == 2 && Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        Intent i = new Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS);
                        i.putExtra(Settings.EXTRA_APP_PACKAGE, getPackageName());
                        startActivity(i);
                    } else {
                        startActivity(new Intent(Settings.ACTION_SETTINGS));
                    }
                })
                .show();
    }

    private void showPrayerSettingsDialog(String prayer) {
        PrayerSettingsRepository.PrayerConfig cfg = PrayerSettingsRepository.get(this, prayer);

        LinearLayout layout = new LinearLayout(this);
        layout.setOrientation(LinearLayout.VERTICAL);
        layout.setPadding(48, 24, 48, 12);

        CheckBox cbNotif = new CheckBox(this);
        cbNotif.setText("تفعيل الإشعار");
        cbNotif.setChecked(cfg.notifEnabled);

        CheckBox cbAdhan = new CheckBox(this);
        cbAdhan.setText("تشغيل الأذان");
        cbAdhan.setChecked(cfg.adhanEnabled);

        CheckBox cbSilence = new CheckBox(this);
        cbSilence.setText("تفعيل الصمت المستقل");
        cbSilence.setChecked(cfg.silenceEnabled);

        CheckBox cbVibrate = new CheckBox(this);
        cbVibrate.setText("تفعيل الهزاز المستقل");
        cbVibrate.setChecked(cfg.vibrateEnabled);

        EditText etSilenceMin = new EditText(this);
        etSilenceMin.setHint("مدة الصمت بالدقائق (الافتراضي: " + PrayerSettingsRepository.defaultSilenceMinutes(prayer) + ")");
        etSilenceMin.setInputType(InputType.TYPE_CLASS_NUMBER);
        etSilenceMin.setText(String.valueOf(cfg.silenceMinutes));

        EditText etVibrateSec = new EditText(this);
        etVibrateSec.setHint("مدة الهزاز بالثواني (الافتراضي: 5)");
        etVibrateSec.setInputType(InputType.TYPE_CLASS_NUMBER);
        etVibrateSec.setText(String.valueOf(cfg.vibrateSeconds));

        EditText etOffset = new EditText(this);
        etOffset.setHint("تعديل الوقت بالدقائق (مثلاً 2 أو -2)");
        etOffset.setInputType(InputType.TYPE_CLASS_NUMBER | InputType.TYPE_NUMBER_FLAG_SIGNED);
        etOffset.setText(String.valueOf(cfg.offsetMinutes));

        layout.addView(cbNotif);
        layout.addView(cbAdhan);
        layout.addView(cbSilence);
        layout.addView(cbVibrate);
        layout.addView(etSilenceMin);
        layout.addView(etVibrateSec);
        layout.addView(etOffset);

        new AlertDialog.Builder(this)
                .setTitle("إعدادات صلاة " + prayer)
                .setView(layout)
                .setPositiveButton("حفظ", (d, w) -> {
                    if (cbSilence.isChecked() && Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                        NotificationManager nm = (NotificationManager) getSystemService(Context.NOTIFICATION_SERVICE);
                        if (nm != null && !nm.isNotificationPolicyAccessGranted()) {
                            startActivity(new Intent(Settings.ACTION_NOTIFICATION_POLICY_ACCESS_SETTINGS));
                        }
                    }
                    cfg.notifEnabled = cbNotif.isChecked();
                    cfg.adhanEnabled = cbAdhan.isChecked();
                    cfg.silenceEnabled = cbSilence.isChecked();
                    cfg.vibrateEnabled = cbVibrate.isChecked();
                    try { cfg.silenceMinutes = Integer.parseInt(etSilenceMin.getText().toString().trim()); } catch (Exception ignored) { }
                    try { cfg.vibrateSeconds = Integer.parseInt(etVibrateSec.getText().toString().trim()); } catch (Exception ignored) { }
                    try { cfg.offsetMinutes = Integer.parseInt(etOffset.getText().toString().trim()); } catch (Exception ignored) { }
                    PrayerSettingsRepository.save(this, prayer, cfg);
                    if (currentLocation != null) {
                        PrayerAlarmScheduler.scheduleForLocation(this, currentLocation.getLatitude(), currentLocation.getLongitude());
                    }
                    updateDashboard();
                })
                .setNeutralButton("استعادة الافتراضي", (d, w) -> {
                    PrayerSettingsRepository.resetPrayer(this, prayer);
                    if (currentLocation != null) {
                        PrayerAlarmScheduler.scheduleForLocation(this, currentLocation.getLatitude(), currentLocation.getLongitude());
                    }
                    updateDashboard();
                })
                .setNegativeButton("إلغاء", null)
                .show();
    }

    private void showWelcomeOnce() {
        SharedPreferences prefs = getSharedPreferences(PREFS, MODE_PRIVATE);
        if (!prefs.getBoolean(KEY_WELCOME_SHOWN, false)) {
            prefs.edit().putBoolean(KEY_WELCOME_SHOWN, true).apply();
            new AlertDialog.Builder(this)
                    .setTitle("مرحباً بك في وقار المسلم")
                    .setMessage(WELCOME_TEXT)
                    .setPositiveButton("ابدأ", null)
                    .show();
        }
    }

    private String getHijriDateString() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            IslamicCalendar ic = new IslamicCalendar();
            String[] months = {"محرم", "صفر", "ربيع الأول", "ربيع الآخر", "جمادى الأولى", "جمادى الآخرة",
                    "رجب", "شعبان", "رمضان", "شوال", "ذو القعدة", "ذو الحجة"};
            int day = ic.get(IslamicCalendar.DAY_OF_MONTH);
            int month = ic.get(IslamicCalendar.MONTH);
            int year = ic.get(IslamicCalendar.YEAR);
            return day + " " + months[month % 12] + " " + year + " هـ";
        }
        return "التقويم الهجري";
    }

    private void updateDashboard() {
        if (currentLocation == null) return;
        double lat = currentLocation.getLatitude();
        double lng = currentLocation.getLongitude();

        ((TextView) findViewById(R.id.tvLocation)).setText(
                String.format(Locale.US, "الموقع الحالي: %.4f, %.4f", lat, lng));

        ((TextView) findViewById(R.id.tvHijriDate)).setText(getHijriDateString());
        ((TextView) findViewById(R.id.tvGregDate)).setText(
                new SimpleDateFormat("EEEE، d MMMM yyyy", new Locale("ar")).format(new Date()));

        qiblaAngle = QiblaCalculator.calculateQiblaBearing(lat, lng);
        ((TextView) findViewById(R.id.tvQibla)).setText(
                String.format(Locale.US, "اتجاه القبلة: %.1f° من الشمال", qiblaAngle));
        if (accelSensor == null || magnetSensor == null) {
            ((TextView) findViewById(R.id.tvCompassStatus)).setText("مستشعر البوصلة غير متوفر في هذا الجهاز");
        } else {
            ((TextView) findViewById(R.id.tvCompassStatus)).setText("حرّك الهاتف بشكل رقم 8 لمعايرة البوصلة");
        }

        ((TextView) findViewById(R.id.tvDailyVerse)).setText(QuranRepository.getDailyVerse());
        ((TextView) findViewById(R.id.tvAlarmStatus)).setText("المنبهات والتذكيرات مفعّلة ومجدولة");

        SharedPreferences prefs = getSharedPreferences(PREFS, MODE_PRIVATE);
        PrayerTimesCalculator.Method method = PrayerTimesCalculator.Method.values()[prefs.getInt(KEY_METHOD, 0)];
        PrayerTimesCalculator.AsrMethod asr = PrayerTimesCalculator.AsrMethod.values()[prefs.getInt(KEY_ASR, 0)];
        Calendar cal = Calendar.getInstance();
        double tz = TimeZone.getDefault().getOffset(cal.getTimeInMillis()) / 3600000.0;
        latestTimes = PrayerTimesCalculator.calculate(cal, lat, lng, tz, method, asr);

        LinearLayout container = findViewById(R.id.prayerTimesContainer);
        container.removeAllViews();
        for (Map.Entry<String, Double> entry : latestTimes.entrySet()) {
            String prayer = entry.getKey();
            PrayerSettingsRepository.PrayerConfig cfg = PrayerSettingsRepository.get(this, prayer);
            double adjustedHour = entry.getValue() + (cfg.offsetMinutes / 60.0);

            TextView row = new TextView(this);
            String badges = (cfg.adhanEnabled ? " 🔊" : "") + (cfg.silenceEnabled ? " 🔇" : "") + (cfg.vibrateEnabled ? " 📳" : "");
            row.setText(prayer + " :  " + PrayerTimesCalculator.formatHour(adjustedHour) + badges);
            row.setTextColor(0xFFF8F5EC);
            row.setTextSize(17f);
            row.setPadding(12, 14, 12, 14);
            row.setOnClickListener(v -> showPrayerSettingsDialog(prayer));
            container.addView(row);
        }
        startCountdownLoop();
    }

    private void startCountdownLoop() {
        clockHandler.removeCallbacksAndMessages(null);
        clockHandler.post(new Runnable() {
            @Override
            public void run() {
                if (latestTimes != null) {
                    Calendar now = Calendar.getInstance();
                    double nowHours = now.get(Calendar.HOUR_OF_DAY)
                            + now.get(Calendar.MINUTE) / 60.0
                            + now.get(Calendar.SECOND) / 3600.0;
                    String nextName = "الفجر";
                    PrayerSettingsRepository.PrayerConfig fajrCfg = PrayerSettingsRepository.get(MainActivity.this, "الفجر");
                    double nextHour = latestTimes.get("الفجر") + (fajrCfg.offsetMinutes / 60.0) + 24.0;

                    for (Map.Entry<String, Double> e : latestTimes.entrySet()) {
                        if (!"الشروق".equals(e.getKey())) {
                            PrayerSettingsRepository.PrayerConfig cfg = PrayerSettingsRepository.get(MainActivity.this, e.getKey());
                            double adj = e.getValue() + (cfg.offsetMinutes / 60.0);
                            if (adj > nowHours) {
                                nextName = e.getKey();
                                nextHour = adj;
                                break;
                            }
                        }
                    }
                    int totalSec = (int) Math.max(0, Math.round((nextHour - nowHours) * 3600.0));
                    int hh = totalSec / 3600;
                    int mm = (totalSec % 3600) / 60;
                    int ss = totalSec % 60;
                    ((TextView) findViewById(R.id.tvNextPrayer)).setText(nextName);
                    ((TextView) findViewById(R.id.tvCountdown)).setText(
                            String.format(Locale.US, "%02d:%02d:%02d", hh, mm, ss));
                }
                clockHandler.postDelayed(this, 1000L);
            }
        });
    }

    @Override
    public void onSensorChanged(SensorEvent event) {
        if (event.sensor.getType() == Sensor.TYPE_ACCELEROMETER) {
            System.arraycopy(event.values, 0, gravity, 0, 3);
            hasGravity = true;
        } else if (event.sensor.getType() == Sensor.TYPE_MAGNETIC_FIELD) {
            System.arraycopy(event.values, 0, geomagnetic, 0, 3);
            hasMagnet = true;
        }
        if (hasGravity && hasMagnet) {
            float[] R = new float[9];
            float[] I = new float[9];
            if (SensorManager.getRotationMatrix(R, I, gravity, geomagnetic)) {
                float[] orientation = new float[3];
                SensorManager.getOrientation(R, orientation);
                float azimuthDeg = (float) Math.toDegrees(orientation[0]);
                azimuthDeg = (azimuthDeg + 360f) % 360f;
                float needleRotation = (float) ((qiblaAngle - azimuthDeg + 360.0) % 360.0);
                ImageView needle = findViewById(R.id.ivCompassNeedle);
                if (needle != null) needle.setRotation(needleRotation);
            }
        }
    }

    @Override
    public void onAccuracyChanged(Sensor sensor, int accuracy) {
        TextView tvStatus = findViewById(R.id.tvCompassStatus);
        if (tvStatus != null && accuracy == SensorManager.SENSOR_STATUS_UNRELIABLE) {
            tvStatus.setText("دقة الحساس منخفضة: حرّك الهاتف بشكل رقم 8 للمعايرة");
        }
    }
}
EOF

cat <<'EOF' > "$ROOT_DIR/app/src/test/java/com/waqar/almuslim/WaqarAlMuslimUnitTest.java"
package com.waqar.almuslim;

import org.junit.Test;
import java.util.Calendar;
import java.util.List;
import java.util.Map;
import static org.junit.Assert.*;

public class WaqarAlMuslimUnitTest {
    @Test
    public void testAllCalculationMethodsProduceOrderedTimes() {
        Calendar cal = Calendar.getInstance();
        cal.set(2026, Calendar.DECEMBER, 27);
        for (PrayerTimesCalculator.Method m : PrayerTimesCalculator.Method.values()) {
            Map<String, Double> times = PrayerTimesCalculator.calculate(
                    cal, 35.5559, 6.1741, 1.0, m, PrayerTimesCalculator.AsrMethod.SHAFII);
            assertEquals(6, times.size());
            assertTrue(times.get("الفجر") < times.get("الشروق"));
            assertTrue(times.get("الشروق") < times.get("الظهر"));
            assertTrue(times.get("الظهر") < times.get("العصر"));
            assertTrue(times.get("العصر") < times.get("المغرب"));
            assertTrue(times.get("المغرب") < times.get("العشاء"));
        }
    }

    @Test
    public void testAlgeriaCairoTokyoAndMakkahReferenceTimes() {
        Calendar cal = Calendar.getInstance();
        cal.set(2026, Calendar.DECEMBER, 27);

        // Batna, Algeria (UTC+1)
        Map<String, Double> algeria = PrayerTimesCalculator.calculate(
                cal, 35.5559, 6.1741, 1.0,
                PrayerTimesCalculator.Method.ALGERIA, PrayerTimesCalculator.AsrMethod.SHAFII);
        assertTrue(algeria.get("الفجر") > 5.75 && algeria.get("الفجر") < 6.35);
        assertTrue(algeria.get("الظهر") > 12.35 && algeria.get("الظهر") < 12.80);

        // Makkah, Saudi Arabia (UTC+3, Umm al-Qura +90 min Isha)
        Map<String, Double> makkah = PrayerTimesCalculator.calculate(
                cal, 21.4225, 39.8262, 3.0,
                PrayerTimesCalculator.Method.MAKKAH, PrayerTimesCalculator.AsrMethod.SHAFII);
        assertEquals(1.5, makkah.get("العشاء") - makkah.get("المغرب"), 0.001);
        assertTrue(makkah.get("الظهر") > 12.15 && makkah.get("الظهر") < 12.50);

        // Cairo, Egypt (UTC+2)
        Map<String, Double> cairo = PrayerTimesCalculator.calculate(
                cal, 30.0444, 31.2357, 2.0,
                PrayerTimesCalculator.Method.EGYPT, PrayerTimesCalculator.AsrMethod.SHAFII);
        assertTrue(cairo.get("الفجر") > 4.90 && cairo.get("الفجر") < 5.50);

        // Tokyo, Japan (UTC+9)
        Map<String, Double> tokyo = PrayerTimesCalculator.calculate(
                cal, 35.6762, 139.6503, 9.0,
                PrayerTimesCalculator.Method.MWL, PrayerTimesCalculator.AsrMethod.SHAFII);
        assertTrue(tokyo.get("الظهر") > 11.40 && tokyo.get("الظهر") < 11.95);
    }

    @Test
    public void testSummerAndWinterSeasonalShiftAndDstOffset() {
        Calendar winter = Calendar.getInstance();
        winter.set(2026, Calendar.DECEMBER, 21);
        Calendar summer = Calendar.getInstance();
        summer.set(2026, Calendar.JUNE, 21);

        Map<String, Double> wTimes = PrayerTimesCalculator.calculate(
                winter, 35.5559, 6.1741, 1.0,
                PrayerTimesCalculator.Method.ALGERIA, PrayerTimesCalculator.AsrMethod.SHAFII);
        Map<String, Double> sStandard = PrayerTimesCalculator.calculate(
                summer, 35.5559, 6.1741, 1.0,
                PrayerTimesCalculator.Method.ALGERIA, PrayerTimesCalculator.AsrMethod.SHAFII);
        Map<String, Double> sDst = PrayerTimesCalculator.calculate(
                summer, 35.5559, 6.1741, 2.0,
                PrayerTimesCalculator.Method.ALGERIA, PrayerTimesCalculator.AsrMethod.SHAFII);

        assertTrue(sStandard.get("الفجر") < wTimes.get("الفجر"));
        assertTrue(sStandard.get("المغرب") > wTimes.get("المغرب"));
        assertEquals(1.0, (sDst.get("الظهر") - sStandard.get("الظهر") + 24.0) % 24.0, 0.01);
    }

    @Test
    public void testHanafiAsrIsLaterThanShafii() {
        Calendar cal = Calendar.getInstance();
        cal.set(2026, Calendar.DECEMBER, 27);
        double shafiiAsr = PrayerTimesCalculator.calculate(
                cal, 35.5559, 6.1741, 1.0,
                PrayerTimesCalculator.Method.MWL, PrayerTimesCalculator.AsrMethod.SHAFII).get("العصر");
        double hanafiAsr = PrayerTimesCalculator.calculate(
                cal, 35.5559, 6.1741, 1.0,
                PrayerTimesCalculator.Method.MWL, PrayerTimesCalculator.AsrMethod.HANAFI).get("العصر");
        assertTrue(hanafiAsr > shafiiAsr);
    }

    @Test
    public void testQiblaBearingsForMultipleCities() {
        double batnaBearing = QiblaCalculator.calculateQiblaBearing(35.5559, 6.1741);
        assertTrue(batnaBearing > 100.0 && batnaBearing < 120.0);

        double cairoBearing = QiblaCalculator.calculateQiblaBearing(30.0444, 31.2357);
        assertTrue(cairoBearing > 130.0 && cairoBearing < 145.0);

        double tokyoBearing = QiblaCalculator.calculateQiblaBearing(35.6762, 139.6503);
        assertTrue(tokyoBearing > 285.0 && tokyoBearing < 300.0);
    }

    @Test
    public void testDailyVerseAndAdhkarContent() {
        assertNotNull(QuranRepository.getDailyVerse());
        assertNotEquals(QuranRepository.getVerseForDayOfYear(1), QuranRepository.getVerseForDayOfYear(2));

        List<AdhkarRepository.DhikrItem> adhkar = AdhkarRepository.getAll();
        assertTrue(adhkar.size() >= 5);
        for (AdhkarRepository.DhikrItem item : adhkar) {
            assertFalse(item.text.isEmpty());
            assertTrue(item.targetCount > 0);
        }
    }

    @Test
    public void testWebsiteUrlValidationAndDefaultSilence() {
        assertFalse(WebsiteManager.isValidHttpUrl("[WEBSITE_URL]"));
        assertFalse(WebsiteManager.isValidHttpUrl("javascript:alert(1)"));
        assertTrue(WebsiteManager.isValidHttpUrl("https://example.com"));

        assertEquals(35, PrayerSettingsRepository.defaultSilenceMinutes("الفجر"));
        assertEquals(0, PrayerSettingsRepository.defaultSilenceMinutes("الشروق"));
        assertEquals(25, PrayerSettingsRepository.defaultSilenceMinutes("الظهر"));
    }
}
EOF

# 3. Generate GitHub Actions Workflow
cat <<'EOF' > ".github/workflows/android.yml"
name: Build Waqar Al-Muslim APK

on:
  push:
    branches: [ main ]
  workflow_dispatch:

jobs:
  build:
    runs-on: ubuntu-latest

    steps:
      - name: Checkout repository
        uses: actions/checkout@v4

      - name: Set up JDK 17
        uses: actions/setup-java@v4
        with:
          java-version: '17'
          distribution: 'temurin'

      - name: Validate and run project generator
        run: |
          set -euo pipefail
          test -f scripts/generate_android_project.sh
          bash -n scripts/generate_android_project.sh
          chmod +x scripts/generate_android_project.sh
          ./scripts/generate_android_project.sh
          test -f android_build/settings.gradle
          test -f android_build/app/build.gradle
          test -f android_build/app/src/main/AndroidManifest.xml

      - name: Verify Gradle Wrapper and build APK
        run: |
          set -euo pipefail
          cd android_build
          test -f gradlew
          test -f gradlew.bat
          test -f gradle/wrapper/gradle-wrapper.properties
          test -f gradle/wrapper/gradle-wrapper.jar
          chmod +x gradlew
          ./gradlew --version
          ./gradlew clean
          ./gradlew testDebugUnitTest
          ./gradlew lintDebug
          ./gradlew assembleDebug
          test -s app/build/outputs/apk/debug/app-debug.apk

      - name: Package clean source ZIP
        run: |
          set -euo pipefail
          zip -r Waqar-Al-Muslim-Source.zip android_build -x "android_build/app/build/*" "android_build/.gradle/*"

      - name: Upload Debug APK
        uses: actions/upload-artifact@v4
        with:
          name: Waqar-Al-Muslim-Debug-APK
          path: android_build/app/build/outputs/apk/debug/app-debug.apk
          if-no-files-found: error

      - name: Upload Test & Lint Reports
        uses: actions/upload-artifact@v4
        with:
          name: Waqar-Al-Muslim-Reports
          path: |
            android_build/app/build/reports/tests/testDebugUnitTest/
            android_build/app/build/reports/lint-results-debug.html
          if-no-files-found: error

      - name: Upload Source ZIP
        uses: actions/upload-artifact@v4
        with:
          name: Waqar-Al-Muslim-Source-ZIP
          path: Waqar-Al-Muslim-Source.zip
          if-no-files-found: error
EOF

# 4. Generate Arabic README.md
cat <<'EOF' > "README.md"
# وقار المسلم (Waqar Al-Muslim)

تطبيق أندرويد أصيل (Native Java/XML) لحساب مواقيت الصلاة بدقة حسب موقعك الحالي عبر GPS، والتنبيه للأذان، وتفعيل الصمت أو الهزاز المستقل أثناء الصلاة لحفظ سكينة المسجد وخشوع المصلين.

## 1. إضافة تسجيل الأذان الحقيقي
يُبنى المشروع دون أخطاء حتى قبل إضافة ملف الصوت، ولتفعيل صوت الأذان ضع تسجيل الأذان الحقيقي الذي تملك حق استخدامه في المسار التالي داخل المستودع:
- `assets/audio/adhan.mp3` (أو `assets/audio/adhan.ogg`)

ثم أعد تشغيل السكربت أو ادفع التغيير إلى GitHub.

## 2. تنزيل APK وتقارير الاختبار وملف المصدر ZIP من GitHub Actions
1. افتح تبويب **Actions** في مستودعك على GitHub.
2. اختر آخر عملية بناء ناجحة.
3. في قسم **Artifacts** أسفل الصفحة ستجد:
   - **Waqar-Al-Muslim-Debug-APK**: ملف التطبيق القابل للتثبيت (`app-debug.apk`).
   - **Waqar-Al-Muslim-Reports**: تقارير اختبارات JUnit وتقرير فحص Lint.
   - **Waqar-Al-Muslim-Source-ZIP**: الكود المصدري الكامل القابل للفتح في Android Studio.
4. انقل `app-debug.apk` إلى هاتفك الأندرويد واضغط عليه للتثبيت.

## 3. البناء المحلي وفتح المشروع في Android Studio
```bash
bash -n scripts/generate_android_project.sh
chmod +x scripts/generate_android_project.sh
./scripts/generate_android_project.sh
cd android_build
./gradlew clean testDebugUnitTest lintDebug assembleDebug
