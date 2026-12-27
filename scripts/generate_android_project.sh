#!/usr/bin/env bash
set -euo pipefail

R="android_build"
rm -rf "$R"
M="$R/app/src/main"
J="$M/java/com/waqar/almuslim"
mkdir -p "$J" "$M/res/layout" "$M/res/drawable"

cat > "$R/settings.gradle" <<'EOF'
pluginManagement {
    repositories { google(); mavenCentral(); gradlePluginPortal() }
}
dependencyResolutionManagement {
    repositories { google(); mavenCentral() }
}
rootProject.name = 'waqar-al-muslim'
include ':app'
EOF

cat > "$R/build.gradle" <<'EOF'
plugins { id 'com.android.application' version '8.6.1' apply false }
EOF

cat > "$R/gradle.properties" <<'EOF'
org.gradle.jvmargs=-Xmx2048m -Dfile.encoding=UTF-8
EOF

cat > "$R/app/build.gradle" <<'EOF'
plugins { id 'com.android.application' }
android {
    namespace 'com.waqar.almuslim'
    compileSdk 35
    defaultConfig {
        applicationId 'com.waqar.almuslim'
        minSdk 24
        targetSdk 34
        versionCode 13
        versionName '2.8'
    }
    compileOptions {
        sourceCompatibility JavaVersion.VERSION_17
        targetCompatibility JavaVersion.VERSION_17
    }
}
EOF

cat > "$M/AndroidManifest.xml" <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
    <application
        android:label="وقار المسلم"
        android:icon="@drawable/ic_launcher"
        android:supportsRtl="true"
        android:theme="@android:style/Theme.Material.NoActionBar">
        <activity android:name=".MainActivity" android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MAIN"/>
                <category android:name="android.intent.category.LAUNCHER"/>
            </intent-filter>
        </activity>
    </application>
</manifest>
EOF

cat > "$M/res/drawable/ic_launcher.xml" <<'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="48dp" android:height="48dp"
    android:viewportWidth="108" android:viewportHeight="108">
    <path android:fillColor="#082C23" android:pathData="M0,0h108v108h-108z"/>
    <path android:fillColor="#D4AF37" android:pathData="M54,26C39,26 28,37 28,52C28,67 39,78 54,78C61,78 67,75 72,71C64,73 56,69 52,62C47,53 50,41 59,36C63,34 67,33 71,34C66,29 60,26 54,26Z"/>
</vector>
EOF

cat > "$M/res/layout/activity_main.xml" <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<ScrollView xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="#082C23"
    android:layoutDirection="rtl">
    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:orientation="vertical"
        android:padding="20dp">
        <TextView android:layout_width="match_parent" android:layout_height="wrap_content"
            android:gravity="center" android:text="وقار المسلم"
            android:textColor="#F4DC8C" android:textSize="28sp" android:textStyle="bold"/>
        <Spinner android:id="@+id/method" android:layout_width="match_parent"
            android:layout_height="48dp" android:layout_marginTop="12dp"/>
        <TextView android:id="@+id/next" android:layout_width="match_parent"
            android:layout_height="wrap_content" android:layout_marginTop="12dp"
            android:gravity="center" android:textColor="#F4DC8C" android:textSize="22sp"/>
        <TextView android:id="@+id/times" android:layout_width="match_parent"
            android:layout_height="wrap_content" android:layout_marginTop="16dp"
            android:gravity="center" android:lineSpacingExtra="10dp"
            android:textColor="#F8F5EC" android:textSize="20sp"/>
        <Button android:id="@+id/locate" android:layout_width="match_parent"
            android:layout_height="wrap_content" android:layout_marginTop="16dp"
            android:text="تحديث الموقع"/>
        <Button android:id="@+id/tasbih" android:layout_width="match_parent"
            android:layout_height="80dp" android:layout_marginTop="24dp" android:textSize="24sp"/>
        <Button android:id="@+id/reset" android:layout_width="match_parent"
            android:layout_height="wrap_content" android:text="تصفير التسبيح"/>
    </LinearLayout>
</ScrollView>
EOF

cat > "$J/MainActivity.java" <<'EOF'
package com.waqar.almuslim;

import android.Manifest;
import android.app.Activity;
import android.content.SharedPreferences;
import android.content.pm.PackageManager;
import android.location.Location;
import android.location.LocationListener;
import android.location.LocationManager;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.view.View;
import android.widget.*;
import java.text.SimpleDateFormat;
import java.util.*;

public class MainActivity extends Activity implements LocationListener {
    private static final String[] NAMES = {"الفجر", "الشروق", "الظهر", "العصر", "المغرب", "العشاء"};
    private static final String[] METHODS = {"رابطة العالم الإسلامي", "أم القرى", "الهيئة المصرية"};
    private final Handler handler = new Handler(Looper.getMainLooper());
    private SharedPreferences prefs;
    private LocationManager manager;
    private TextView times, next;
    private Button tasbih;

    private final Runnable tick = new Runnable() {
        @Override public void run() {
            render();
            handler.postDelayed(this, 1000);
        }
    };

    @Override protected void onCreate(Bundle state) {
        super.onCreate(state);
        setContentView(R.layout.activity_main);
        prefs = getSharedPreferences("waqar", MODE_PRIVATE);
        manager = (LocationManager) getSystemService(LOCATION_SERVICE);
        times = findViewById(R.id.times);
        next = findViewById(R.id.next);
        tasbih = findViewById(R.id.tasbih);

        Spinner method = findViewById(R.id.method);
        ArrayAdapter<String> adapter = new ArrayAdapter<>(this, android.R.layout.simple_spinner_item, METHODS);
        adapter.setDropDownViewResource(android.R.layout.simple_spinner_dropdown_item);
        method.setAdapter(adapter);
        method.setSelection(prefs.getInt("method", 0));
        method.setOnItemSelectedListener(new AdapterView.OnItemSelectedListener() {
            @Override public void onItemSelected(AdapterView<?> p, View v, int i, long id) {
                prefs.edit().putInt("method", i).apply();
                render();
            }
            @Override public void onNothingSelected(AdapterView<?> p) { }
        });

        showCount(prefs.getInt("count", 0));
        tasbih.setOnClickListener(v -> showCount(prefs.getInt("count", 0) + 1));
        findViewById(R.id.reset).setOnClickListener(v -> showCount(0));
        findViewById(R.id.locate).setOnClickListener(v -> locate());
        locate();
    }

    @Override protected void onResume() {
        super.onResume();
        handler.post(tick);
    }

    @Override protected void onPause() {
        handler.removeCallbacks(tick);
        manager.removeUpdates(this);
        super.onPause();
    }

    private void showCount(int n) {
        prefs.edit().putInt("count", n).apply();
        tasbih.setText("سبحان الله : " + n);
    }

    private void locate() {
        if (checkSelfPermission(Manifest.permission.ACCESS_COARSE_LOCATION) != PackageManager.PERMISSION_GRANTED) {
            requestPermissions(new String[]{Manifest.permission.ACCESS_FINE_LOCATION,
                    Manifest.permission.ACCESS_COARSE_LOCATION}, 1);
            return;
        }
        for (String provider : new String[]{LocationManager.NETWORK_PROVIDER, LocationManager.GPS_PROVIDER}) {
            try {
                Location last = manager.getLastKnownLocation(provider);
                if (last != null) save(last);
                manager.requestSingleUpdate(provider, this, Looper.getMainLooper());
            } catch (SecurityException | IllegalArgumentException ignored) { }
        }
    }

    @Override public void onRequestPermissionsResult(int code, String[] p, int[] results) {
        for (int r : results) {
            if (r == PackageManager.PERMISSION_GRANTED) {
                locate();
                return;
            }
        }
    }

    private void save(Location l) {
        prefs.edit().putFloat("lat", (float) l.getLatitude())
                .putFloat("lng", (float) l.getLongitude()).apply();
        render();
    }

    @Override public void onLocationChanged(Location l) { save(l); }
    @Override public void onStatusChanged(String p, int s, Bundle e) { }
    @Override public void onProviderEnabled(String p) { }
    @Override public void onProviderDisabled(String p) { }

    private void render() {
        if (!prefs.contains("lat")) {
            times.setText("فعّل الموقع واسمح للتطبيق ثم اضغط تحديث الموقع");
            next.setText("");
            return;
        }
        double lat = prefs.getFloat("lat", 0), lng = prefs.getFloat("lng", 0);
        Calendar day = Calendar.getInstance();
        long now = day.getTimeInMillis();
        long[] today = compute(day, lat, lng);
        SimpleDateFormat format = new SimpleDateFormat("HH:mm", Locale.US);

        StringBuilder text = new StringBuilder();
        for (int i = 0; i < 6; i++) {
            text.append(NAMES[i]).append("   ")
                .append(today[i] == 0 ? "—" : format.format(new Date(today[i]))).append('\n');
        }
        times.setText(text.toString());

        for (int d = 0; d < 2; d++) {
            long[] t = d == 0 ? today : compute(day, lat, lng);
            for (int i = 0; i < 6; i++) {
                if (i != 1 && t[i] > now) {
                    long s = (t[i] - now) / 1000;
                    next.setText(String.format(Locale.US, "%s بعد %02d:%02d:%02d",
                            NAMES[i], s / 3600, s / 60 % 60, s % 60));
                    return;
                }
            }
            day.add(Calendar.DATE, 1);
        }
        next.setText("");
    }

    private long[] compute(Calendar local, double lat, double lng) {
        Calendar utc = new GregorianCalendar(TimeZone.getTimeZone("UTC"));
        utc.clear();
        utc.set(local.get(Calendar.YEAR), local.get(Calendar.MONTH), local.get(Calendar.DAY_OF_MONTH));
        long midnight = utc.getTimeInMillis();

        double d = midnight / 86400000.0 + 2440588.0 - lng / 360 - 2451545.0;
        double g = Math.toRadians(357.529 + 0.98560028 * d);
        double q = 280.459 + 0.98564736 * d;
        double l = Math.toRadians(q + 1.915 * Math.sin(g) + 0.020 * Math.sin(2 * g));
        double e = Math.toRadians(23.439 - 0.00000036 * d);
        double ra = Math.toDegrees(Math.atan2(Math.cos(e) * Math.sin(l), Math.cos(l))) / 15;
        double decl = Math.asin(Math.sin(e) * Math.sin(l));
        double eqt = ((q / 15 - ra) % 24 + 24) % 24;
        if (eqt > 12) eqt -= 24;
        double noon = 12 - lng / 15 - eqt;
        double phi = Math.toRadians(lat);

        int m = prefs.getInt("method", 0);
        double fajr = m == 1 ? 18.5 : m == 2 ? 19.5 : 18;
        double asr = -Math.toDegrees(Math.atan(1 / (1 + Math.tan(Math.abs(phi - decl)))));
        double set = noon + angle(0.833, phi, decl);
        boolean ramadan = new android.icu.util.IslamicCalendar(local.getTime())
                .get(android.icu.util.Calendar.MONTH) == android.icu.util.IslamicCalendar.RAMADAN;
        double isha = m == 1 ? set + (ramadan ? 2.0 : 1.5)
                : noon + angle(m == 2 ? 17.5 : 17, phi, decl);

        double[] hours = {noon - angle(fajr, phi, decl), noon - angle(0.833, phi, decl),
                noon, noon + angle(asr, phi, decl), set, isha};
        long[] result = new long[6];
        for (int i = 0; i < 6; i++) {
            result[i] = Double.isNaN(hours[i]) ? 0 : midnight + (long) (hours[i] * 3600000);
        }
        return result;
    }

    private static double angle(double below, double phi, double decl) {
        double c = (-Math.sin(Math.toRadians(below)) - Math.sin(phi) * Math.sin(decl))
                / (Math.cos(phi) * Math.cos(decl));
        return Math.toDegrees(Math.acos(c)) / 15;
    }
}
EOF

echo "Project generated in $R"
