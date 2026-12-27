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

      - name: Generate project
        run: |
          set -euo pipefail
          bash scripts/generate_android_project.sh

      - name: Add adhan, location button and icon
        run: |
          mkdir -p assets/icon
          base64 -d > assets/icon/ic_launcher.png <<'ICON'
          iVBORw0KGgoAAAANSUhEUgAAAJAAAACQCAMAAADQmBKKAAABgFBMVEWzn2rj0aKkjWuhmmOrj2Nk
          cVefZF3Hsow5cF5dWDRza3AjKh9onYudnKJ7exNZknw+gXKGUTGXelSqgT75+f/9/erHtIn//wCU
          fV+foYT/AAB0dJemaCn/f3/DqnzypaUAAP8VUD5/Pz9hNh2dfVXHrHtrk+KfpuH//38/X18AVf9V
          M1V/v7+/qoK////DrH/BrYUTODAYRDorVkfKqGksRzariE5xd1IMKyXVtXS2lFePeEkAAACRhVdQ
          ZkswZVQZVUawmGdPVjkqOSiLaDZvVzAaTEFrakeQlm3o2LLmyYhLSS6ypXMkTELu1ZTNuYtyh2dK
          W0NzZDrCm1n45qyZczsPJByKi2ROhXJTdFjXw45KeWY1UjykfEVuSCnJol3Zyad2glyjeTs5dGVP
          OSOFWjHx5sizqYYbY1Dkw3y0l2YEGxjivHX89c5SNBxJKRiLa0PCnmFylHcqKRuZonr+87dlOyOr
          jFuzs4ipjGHcwHtmmoXp3cAvMh2UpoNXk4ON8WZLAAAAgHRSTlPv918Upf8P9v//Cf//DQP////k
          /gL/nwFb/wEIBAKpAwH/BP+l0wcLAggDDwSBBHhr/////v/+///+/v8A//////7///7//////v7/
          ///+/v////7+/v/////+///+//7///7////////+2v/+/v/////////+/9f///7//////z/CCvQA
          AC9rSURBVHjanZyJQ9vItuYhSyfppJe7L+/e+/b3Zp/RUlWSCpUsybKEJWzLBu8GzBKaC0lDQqdJ
          0kn/6/Odkm0g3XfmzVQg2NhYP539VJW0tnF3/O4z/PfZ/f/120eP2hjj9v/HcJfDdu2/Mf71L3+5
          d//zjY0v7//xE4C1O89+/fcbG/fv/Xa9uUmjVY3mT8bihc3N7U/G5s37l0y3xx6NxWO88q8P7v07
          jve7vw10H8L57+s4zOZqtG7G/42Gxs0bx+7PIS3Jel6vt2e77tq9z/Vhfxbo1/c3Pv+fY02D/5rt
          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
          395flyaJCX6NAAAAAElFTkSuQmCC
          ICON
          set -euo pipefail

          R="android_build/app"
          mkdir -p "$R/src/main/res/raw"
          for ext in mp3 ogg; do
            if [ -s "assets/audio/adhan.$ext" ]; then
              cp "assets/audio/adhan.$ext" "$R/src/main/res/raw/adhan.$ext"
              break
            fi
          done

          if [ -s "assets/icon/ic_launcher.png" ]; then
            mkdir -p "$R/src/main/res/mipmap-xxxhdpi"
            cp "assets/icon/ic_launcher.png" "$R/src/main/res/mipmap-xxxhdpi/ic_launcher.png"
          fi

          python3 - <<'PY'
          import re
          R = "android_build/app/"
          J = R + "src/main/java/com/waqar/almuslim/"

          def edit(path, old, new):
              s = open(path, encoding="utf-8").read()
              s, n = re.subn(old, lambda m: new.replace("@@", m.group(0)), s, count=1)
              if n != 1:
                  raise SystemExit("لم يوجد الموضع في " + path + ": " + old)
              open(path, "w", encoding="utf-8").write(s)

          edit(R + "build.gradle", r"implementation 'androidx\.appcompat",
               "implementation platform('org.jetbrains.kotlin:kotlin-bom:1.8.22')\n    @@")
          edit(R + "src/main/AndroidManifest.xml", r"<application",
               '<uses-permission android:name="android.permission.USE_EXACT_ALARM" />\n'
               '    <uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM" android:maxSdkVersion="32" />\n    @@')

          main = J + "MainActivity.java"
          edit(main, r"am\.setAndAllowWhileIdle\(", "am.setExactAndAllowWhileIdle(")
          edit(J + "BootReceiver.java", r"am\.setAndAllowWhileIdle\(", "am.setExactAndAllowWhileIdle(")
          edit(main, r"if \(webView != null\) notifyDndState\(\);",
               "@@\n        if (webView != null && hasLocationPerm()) fetchLocation();")
          edit(main, r"new LocationListener\(\) \{",
               "@@\n                        @Override public void onStatusChanged(String p, int s, Bundle e) { }\n"
               "                        @Override public void onProviderEnabled(@NonNull String p) { }\n"
               "                        @Override public void onProviderDisabled(@NonNull String p) { }")
          edit(main, r"@JavascriptInterface\s+public void openDndSettings",
               "@JavascriptInterface\n        public void openLocationSettings() {\n"
               "            startActivity(new Intent(Settings.ACTION_LOCATION_SOURCE_SETTINGS));\n        }\n\n        @@")

          svc = J + "AdhanService.java"
          edit(svc, r"private Ringtone ringtone;", "private android.media.MediaPlayer player;")
          edit(svc, r"(?s)private void playAlert\(\).*?(?=private Notification buildNotification)",
          '''private void playAlert() {
                  stopRingtone();
                  try {
                      int raw = getResources().getIdentifier("adhan", "raw", getPackageName());
                      Uri uri = raw == 0 ? RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
                              : Uri.parse("android.resource://" + getPackageName() + "/" + raw);
                      player = new android.media.MediaPlayer();
                      player.setAudioAttributes(new android.media.AudioAttributes.Builder()
                              .setUsage(android.media.AudioAttributes.USAGE_ALARM).build());
                      player.setWakeMode(this, android.os.PowerManager.PARTIAL_WAKE_LOCK);
                      player.setDataSource(this, uri);
                      player.setOnCompletionListener(p -> {
                          stopForeground(false);
                          stopSelf();
                      });
                      player.prepare();
                      player.start();
                  } catch (Exception e) {
                      stopForeground(false);
                      stopSelf();
                  }
              }

              private void stopRingtone() {
                  if (player != null) {
                      player.release();
                      player = null;
                  }
              }

              ''')
          edit(svc, r"stopRingtone\(\);\s+restoreNormalRinger\(\);",
               'startForeground(NOTIF_ID, buildNotification("الصلاة", "none", 0));\n            @@')
          edit(svc, r"applyRingerMode\(mode, durationMin\);",
               "@@\n        if (!adhanOn) {\n            stopForeground(false);\n            stopSelf();\n        }")
          edit(svc, r"PendingIntent\.getService\(\s*this, 505,", "PendingIntent.getForegroundService(\n                        this, 505,")
          edit(svc, r"alm\.setAndAllowWhileIdle\(", "alm.setExactAndAllowWhileIdle(")
          # getForegroundService يتطلب Android 8
          edit(R + "build.gradle", r"minSdk 23", "minSdk 26")

          page = R + "src/main/assets/index.html"
          edit(page, r'<button class="gps-btn" type="button" onclick="detectLocation\(\)">',
               '<button class="gps-btn" type="button" onclick="Android.openLocationSettings()">فتح الموقع</button>\n      @@')
          import os
          if os.path.exists(R + "src/main/res/mipmap-xxxhdpi/ic_launcher.png"):
              edit(R + "src/main/AndroidManifest.xml", r"<application", '@@ android:icon="@mipmap/ic_launcher"')

          print("تمت إضافة صوت الأذان وزر الموقع")
          PY

      - name: Setup Gradle 8.7 and build APK
        run: |
          set -euo pipefail
          cd android_build
          curl -fsSL https://services.gradle.org/distributions/gradle-8.7-bin.zip -o /tmp/gradle.zip
          unzip -q /tmp/gradle.zip -d /tmp/gradle
          /tmp/gradle/gradle-8.7/bin/gradle clean assembleDebug
          mkdir -p /tmp/output
          cp app/build/outputs/apk/debug/app-debug.apk /tmp/output/

      - name: Upload Debug APK
        uses: actions/upload-artifact@v4
        with:
          name: Waqar-Al-Muslim-Debug-APK
          path: /tmp/output/app-debug.apk
          if-no-files-found: error
