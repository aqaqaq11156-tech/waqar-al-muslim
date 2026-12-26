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
        if (ACTION_STOP_ADHAN.equals(action)) {
            stopRingtone();
            restoreNormalRinger();
            stopForeground(Service.STOP_FOREGROUND_REMOVE);
            stopSelf();
            return START_NOT_STICKY;
        }

        if (ACTION_RESTORE_RINGER.equals(action)) {
            restoreNormalRinger();
            stopForeground(Service.STOP_FOREGROUND_REMOVE);
            stopSelf();
            return START_NOT_STICKY;
        }

        String prayer = intent.getStringExtra(EXTRA_PRAYER);
        if (prayer == null || prayer.trim().isEmpty()) {
            prayer = "الصلاة";
        }

        String mode = intent.getStringExtra(PrayerAlarmReceiver.EXTRA_MODE);
        if (mode == null) {
            mode = "none";
        }

        int durationMin = intent.getIntExtra(PrayerAlarmReceiver.EXTRA_DURATION, 0);
        boolean adhanOn = intent.getBooleanExtra(PrayerAlarmReceiver.EXTRA_ADHAN_ON, true);

        Notification notification = buildNotification(prayer);
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(NOTIF_ID, notification, ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK);
        } else {
            startForeground(NOTIF_ID, notification);
        }

        if ("silent".equals(mode) || "vibrate".equals(mode)) {
            applyRingerMode(mode);
        }

        if (adhanOn && ACTION_START_ADHAN.equals(action)) {
            playAdhanSound();
        } else if (!adhanOn) {
            stopRingtone();
        }

        return START_NOT_STICKY;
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
        Uri alarmUri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM);
        if (alarmUri == null) {
            alarmUri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION);
        }
        if (alarmUri == null) {
            return;
        }

        ringtone = RingtoneManager.getRingtone(this, alarmUri);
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
        if (am == null) {
            return;
        }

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
        if (!ringerChanged || previousRingerMode == -1) {
            return;
        }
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
            if (nm == null) {
                return;
            }

            NotificationChannel adhanChannel = new NotificationChannel(
                    CHANNEL_ADHAN,
                    "تنبيه الأذان",
                    NotificationManager.IMPORTANCE_HIGH
            );
            adhanChannel.setDescription("قناة إشعارات الأذان والخدمة الأمامية");

            NotificationChannel reminderChannel = new NotificationChannel(
                    CHANNEL_REMINDER,
                    "تذكير الصلاة",
                    NotificationManager.IMPORTANCE_DEFAULT
            );

            nm.createNotificationChannel(adhanChannel);
            nm.createNotificationChannel(reminderChannel);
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
