WAQAR AL-MUSLIM (وقار المسلم)

COMPLETE MASTER SPECIFICATION & EXECUTION CONTRACT

0. ROLE AND OBJECTIVE

Act as a senior Android engineer, software architect, UI/UX designer, QA engineer, and CI/CD engineer.

Your task is to inspect, repair, complete, and deliver the existing Waqar Al-Muslim (وقار المسلم) project as a real, working Android application.

The final deliverables must include:

1. A complete Android Studio project.
2. A genuine installable Debug APK.
3. The complete project source code.
4. A ZIP archive containing the source project.
5. A working GitHub Actions build pipeline.
6. Clear build and installation instructions in Arabic.

Do not merely explain how to build the application. Perform the actual implementation in the available repository and build environment.

---

1. NON-NEGOTIABLE EXECUTION RULES

1. Inspect the entire existing repository before changing anything.
2. Preserve useful existing code and assets where appropriate.
3. Identify incomplete, incorrect, duplicated, or nonfunctional components.
4. Repair the actual source files, not just the GitHub Actions workflow.
5. Do not create a fake project that only appears successful in GitHub Actions.
6. Do not deliver a WebView-only application as the final product.
7. Do not use placeholder screens, fake buttons, simulated functionality, or unfinished TODO sections.
8. Every visible button must perform its stated function.
9. Do not silently ignore errors.
10. Do not use "|| true" to hide failures.
11. Do not use dynamic dependency versions such as "+".
12. Do not claim that an APK was generated unless the APK actually exists and has been verified.
13. Do not claim that a feature works on a physical phone unless it has actually been tested on a physical device.
14. If a feature cannot be completed because of an Android restriction, explain the limitation and implement the best legitimate alternative.
15. Do not remove existing functionality without a documented reason.
16. Do not stop after creating Gradle files or the GitHub workflow. Complete the application.

2. APPLICATION IDENTITY AND TECHNICAL BASELINE

Application name: وقار المسلم

English name: Waqar Al-Muslim

Package name:

"com.waqar.almuslim"

Use the following stable baseline, checking actual compatibility between all versions:

- Android application: Native Android.
- Programming language: Java 17.
- Android Gradle Plugin: 8.6.1.
- Gradle Wrapper: 8.7.
- Compile SDK: 35.
- Target SDK: 35.
- Minimum SDK: 23.
- Build Tools: 35.0.0.
- AndroidX libraries with pinned compatible versions.

Use a complete Gradle Wrapper.

The final project must contain:

- "gradlew"
- "gradlew.bat"
- "gradle/wrapper/gradle-wrapper.jar"
- "gradle/wrapper/gradle-wrapper.properties"
- "settings.gradle"
- Root "build.gradle"
- "gradle.properties"
- "app/build.gradle"
- AndroidManifest.xml
- All Java source files.
- All required layouts, drawables, values, fonts, and assets.
- Required tests.
- GitHub Actions workflow.
- README documentation.

If a baseline version causes a genuine compatibility problem, diagnose it and select a compatible fixed version. Document the change.

3. NATIVE ANDROID ARCHITECTURE

The final application must be a genuine native Android application.

Use native Android components for:

- Main screens.
- Navigation.
- Prayer-time display.
- Location permissions.
- Location services.
- Notifications.
- Alarm scheduling.
- Adhan playback.
- Vibration.
- Prayer-specific settings.
- Quranic content.
- Adhkar.
- Qibla functionality.
- Persistent settings.

Do not use a WebView containing an HTML page as the primary application architecture.

Do not use JavaScript browser APIs as a replacement for native Android location, alarms, notifications, or vibration APIs.

A WebView may only be used for a clearly justified optional feature. It must not replace the native application.

Use a clean, maintainable architecture. Separate the application into suitable components, such as:

- MainActivity
- LocationManager or LocationRepository
- PrayerTimesCalculator
- PrayerSettingsRepository
- PrayerAlarmScheduler
- PrayerAlarmReceiver
- AdhanService
- NotificationHelper
- QuranRepository
- AdhkarRepository
- QiblaCalculator
- PreferencesRepository

Use suitable AndroidX lifecycle and persistence components where needed.

---

4. MANDATORY GPS AND LOCATION GATE — CRITICAL REQUIREMENT

The application must not allow the user to enter its main features until location services are enabled, the required location permission is granted, and a valid location has been obtained.

This requirement is mandatory and must be implemented in native Android code.

4.1 First launch

When the application opens for the first time:

1. Check whether Android location permission has been granted.
2. Check whether the device location service is enabled.
3. Check whether precise location permission is available.
4. Request the necessary location permission using the official Android permission system.
5. Obtain a real device location.
6. Calculate prayer times using the obtained coordinates.
7. Only then allow access to the main application.

4.2 If GPS or location services are disabled

Display a mandatory Arabic dialog.

Suggested Arabic text:

العنوان: تفعيل الموقع مطلوب

الرسالة:

"يحتاج تطبيق وقار المسلم إلى تفعيل خدمة الموقع لتحديد مواقيت الصلاة بدقة حسب موقعك الحالي. يرجى فتح إعدادات الموقع وتفعيلها للمتابعة."

The dialog must contain:

- Button: فتح إعدادات الموقع
- Button: إغلاق التطبيق

Behavior:

- The dialog must not be dismissible by tapping outside it.
- The Android Back button must not bypass it.
- The user must not enter the main application while location services remain disabled.
- The first button must open the real Android location settings screen.
- Use "Settings.ACTION_LOCATION_SOURCE_SETTINGS".
- If that intent is unavailable, use a valid system settings fallback.
- When the user returns to the application, immediately check the location service again.
- If it is still disabled, show the mandatory dialog again.
- If enabled, continue to the permission and location acquisition checks.
- The exit button must close the application.

Never claim that an application can silently enable the phone's GPS. Android requires the user to enable location services through the system interface.

4.3 If location permission is denied

Use Android's official runtime permission request flow.

Request the appropriate permissions:

- "ACCESS_FINE_LOCATION"
- "ACCESS_COARSE_LOCATION"

The application requires precise location for its normal location-based prayer calculations.

If the user grants approximate location only, explain that precise location is required for the intended accuracy and guide the user to the application's Android permission settings.

If permission is denied:

- Do not display fabricated coordinates.
- Do not pretend that location was obtained.
- Do not calculate and present the user's current prayer times as if GPS succeeded.
- Display a clear Arabic explanation.
- Provide a button to open the application's system permission settings when necessary.
- Recheck permission after returning to the application.

If permission is permanently denied, explain how to enable it manually in Android settings.

4.4 Obtaining the actual location

Use a proper native Android location solution.

Preferred approach:

- Google Play services Fused Location Provider, if available and compatible.
- Otherwise, a suitable native Android location provider.

Requirements:

- Request a fresh location.
- Prefer accurate coordinates.
- Handle location timeout.
- Handle unavailable providers.
- Handle devices without an available GPS fix.
- Handle disabled network location.
- Handle permission revocation while the app is running.
- Never use a hardcoded latitude or longitude as the user's real location.
- Never use an assumed city as a substitute for a successful location fix.

If location acquisition fails, keep the application blocked from its main features and show:

تعذر تحديد موقعك الحالي. تحقق من تشغيل الموقع وصلاحيات التطبيق ثم أعد المحاولة.

Provide a إعادة المحاولة button.

4.5 Recheck location continuously

Recheck the location state:

- On every application launch.
- Whenever MainActivity resumes.
- After returning from Android settings.
- After a permission result.
- When the user returns from the background.
- When the device location service is disabled while the application is running.

If location services are disabled after the application has already opened, immediately display the mandatory location dialog again.

If the permission is revoked, immediately block location-dependent features and request permission again.

4.6 Location privacy

- Do not upload the user's coordinates to a remote server.
- Do not collect location in the background unless an explicitly necessary feature requires it and the user has been informed.
- Keep location data locally.
- Use the minimum permissions necessary.
- Explain why location is needed.
- Do not expose the user's coordinates in public logs.

4.7 Location acceptance tests

The following tests are mandatory:

1. First installation with GPS disabled.
2. First installation with GPS enabled.
3. Permission granted.
4. Permission denied.
5. Approximate permission only.
6. Precise permission granted.
7. GPS disabled while the application is open.
8. GPS disabled while the application is in the background.
9. User returns from location settings without enabling GPS.
10. User enables GPS and returns.
11. Location acquisition timeout.
12. Location provider unavailable.
13. Permission revoked through Android settings.

The main application must remain inaccessible until all required location conditions are satisfied.

---

5. VISUAL IDENTITY AND DESIGN

Create a premium, elegant Islamic visual identity.

Primary colors:

- Dark emerald green.
- Ivory white.
- Polished gold.
- Subtle stone and marble textures.

Visual style:

- White ivory marble backgrounds.
- Dark emerald panels.
- Carefully applied polished gold accents.
- Elegant Islamic geometric patterns.
- Refined mihrab-inspired arches.
- Subtle three-dimensional depth.
- Carefully controlled shadows and lighting.
- Professional typography.
- Excellent Arabic readability.
- Proper right-to-left layout.

Avoid:

- Cheap generic Islamic templates.
- Excessive decoration.
- Overly bright colors.
- Crowded layouts.
- Unnecessary animation.
- Hexagrams or Star of David symbols.
- Political symbols.
- Unrelated religious imagery.

The application must look professionally designed, not like a basic HTML page.

6. APPLICATION ICON

Create an original, premium 3D-style icon for Waqar Al-Muslim.

Requirements:

- Square Android adaptive icon.
- Correct Android icon asset sizes.
- Distinctive emerald and gold appearance.
- Clear silhouette.
- Subtle three-dimensional depth.
- Professional lighting.
- Suitable contrast at small sizes.
- No text that becomes unreadable.
- No Star of David or inappropriate symbols.

Provide both adaptive icon resources and legacy launcher icon resources.

7. MAIN DASHBOARD

The main screen must display:

1. Application identity.
2. Current Hijri date.
3. Current Gregorian date.
4. Current location or city.
5. Current local time.
6. All five daily prayer times.
7. Sunrise time.
8. Next prayer name.
9. Next prayer time.
10. Live countdown to the next prayer.
11. Current notification and alarm status.
12. Daily Quran verse.

The dashboard must update appropriately when:

- The date changes.
- The location changes.
- The time zone changes.
- The user changes the calculation method.
- The user modifies prayer-time adjustments.

Do not display incorrect or invented information.

8. PRAYER TIME CALCULATIONS

Implement genuine astronomical prayer-time calculations.

Support recognized calculation methods, including:

- Muslim World League.
- Egyptian General Authority of Survey.
- Umm al-Qura.
- Islamic Society of North America.

Allow the user to select a calculation method.

Also support:

- Asr calculation method.
- Correct local time zone.
- Daylight saving changes where applicable.
- Manual prayer-time adjustments.
- Automatic recalculation after location changes.
- Offline calculation after a valid location has been obtained.

Calculate:

- Fajr.
- Sunrise.
- Dhuhr.
- Asr.
- Maghrib.
- Isha.

Use a verified calculation implementation or a properly implemented and tested astronomical algorithm.

Do not use arbitrary fixed times.

Do not assume that the user's city is always the same.

Save the last valid calculated prayer times locally so that they remain available during temporary network or GPS interruptions, subject to the location and privacy rules above.

Clearly distinguish saved previous times from newly calculated current times.

9. INDEPENDENT SETTINGS FOR EACH PRAYER

Every prayer must have its own settings page.

Provide independent controls for:

- Enable or disable notification.
- Enable or disable Adhan.
- Enable or disable silence mode.
- Enable or disable vibration.
- Configure silence duration.
- Configure vibration duration.
- Manually adjust the prayer time.
- Restore the automatically calculated time.
- Save settings.

The settings for one prayer must never unintentionally change another prayer.

Default durations:

Prayer| Default duration
Fajr| 35 minutes
Dhuhr| 25 minutes
Asr| 25 minutes
Maghrib| 25 minutes
Isha| 25 minutes
Sunrise| Notification only

Add a global button:

استعادة الإعدادات الافتراضية

It must restore the intended default settings after user confirmation.

10. SILENCE AND VIBRATION CONTROLS

Silence and vibration must be completely independent.

Important behavior:

- Enabling silence must not automatically enable vibration.
- Enabling vibration must not automatically enable silence.
- Each control must save its own state.
- Each control must display its own active or inactive state.
- When the silence option is enabled, only its own control should illuminate green.
- When the vibration option is enabled, only its own control should illuminate green.

Implement the actual behavior, not merely a visual indicator.

Respect Android's permission and system restrictions.

For silence mode:

- Use the appropriate Android Do Not Disturb APIs.
- Check notification policy access.
- Request the necessary user authorization.
- Never bypass Android security restrictions.
- Never claim that the phone is silent if the system did not allow the operation.
- Restore the previous device state safely after the configured duration.
- Avoid changing the user's global sound settings unnecessarily.

For vibration:

- Use native Android vibration APIs.
- Check device vibration availability.
- Respect user settings.
- Stop vibration at the configured end time.
- Do not run unnecessary background vibration.

If Android prevents the requested action, show a clear explanation and offer the relevant system settings.

11. ADHAN PLAYBACK

Implement real local Adhan playback.

Requirements:

- Use an appropriately licensed audio file.
- Include the audio asset in the project.
- Do not depend on an unverified remote audio URL.
- Provide a manual Adhan test button.
- Provide a stop button.
- Respect individual prayer Adhan settings.
- Prevent duplicate playback.
- Handle audio interruptions.
- Handle service lifecycle correctly.
- Stop playback when requested.
- Use a suitable foreground service when required by Android.

Do not use the default notification ringtone as a substitute for a real Adhan recording.

Create the necessary notification channel.

Use the correct foreground service type and permissions for the selected Android version.

12. PRAYER NOTIFICATIONS AND ALARMS

Implement genuine Android notifications and scheduled alarms.

Required behavior:

- Schedule each enabled prayer notification.
- Schedule Adhan playback only when enabled.
- Schedule silence and vibration actions independently.
- Provide a reminder 30 minutes before each prayer.
- Prevent duplicate alarms.
- Recalculate and reschedule when prayer times change.
- Reschedule after device reboot.
- Reschedule after time-zone changes.
- Reschedule after system date changes.
- Reschedule after location changes.
- Respect battery optimization and background execution restrictions.

Use Android AlarmManager and suitable PendingIntent flags.

Use exact alarms only when the relevant Android permission or special access is available and justified.

If exact alarm access is unavailable, provide a suitable fallback and explain the limitation.

Do not claim that every alarm will execute at an exact second on every Android device.

13. DAILY QURAN VERSE

Add a dedicated daily Quran verse section.

Requirements:

- Use authentic Quranic text.
- Include the Surah name.
- Include the verse number.
- Use a verified Quranic source.
- Avoid transcription errors.
- Provide a copy button.
- Save the daily verse locally.
- Keep the same verse throughout the current day.
- Change the verse when the next day begins.
- Do not randomly change the verse every time the user opens the application.
- Work offline using bundled content.

Use an organized, verified collection of verses.

Do not invent Quranic quotations or references.

14. ADHKAR SECTION

Implement a complete, organized Adhkar section.

Include:

- Morning Adhkar.
- Evening Adhkar.
- General Adhkar.

Requirements:

- Authentic Arabic text.
- Accurate repetition counts.
- Reliable references.
- Clear and readable typography.
- Individual counters.
- Persistent counter state where appropriate.
- A reset function.
- Clear visual distinction between completed and incomplete repetitions.

Do not invent religious texts or references.

Use a verified collection of Adhkar.

15. TASBIH COUNTER

Create a functional digital Tasbih counter.

Include commonly used phrases, such as:

- سبحان الله.
- الحمد لله.
- الله أكبر.
- لا إله إلا الله.
- أستغفر الله.

Requirements:

- Large, clear counter.
- Easy touch interaction.
- Vibration option.
- Reset button.
- Persistent local storage.
- Ability to select the Dhikr.
- Correct handling of counter limits.

The counter must work without internet access.

16. QIBLA DIRECTION

Implement a real Qibla compass.

Requirements:

- Use the actual user coordinates.
- Calculate the direction to the Kaaba using geographic coordinates.
- Use available device sensors.
- Apply sensor calibration and accuracy checks.
- Explain how to calibrate the compass.
- Display an error state when sensor data is unavailable or unreliable.
- Never show a fabricated compass direction.

The Qibla direction must be calculated from the actual location, not from a hardcoded city.

17. WELCOME MESSAGE

Display a welcome dialog only on the first launch.

Use exactly this Arabic text:

"وقار المسلم رفيقك في المحافظة على حرمة الصلاة وطمأنينة المسجد. يساعدك على معرفة مواقيت الصلاة حسب موقعك، والاستعداد لها، وتشغيل الأذان في وقته، وضبط تنبيهات الصمت أو الهزاز وفق الصلاحيات التي يسمح بها هاتفك. صُمم ليجنبك حرج رنين الهاتف أثناء الصلاة، ويحفظ للمسجد سكينته، وللمصلين خشوعهم. فاحترام بيوت الله يبدأ من احترام لحظات العبادة."

Display the same text in the نبذة عن التطبيق section.

The welcome message must not appear repeatedly after the first successful display.

18. PHONE SETTINGS SHORTCUT

Provide a clear button:

إعدادات الهاتف

It must open the appropriate Android system settings screen.

Provide access to the relevant settings when needed:

- Location services.
- Application permissions.
- Notification permissions.
- Do Not Disturb policy access.
- Exact alarm access.
- Battery optimization settings.

Open the specific settings screen whenever possible.

Do not display fake settings screens inside the application.

Do not include unnecessary dashboard buttons for the following removed controls:

- إعدادات عدم الإزعاج.
- إعدادات المنبهات الدقيقة.
- إعادة مزامنة المنبهات.

Their required permission flows must still be implemented when needed.

19. LOCAL DATA AND PERSISTENCE

Save user settings locally.

Persist:

- Prayer calculation method.
- Asr method.
- Prayer-time adjustments.
- Individual prayer settings.
- Silence settings.
- Vibration settings.
- Adhan settings.
- Notification settings.
- Last valid prayer times.
- Daily verse selection.
- Tasbih counter.
- Relevant user preferences.

Use SharedPreferences or DataStore as appropriate.

The application must retain its settings after:

- Closing the application.
- Reopening the application.
- Restarting the phone.
- Temporary loss of internet connectivity.

Do not store sensitive data unnecessarily.

20. ANDROID MANIFEST AND PERMISSIONS

Review the manifest carefully.

Add only the permissions required by implemented functionality.

Potential permissions include:

- "INTERNET" only if a real network feature requires it.
- "ACCESS_FINE_LOCATION".
- "ACCESS_COARSE_LOCATION".
- "POST_NOTIFICATIONS" where applicable.
- "RECEIVE_BOOT_COMPLETED".
- "VIBRATE".
- "FOREGROUND_SERVICE".
- The appropriate foreground service permission for media playback, where required.
- "SCHEDULE_EXACT_ALARM" or the appropriate alternative when necessary.

Use correct exported settings for activities, receivers, and services.

Use the appropriate Android 12+ PendingIntent mutability flags.

Follow current Android background execution restrictions.

Do not request background location unless there is a clearly justified and implemented need.

21. GITHUB ACTIONS — REAL APK BUILD

Create a complete GitHub Actions workflow.

The workflow must:

- Run on "workflow_dispatch".
- Run on pushes to "main".
- Check out the real repository.
- Install the required JDK 17.
- Install the required Android SDK components.
- Verify the Gradle Wrapper.
- Validate project files.
- Resolve dependencies.
- Compile the actual Java source code.
- Run available unit tests.
- Run lint checks.
- Build the Debug APK.
- Verify the APK exists.
- Verify that the APK is not empty.
- Upload the APK as a downloadable artifact.
- Upload relevant build reports.

Use a maintained version of the official upload artifact action, such as "actions/upload-artifact@v4".

Expected APK location:

"app/build/outputs/apk/debug/app-debug.apk"

Use a clear artifact name, such as:

"Waqar-Al-Muslim-Debug-APK"

22. GRADLE WRAPPER REQUIREMENTS

Do not confuse successful wrapper generation with successful APK generation.

The build must verify:

- "gradlew" exists.
- "gradle-wrapper.properties" exists.
- "gradle-wrapper.jar" exists.
- The wrapper version is correct.
- The wrapper can execute successfully.

If wrapper generation is required because a file is missing:

1. Log the missing file.
2. Generate the wrapper explicitly.
3. Check the generation command's exit status.
4. Verify the generated files.
5. Fail the workflow if generation fails.

Never silently bypass missing wrapper files.

Prefer committing the complete wrapper to the repository.

23. BUILD FAILURE DIAGNOSIS

If any build step fails:

1. Identify the first actual failure.
2. Read the complete relevant error output.
3. Identify the exact source of the problem.
4. Correct the source code or configuration.
5. Run the build again.
6. Verify the final APK.

Do not report a successful build merely because one earlier step succeeded.

Do not hide errors behind conditional commands.

Do not repeatedly change dependency versions without identifying the actual compatibility issue.

The workflow must fail when the APK cannot be produced.

24. TESTING AND QUALITY ASSURANCE

Perform the following tests where the available environment permits:

Build tests

- Gradle configuration.
- Dependency resolution.
- Java compilation.
- Resource compilation.
- Manifest validation.
- APK generation.
- APK file verification.

Functional tests

- Mandatory GPS gate.
- Location permission flow.
- Prayer calculations.
- Prayer-specific settings.
- Independent silence and vibration controls.
- Adhan service.
- Notifications.
- Alarm scheduling.
- Daily verse persistence.
- Adhkar content and counters.
- Tasbih counter.
- Qibla calculation.
- Local settings persistence.

Android runtime tests

Use an emulator when available.

Test on a physical Android device when possible.

Clearly distinguish:

- Compilation tests.
- Unit tests.
- Instrumentation tests.
- Emulator tests.
- Physical-device tests.

Do not claim that GitHub Actions alone proves that GPS, silence mode, vibration, Adhan playback, or Qibla work correctly on a real phone.

25. SECURITY AND PRIVACY

- Do not expose API keys.
- Do not hardcode private credentials.
- Do not upload location data without explicit user consent.
- Do not collect unnecessary personal information.
- Do not request unnecessary permissions.
- Do not use hidden background tracking.
- Do not use misleading permission explanations.
- Keep local data protected as appropriate.

26. README AND DOCUMENTATION

Create an Arabic README explaining:

1. What the application does.
2. How to open the project in Android Studio.
3. How to build the APK locally.
4. How to download the APK from GitHub Actions.
5. How to install it on Android.
6. How to enable location.
7. How to grant application permissions.
8. How to configure prayer times.
9. How to configure Adhan, silence, and vibration.
10. Known Android restrictions and device-specific limitations.

Include the exact APK artifact name and build output location.

27. FINAL DELIVERY REQUIREMENTS

The final result must contain:

A. Complete source project

A real, compilable Android Studio project committed to the repository.

B. Installable APK

A genuine Debug APK produced by a successful build.

C. Source ZIP

A ZIP archive containing the complete project source, excluding unnecessary temporary build files.

D. GitHub Actions

A working workflow that builds the actual committed project and uploads the APK.

E. Arabic instructions

Simple installation and usage instructions.

Do not provide invented download links.

Do not claim that files are available unless they have actually been generated and verified.

28. REQUIRED FINAL REPORT

At the end, provide a factual report containing:

- Project implementation status.
- Native Android architecture confirmation.
- Mandatory GPS gate implementation status.
- Prayer calculation implementation status.
- Alarm and notification implementation status.
- Adhan implementation status.
- Silence and vibration implementation status.
- Quran and Adhkar implementation status.
- Qibla implementation status.
- Build status.
- Test status.
- APK file location.
- Source ZIP location.
- GitHub Actions run result.

For every feature, identify whether it is:

- Implemented.
- Built and compiled.
- Unit tested.
- Emulator tested.
- Physical-device tested.
- Not yet verified.

Never mark an untested feature as fully verified.

---

FINAL EXECUTION ORDER

Start by inspecting the existing repository and all current files.

Pay special attention to the existing "scripts/generate_android_project.sh" file and its generated Android code.

The screenshots show that the current implementation uses a WebView and an HTML interface. Do not treat that implementation as proof that the required native Android features are complete.

Migrate or replace the architecture where necessary while preserving useful functionality and assets.

Implement the mandatory GPS gate exactly as specified in Section 4.

Do not stop after displaying the location dialog. Complete the actual permission flow, settings navigation, location acquisition, location rechecking, and failure handling.

Then complete the remaining application features, build the real APK, run the available tests, and deliver the verified files.

The priority is a genuinely functional Android application, not merely a successful-looking repository, script, interface, or GitHub Actions log.
