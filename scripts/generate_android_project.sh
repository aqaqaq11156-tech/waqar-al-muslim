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

# Clean target directory after backup to prevent stale wrapper or build cache conflicts
rm -rf "$ROOT_DIR"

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
                    .
