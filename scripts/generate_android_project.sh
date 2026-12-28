#!/usr/bin/env bash
set -euo pipefail
R=android_build
rm -rf "$R"
M=$R/app/src/main
J=$M/java/com/waqar/almuslim
mkdir -p $J $M/assets $M/res/raw $M/res/mipmap-xxxhdpi
cat > $R/settings.gradle <<'EOF'
pluginManagement { repositories { google(); mavenCentral(); gradlePluginPortal() } }
dependencyResolutionManagement { repositories { google(); mavenCentral() } }
rootProject.name = 'waqar'
include ':app'
EOF
echo "plugins { id 'com.android.application' version '8.2.2' apply false }" > $R/build.gradle
echo "org.gradle.jvmargs=-Xmx2g -Dfile.encoding=UTF-8" > $R/gradle.properties
cat > $R/app/build.gradle <<'EOF'
plugins { id 'com.android.application' }
android {
  namespace 'com.waqar.almuslim'
  compileSdk 34
  defaultConfig { applicationId 'com.waqar.almuslim'; minSdk 27; targetSdk 34; versionCode 22; versionName '3.0' }
  compileOptions { sourceCompatibility JavaVersion.VERSION_17; targetCompatibility JavaVersion.VERSION_17 }
}
EOF
if [ -s assets/audio/adhan.mp3 ]; then cp assets/audio/adhan.mp3 $M/res/raw/adhan.mp3; fi
base64 -d > $M/res/mipmap-xxxhdpi/ic_launcher.png <<'ICON'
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
vynv//i4tO0wvMQXRhiGnhd6+r9L/Wqvt0D68meB7v964946iX17c2xzWT9OfmYc14+PjxeP6nV8
J91ut17vdpOEvml88ofHye7Pfo7kIdRGSH+5v/HnL38K9MXG57/d/I6AbF5PkjzP2U9GnITp67wf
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
395flyaJCX6NAAAAAElFTkSuQmCC
ICON
cat > $M/AndroidManifest.xml <<'EOF'
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_NOTIFICATION_POLICY"/>
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.USE_EXACT_ALARM"/>
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM" android:maxSdkVersion="32"/>
<uses-permission android:name="android.permission.USE_FULL_SCREEN_INTENT"/>
<uses-permission android:name="android.permission.FOREGROUND_SERVICE"/>
<uses-permission android:name="android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK"/>
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
<uses-permission android:name="android.permission.REQUEST_IGNORE_BATTERY_OPTIMIZATIONS"/>
<uses-permission android:name="android.permission.WAKE_LOCK"/>
<application android:label="وقار المسلم" android:icon="@mipmap/ic_launcher" android:supportsRtl="true"
  android:theme="@android:style/Theme.Material.NoActionBar">
  <activity android:name=".MainActivity" android:exported="true">
    <intent-filter><action android:name="android.intent.action.MAIN"/><category android:name="android.intent.category.LAUNCHER"/></intent-filter>
  </activity>
  <activity android:name=".AlarmActivity" android:exported="false"/>
  <service android:name=".AdhanService" android:exported="false" android:foregroundServiceType="mediaPlayback"/>
  <receiver android:name=".Alarms" android:exported="true">
    <intent-filter><action android:name="android.intent.action.BOOT_COMPLETED"/><action android:name="android.intent.action.MY_PACKAGE_REPLACED"/></intent-filter>
  </receiver>
</application>
</manifest>
EOF
cat > $J/Alarms.java <<'EOF'
package com.waqar.almuslim;
import android.app.*;
import android.content.*;
import android.media.AudioManager;
import org.json.*;

public class Alarms extends BroadcastReceiver {
  static void set(Context c, int code, long at, Intent i) {
    PendingIntent p = PendingIntent.getBroadcast(c, code, i, PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
    AlarmManager a = c.getSystemService(AlarmManager.class);
    try { a.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, p); }
    catch (SecurityException e) { a.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, p); }
  }

  static void schedule(Context c, String json) {
    c.getSharedPreferences("w", 0).edit().putString("events", json).apply();
    AlarmManager a = c.getSystemService(AlarmManager.class);
    for (int n = 0; n < 40; n++) {
      PendingIntent old = PendingIntent.getBroadcast(c, n, new Intent(c, Alarms.class).setAction("adhan"),
          PendingIntent.FLAG_NO_CREATE | PendingIntent.FLAG_IMMUTABLE);
      if (old != null) a.cancel(old);
    }
    try {
      JSONArray list = new JSONArray(json);
      for (int n = 0; n < list.length() && n < 40; n++) {
        JSONObject o = list.getJSONObject(n);
        if (o.getLong("t") <= System.currentTimeMillis()) continue;
        set(c, n, o.getLong("t"), new Intent(c, Alarms.class).setAction("adhan")
            .putExtra("name", o.getString("name")).putExtra("sound", o.getString("sound"))
            .putExtra("mode", o.getString("mode")).putExtra("dur", o.getInt("dur")));
      }
    } catch (JSONException ignored) { }
  }

  @Override public void onReceive(Context c, Intent i) {
    SharedPreferences s = c.getSharedPreferences("w", 0);
    AudioManager audio = c.getSystemService(AudioManager.class);
    boolean dnd = c.getSystemService(NotificationManager.class).isNotificationPolicyAccessGranted();
    if ("restore".equals(i.getAction())) {
      if (dnd && s.contains("ringer")) audio.setRingerMode(s.getInt("ringer", AudioManager.RINGER_MODE_NORMAL));
      s.edit().remove("ringer").apply();
    } else if ("adhan".equals(i.getAction())) {
      if (!"off".equals(i.getStringExtra("sound"))) {
        c.startForegroundService(new Intent(c, AdhanService.class).putExtras(i));
      }
      String mode = i.getStringExtra("mode");
      if (dnd && !"none".equals(mode)) {
        if (!s.contains("ringer")) s.edit().putInt("ringer", audio.getRingerMode()).apply();
        audio.setRingerMode("silent".equals(mode) ? AudioManager.RINGER_MODE_SILENT : AudioManager.RINGER_MODE_VIBRATE);
        set(c, 500, System.currentTimeMillis() + i.getIntExtra("dur", 25) * 60000L,
            new Intent(c, Alarms.class).setAction("restore"));
      }
    } else {
      schedule(c, s.getString("events", "[]"));
      if (s.contains("ringer")) set(c, 500, System.currentTimeMillis() + 60000, new Intent(c, Alarms.class).setAction("restore"));
    }
  }
}
EOF
cat > $J/AdhanService.java <<'EOF'
package com.waqar.almuslim;
import android.app.*;
import android.content.*;
import android.media.*;
import android.net.Uri;
import android.os.IBinder;

public class AdhanService extends Service {
  private MediaPlayer player;

  @Override public int onStartCommand(Intent i, int flags, int id) {
    if (i == null || "stop".equals(i.getAction())) { stopSelf(); return START_NOT_STICKY; }
    String name = i.getStringExtra("name");
    NotificationManager nm = getSystemService(NotificationManager.class);
    NotificationChannel ch = new NotificationChannel("adhan", "الأذان", NotificationManager.IMPORTANCE_HIGH);
    ch.setSound(null, null);
    nm.createNotificationChannel(ch);
    PendingIntent open = PendingIntent.getActivity(this, 1,
        new Intent(this, AlarmActivity.class).putExtra("name", name),
        PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
    PendingIntent stop = PendingIntent.getService(this, 2,
        new Intent(this, AdhanService.class).setAction("stop"), PendingIntent.FLAG_IMMUTABLE);
    startForeground(1, new Notification.Builder(this, "adhan")
        .setSmallIcon(android.R.drawable.ic_lock_idle_alarm)
        .setContentTitle("حان وقت صلاة " + name)
        .setCategory(Notification.CATEGORY_ALARM)
        .setContentIntent(open).setFullScreenIntent(open, true)
        .addAction(new Notification.Action.Builder(null, "إيقاف الأذان", stop).build())
        .build());
    if (player != null) player.release();
    int raw = getResources().getIdentifier("adhan", "raw", getPackageName());
    Uri uri = "adhan".equals(i.getStringExtra("sound")) && raw != 0
        ? Uri.parse("android.resource://" + getPackageName() + "/" + raw)
        : RingtoneManager.getDefaultUri(RingtoneManager.TYPE_RINGTONE);
    try {
      player = new MediaPlayer();
      player.setAudioAttributes(new AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_ALARM).build());
      player.setWakeMode(this, android.os.PowerManager.PARTIAL_WAKE_LOCK);
      player.setDataSource(this, uri);
      player.setOnCompletionListener(p -> stopSelf());
      player.prepare();
      player.start();
      new android.os.Handler(getMainLooper()).postDelayed(this::stopSelf, 300000);
    } catch (Exception e) { stopSelf(); }
    return START_NOT_STICKY;
  }

  @Override public void onDestroy() {
    if (player != null) { player.release(); player = null; }
  }

  @Override public IBinder onBind(Intent i) { return null; }
}
EOF
cat > $J/AlarmActivity.java <<'EOF'
package com.waqar.almuslim;
import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.widget.*;

public class AlarmActivity extends Activity {
  @Override protected void onCreate(Bundle b) {
    super.onCreate(b);
    setShowWhenLocked(true);
    setTurnScreenOn(true);
    LinearLayout box = new LinearLayout(this);
    box.setOrientation(LinearLayout.VERTICAL);
    box.setGravity(android.view.Gravity.CENTER);
    box.setBackgroundColor(0xFF06261F);
    box.setPadding(60, 60, 60, 60);
    TextView t = new TextView(this);
    t.setText("۞\nحان وقت صلاة " + getIntent().getStringExtra("name") + "\n"
        + new java.text.SimpleDateFormat("HH:mm", java.util.Locale.US).format(new java.util.Date()));
    t.setTextSize(32);
    t.setTextColor(0xFFF2D58A);
    t.setGravity(android.view.Gravity.CENTER);
    box.addView(t);
    Button stop = new Button(this);
    stop.setText("إيقاف الأذان");
    stop.setTextSize(20);
    stop.setOnClickListener(v -> {
      stopService(new Intent(this, AdhanService.class));
      finish();
    });
    box.addView(stop);
    setContentView(box);
  }
}
EOF
cat > $J/MainActivity.java <<'EOF'
package com.waqar.almuslim;
import android.Manifest;
import android.app.*;
import android.content.*;
import android.location.*;
import android.net.Uri;
import android.os.*;
import android.provider.Settings;
import android.webkit.*;
import java.util.Locale;

public class MainActivity extends Activity implements LocationListener {
  private WebView web;

  @Override protected void onCreate(Bundle b) {
    super.onCreate(b);
    getWindow().setStatusBarColor(0xFF06261F);
    getWindow().setNavigationBarColor(0xFF06261F);
    web = new WebView(this);
    web.getSettings().setJavaScriptEnabled(true);
    web.getSettings().setDomStorageEnabled(true);
    web.addJavascriptInterface(new Bridge(), "Android");
    web.setWebViewClient(new WebViewClient() {
      @Override public void onPageFinished(WebView v, String url) { locate(); }
    });
    setContentView(web);
    web.loadUrl("file:///android_asset/index.html");
    requestPermissions(new String[]{Manifest.permission.ACCESS_FINE_LOCATION,
        Manifest.permission.ACCESS_COARSE_LOCATION, "android.permission.POST_NOTIFICATIONS"}, 1);
  }

  @Override protected void onResume() { super.onResume(); locate(); }
  @Override protected void onPause() {
    getSystemService(LocationManager.class).removeUpdates(this);
    super.onPause();
  }
  @Override public void onRequestPermissionsResult(int c, String[] p, int[] r) { locate(); }

  private void locate() {
    LocationManager lm = getSystemService(LocationManager.class);
    for (String p : lm.getProviders(true)) {
      try {
        Location last = lm.getLastKnownLocation(p);
        if (last != null) send(last);
        lm.requestLocationUpdates(p, 60000, 500, this, Looper.getMainLooper());
      } catch (SecurityException ignored) { }
    }
  }

  private void send(Location l) {
    final double lat = l.getLatitude(), lng = l.getLongitude();
    new Thread(() -> {
      try {
        java.util.List<Address> found = new Geocoder(this, new Locale("ar")).getFromLocation(lat, lng, 1);
        if (found == null || found.isEmpty()) return;
        Address a = found.get(0);
        String city = a.getLocality() != null ? a.getLocality() : a.getAdminArea();
        if (city == null) return;
        String js = "window.onCity&&onCity(" + lat + "," + lng + "," + org.json.JSONObject.quote(city) + ")";
        runOnUiThread(() -> web.evaluateJavascript(js, null));
      } catch (Exception ignored) { }
    }).start();
    web.evaluateJavascript(String.format(Locale.US, "window.onLoc&&onLoc(%f,%f)", l.getLatitude(), l.getLongitude()), null);
  }
  @Override public void onLocationChanged(Location l) { send(l); }
  @Override public void onStatusChanged(String p, int s, Bundle e) { }
  @Override public void onProviderEnabled(String p) { }
  @Override public void onProviderDisabled(String p) { }

  public class Bridge {
    @JavascriptInterface public void relocate() { runOnUiThread(MainActivity.this::locate); }

    @JavascriptInterface public void schedule(String json) { Alarms.schedule(MainActivity.this, json); }

    @JavascriptInterface public void test(String name, String sound) {
      startForegroundService(new Intent(MainActivity.this, AdhanService.class)
          .putExtra("name", name).putExtra("sound", sound));
      startActivity(new Intent(MainActivity.this, AlarmActivity.class).putExtra("name", name));
    }

    @JavascriptInterface public String nextPhoneAlarm() {
      AlarmManager.AlarmClockInfo n = getSystemService(AlarmManager.class).getNextAlarmClock();
      return n == null ? "0" : String.valueOf(n.getTriggerTime());
    }

    @JavascriptInterface public void open(String what) {
      Uri pkg = Uri.parse("package:" + getPackageName());
      Intent i;
      if (what.equals("dnd")) i = new Intent(Settings.ACTION_NOTIFICATION_POLICY_ACCESS_SETTINGS);
      else if (what.equals("location")) i = new Intent(Settings.ACTION_LOCATION_SOURCE_SETTINGS);
      else if (what.equals("battery")) i = new Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS, pkg);
      else if (what.equals("exact") && Build.VERSION.SDK_INT >= 31 && Build.VERSION.SDK_INT < 33)
        i = new Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM, pkg);
      else i = new Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, pkg);
      try { startActivity(i); } catch (Exception ignored) { }
    }
  }
}
EOF
# إعلانات نصية فقط: سطر لكل إعلان في assets/ads.txt
python3 - "$M/assets/ads.js" <<'PY'
import json, os, sys
ads = []
if os.path.exists("assets/ads.txt"):
    ads = [l.strip() for l in open("assets/ads.txt", encoding="utf-8") if l.strip()]
ads = ads or ["مساحة إعلانية للمشاريع الحلال"]
open(sys.argv[1], "w", encoding="utf-8").write("var ADS=" + json.dumps(ads, ensure_ascii=False) + ";")
PY
cat > $M/assets/index.html <<'EOF'
<!DOCTYPE html>
<html lang="ar" dir="rtl"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<style>
*{box-sizing:border-box}
body{margin:0;padding:14px 14px 30px;font-family:serif;color:#f8f1dc;background:#06261f url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='80' height='80' fill='none' stroke='%23d4af37' stroke-opacity='.16'%3E%3Cpath d='M20 20h40v40H20zM40 12l28 28-28 28-28-28zM0 40h12M68 40h12M40 0v12M40 68v12'/%3E%3C/svg%3E")}
h1{text-align:center;color:#f2d58a;margin:6px 0;font-size:32px}
.sub{text-align:center;color:#c9d8d0;font-size:14px}
.card{margin-top:12px;border:1px solid #d4af37;border-radius:18px;padding:14px;background:linear-gradient(135deg,#0f4a3b,#0a1f3d);box-shadow:0 8px 18px #0008}
.hero{text-align:center;border-radius:90px 90px 18px 18px;padding-top:26px}
.big{font-size:32px;color:#f2d58a;font-weight:bold}
button,.gate{border:1px solid #d4af37;border-radius:14px;color:#f8f1dc;background:linear-gradient(115deg,transparent 40%,#ffffff24 45%,transparent 52%),linear-gradient(200deg,transparent 60%,#ffffff14 63%,transparent 68%),linear-gradient(160deg,#1c6b55,#0b2f2a 60%,#12264a);box-shadow:inset 0 1px 2px #fff4,0 5px 10px #0007;font:bold 16px serif;padding:12px}
.gate{display:flex;justify-content:space-between;align-items:center;margin-top:10px;width:100%;text-align:right}
.gate small{display:block;color:#e8c977;font-weight:normal}
.row{display:flex;gap:8px;margin-top:8px}.row>*{flex:1}
.sel{background:linear-gradient(135deg,#f4dc8c,#b8902f);color:#10241e}
#modal{position:fixed;inset:0;background:#000b;display:none;align-items:flex-end}
#box{width:100%;max-height:94vh;overflow:auto;background:#082c24;border:2px solid #d4af37;border-radius:90px 90px 0 0;padding:30px 16px}
.lbl{margin-top:14px;color:#e8c977}
.val{text-align:center;align-self:center;font-size:20px}
</style></head><body>
<h1>وقار المسلم</h1><div class="sub" id="date"></div>
<div class="card hero"><div>الصلاة القادمة</div><div class="big" id="next">—</div><div class="big" id="count" dir="ltr"></div></div>
<div class="card" style="text-align:center"><div id="loc"></div></div><div class="sub" id="warn"></div>
<div id="list"></div>
<div class="row"><button onclick="adhkar()">الأذكار</button><button onclick="tasbih()">المسبحة</button></div>
<div class="row"><button onclick="perms()">الصلاحيات</button><button onclick="about()">نبذة وإرشاد</button></div>
<div class="card" id="ad" style="display:none;text-align:center"><small style="color:#e8c977">إعلان</small><div id="adt"></div></div>
<div id="modal"><div id="box"></div></div>
<script src="ads.js"></script>
<script>
var CITIES={'الجزائر العاصمة':[36.75,3.06],'وهران':[35.70,-0.63],'قسنطينة':[36.37,6.61],'باتنة':[35.56,6.17],'سطيف':[36.19,5.41],'عنابة':[36.90,7.77],'البليدة':[36.47,2.83],'بسكرة':[34.85,5.73],'تلمسان':[34.88,-1.31],'بجاية':[36.75,5.08],'تيزي وزو':[36.71,4.05],'المسيلة':[35.71,4.54],'الجلفة':[34.67,3.26],'تبسة':[35.40,8.12],'خنشلة':[35.44,7.14],'أم البواقي':[35.88,7.11],'سكيكدة':[36.88,6.91],'الشلف':[36.17,1.33],'تيارت':[35.37,1.32],'ورقلة':[31.95,5.33],'الوادي':[33.37,6.86],'غرداية':[32.49,3.67],'بشار':[31.62,-2.22],'أدرار':[27.87,-0.29],'تمنراست':[22.79,5.52],'تونس':[36.81,10.18],'طرابلس':[32.89,13.19],'الرباط':[34.02,-6.84],'القاهرة':[30.04,31.24],'مكة المكرمة':[21.42,39.83],'المدينة المنورة':[24.47,39.61],'القدس':[31.78,35.23]};
var CITY='',GEO=load('geo',null);
window.onCity=function(a,b,n){GEO=[a,b,n];save('geo',GEO);draw()};
function near(){var best='',d=0.6;for(var n in CITIES){var x=Math.hypot(CITIES[n][0]-L[0],(CITIES[n][1]-L[1])*Math.cos(r(L[0])));if(x<d){d=x;best=n}}return best}
function ad(now,t){var busy=t.some(function(x,i){return now>=x-600000&&now<x+P[i].dur*60000+300000});
  $('ad').style.display=busy?'none':'block';$('adt').textContent=ADS[Math.floor(now/30000)%ADS.length]}
var N=['الفجر','الظهر','العصر','المغرب','العشاء'];
function load(k,d){try{return JSON.parse(localStorage.getItem(k))||d}catch(e){return d}}
function save(k,v){localStorage.setItem(k,JSON.stringify(v))}
var P=load('p',N.map(function(n,i){return{off:0,dur:i?25:35,sound:'adhan',mode:'silent'}}));
var L=load('l',null),cur=-1,last='';
function $(i){return document.getElementById(i)}
function r(d){return d*Math.PI/180}
function times(date){
  var D=Date.UTC(date.getFullYear(),date.getMonth(),date.getDate()),d=D/86400000+2440588-L[1]/360-2451545;
  var g=r(357.529+.98560028*d),q=280.459+.98564736*d,l=r(q+1.915*Math.sin(g)+.02*Math.sin(2*g)),e=r(23.439-3.6e-7*d);
  var ra=Math.atan2(Math.cos(e)*Math.sin(l),Math.cos(l))*180/Math.PI/15,dec=Math.asin(Math.sin(e)*Math.sin(l));
  var eq=((q/15-ra)%24+24)%24;if(eq>12)eq-=24;
  var noon=12-L[1]/15-eq,f=r(L[0]);
  function h(a){var x=(-Math.sin(r(a))-Math.sin(f)*Math.sin(dec))/(Math.cos(f)*Math.cos(dec));return Math.acos(Math.max(-1,Math.min(1,x)))*180/Math.PI/15}
  var asr=-Math.atan(1/(1+Math.tan(Math.abs(f-dec))))*180/Math.PI;
  return [noon-h(18),noon,noon+h(asr),noon+h(.833),noon+h(17)].map(function(x,i){return D+Math.round(x*60+P[i].off)*60000});
}
function hm(t){var d=new Date(t);return ('0'+d.getHours()).slice(-2)+':'+('0'+d.getMinutes()).slice(-2)}
function events(){
  var out=[],d=new Date();
  for(var k=0;k<7;k++){times(d).forEach(function(t,i){if(t>Date.now())out.push({t:t,name:N[i],sound:P[i].sound,mode:P[i].mode,dur:P[i].dur})});d.setDate(d.getDate()+1)}
  return out;
}
function draw(){
  var now=new Date();
  $('date').textContent=now.toLocaleDateString('ar-u-ca-islamic',{day:'numeric',month:'long',year:'numeric'});
  if(!L){$('loc').innerHTML='شغّل الموقع واسمح به <button onclick="Android.open(\'location\')">فتح الموقع</button>';return}
  var cn=GEO&&Math.hypot(GEO[0]-L[0],GEO[1]-L[1])<0.2?GEO[2]:'',nr=cn?'':near();if(nr)cn='قرب '+nr;$('loc').textContent='المواقيت مضبوطة على: '+(cn?cn:'موقعك '+L[0].toFixed(2)+' ، '+L[1].toFixed(2))+' (تلقائياً)';
  var t=times(now),ev=events(),e=ev[0];ad(now.getTime(),t);
  if(e){var s=Math.floor((e.t-now)/1000);$('next').textContent=e.name;$('count').textContent=Math.floor(s/3600)+':'+('0'+Math.floor(s/60)%60).slice(-2)+':'+('0'+s%60).slice(-2)}
  var modes={silent:'صامت',vibrate:'اهتزاز',none:'بدون تغيير'};
  var html=t.map(function(x,i){return '<button class="gate" onclick="gate('+i+')"><span>بوابة '+N[i]+'<small>'+modes[P[i].mode]+(P[i].mode=='none'?'':' '+P[i].dur+' دقيقة')+'</small></span><span class="big">'+hm(x)+'</span></button>'}).join('');
  if(html!=$('list').dataset.h){$('list').innerHTML=html;$('list').dataset.h=html}
  var a=+Android.nextPhoneAlarm();
  $('warn').textContent=a&&ev.some(function(v){return a>=v.t&&a<v.t+v.dur*60000})?'⚠️ منبه هاتفك القادم يقع أثناء وقت صمت الصلاة':'';
  var key=JSON.stringify([L[0].toFixed(2),L[1].toFixed(2),P,now.getDate()]);
  if(key!=last){last=key;Android.schedule(JSON.stringify(ev))}
}
window.onLoc=function(a,b){if(CITY)return;L=[a,b];save('l',L);draw()};
function show(h){$('box').innerHTML=h+'<div class="row"><button onclick="hide()">إغلاق</button></div>';$('modal').style.display='flex'}
function hide(){$('modal').style.display='none'}
function set(k,v){P[cur][k]=v;save('p',P);gate(cur);draw()}
function opts(k,list){return '<div class="row">'+list.map(function(o){return '<button class="'+(P[cur][k]==o[0]?'sel':'')+'" onclick="set(\''+k+'\',\''+o[0]+'\')">'+o[1]+'</button>'}).join('')+'</div>'}
function step(k,n,label){return '<div class="row"><button onclick="set(\''+k+'\',P[cur].'+k+'-'+n+')">−</button><span class="val">'+label+'</span><button onclick="set(\''+k+'\',P[cur].'+k+'+'+n+')">+</button></div>'}
function gate(i){
  cur=i;var p=P[i];p.dur=Math.max(5,Math.min(120,p.dur));
  show('<h1>بوابة '+N[i]+'</h1><div class="big" style="text-align:center">'+(L?hm(times(new Date())[i]):'--:--')+'</div>'
  +'<div class="lbl">تعديل الوقت</div>'+step('off',1,p.off+' د')+'<div class="row"><button onclick="set(\'off\',0)">الحساب التلقائي</button></div>'
  +'<div class="lbl">مدة الصمت</div>'+step('dur',5,p.dur+' دقيقة')
  +'<div class="lbl">التنبيه</div>'+opts('sound',[['adhan','أذان'],['ring','رنين الهاتف'],['off','بلا صوت']])
  +'<div class="lbl">وضع الهاتف</div>'+opts('mode',[['silent','صامت'],['vibrate','اهتزاز'],['none','بدون']])
  +'<div class="row"><button onclick="Android.test(N[cur],P[cur].sound==\'off\'?\'ring\':P[cur].sound)">تجربة الأذان</button></div>');
}
function perms(){show('<h1>الصلاحيات</h1>'+[['dnd','عدم الإزعاج','ليتحول الهاتف إلى الصامت'],['exact','المنبهات الدقيقة','ليأتي الأذان في وقته'],['battery','استثناء البطارية','كي لا يوقف النظام التطبيق'],['location','تشغيل الموقع','لحساب المواقيت'],['app','أذونات التطبيق','الموقع والإشعارات']].map(function(x){return '<div class="row"><button onclick="Android.open(\''+x[0]+'\')">'+x[1]+'</button></div><div class="sub">'+x[2]+'</div>'}).join(''))}
function about(){show('<h1>وقار المسلم</h1><p>تطبيق يحفظ وقار المسجد: مواقيت محسوبة دون إنترنت، وأذان، وصمت تلقائي ثم استعادة الرنين.</p><p>أولاً فعّل الصلاحيات، ثم اضغط على كل بوابة لمطابقة وقتها مع مسجدك.</p>')}
function adhkar(){show('<h1>الأذكار</h1>'+[['أستغفر الله',3],['سبحان الله',33],['الحمد لله',33],['الله أكبر',33],['سبحان الله وبحمده',100],['لا حول ولا قوة إلا بالله',10]].map(function(x){return '<div class="row"><button onclick="var s=this.lastChild;if(+s.textContent)s.textContent--">'+x[0]+' — <b>'+x[1]+'</b></button></div>'}).join(''))}
function tasbih(){var c=load('c',0);show('<h1>المسبحة</h1><div class="row"><button style="height:180px;font-size:48px" onclick="var n=load(\'c\',0)+1;save(\'c\',n);this.textContent=n">'+c+'</button></div><div class="row"><button onclick="save(\'c\',0);tasbih()">تصفير</button></div>')}
draw();setInterval(draw,1000);
</script></body></html>
EOF
echo "تم توليد المشروع"
