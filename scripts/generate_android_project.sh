WAQAR AL-MUSLIM (وقار المسلم)

COMPLETE REBUILD AND DELIVERY CONTRACT

Corrected Version — Script, Native Android Project, GPS Gate, APK and GitHub Actions

0. YOUR ROLE

Act as a senior Android developer, software architect, UI/UX designer, build engineer, QA engineer, and CI/CD engineer.

Your assignment is to rebuild and deliver the complete Android application Waqar Al-Muslim (وقار المسلم) from the existing repository.

The previous build failed because "scripts/generate_android_project.sh" started with plain title text instead of a valid Bash shebang.

You must correct this problem and inspect the entire project before rebuilding.

Do not simply provide instructions. Perform the actual implementation using the available repository and build environment.

The objective is to deliver:

1. A complete native Android Studio project.
2. A real installable Debug APK.
3. A complete source-code ZIP archive.
4. A functioning GitHub Actions workflow.
5. Correct mandatory GPS and location-permission handling.
6. A tested and documented application.

---

1. CRITICAL PREVIOUS BUILD ERROR — MUST BE FIXED FIRST

The previous GitHub Actions build failed with:

Run if [ ! -f android_build/settings.gradle ] && [ -f scripts/generate_android_project.sh ]; then
./scripts/generate_android_project.sh: line 1: syntax error near unexpected token `('
./scripts/generate_android_project.sh: line 1: `WAQAR AL-MUSLIM (وقار المسلم)'
Error: Process completed with exit code 2.

The cause is that the first line of the shell script contains ordinary text rather than a Bash interpreter declaration.

Mandatory correction

The first lines of "scripts/generate_android_project.sh" must be:

#!/usr/bin/env bash
# WAQAR AL-MUSLIM (وقار المسلم)
set -euo pipefail

Never put a project title, description, Markdown heading, or ordinary text before the shebang.

All descriptive text inside the shell script must be written as valid shell comments beginning with "#".

Script validation

Before executing the generator:

bash -n scripts/generate_android_project.sh

If validation fails, stop immediately and fix the script.

Then execute:

chmod +x scripts/generate_android_project.sh
./scripts/generate_android_project.sh

Check the exit code and inspect the generated files.

Do not assume that a script succeeded simply because it started.

Additional script requirements

- Use Unix LF line endings.
- Use valid Bash syntax.
- Quote variables and file paths.
- Use "set -euo pipefail".
- Check required directories before writing files.
- Report errors clearly.
- Do not hide failures.
- Do not use "|| true".
- Do not place Markdown fences inside the actual shell script.
- Do not include unescaped shell syntax that causes parsing errors.
- Do not write HTML, Java, XML, or Markdown directly into Bash commands without correctly using quoted heredocs.
- Use "<<'EOF'" for heredocs containing code that must not undergo shell variable expansion.
- Verify all generated files after creation.

Repository path consistency

The previous workflow checks:

"android_build/settings.gradle"

The generator must create the project in the exact directory expected by the workflow.

Use one consistent project root:

"android_build/"

All Android project files must be placed inside that directory.

The generator, workflow, Gradle commands, APK verification, and artifact upload must all use the same project root.

Do not generate files in the repository root while the workflow expects them under "android_build/".

Do not silently change paths.

---

2. NON-NEGOTIABLE EXECUTION RULES

1. Inspect the entire existing repository before making changes.
2. Inspect "scripts/generate_android_project.sh".
3. Inspect the existing GitHub Actions workflow.
4. Identify all current project directories and files.
5. Repair the actual source code.
6. Preserve useful existing functionality and assets.
7. Rebuild the application using a consistent project structure.
8. Do not deliver a WebView-only application.
9. Do not create fake buttons or simulated features.
10. Do not leave TODOs, unfinished stubs, or placeholder functionality.
11. Do not silently ignore compilation errors.
12. Do not use dynamic dependency versions such as "+".
13. Do not use commands that conceal build failures.
14. Do not claim that an APK exists unless it has been generated and verified.
15. Do not claim that a feature works on a real phone unless it has been physically tested.
16. If a feature cannot be implemented because of an Android restriction, explain the restriction and implement a legitimate alternative.
17. Do not stop after repairing the shell script.
18. Continue until the complete Android project has been built and verified.

---

3. APPLICATION IDENTITY AND TECHNICAL STACK

Application name:

وقار المسلم

English name:

Waqar Al-Muslim

Package name:

"com.waqar.almuslim"

Use this fixed technical baseline, verifying compatibility:

Component| Version
Programming language| Java 17
Android Gradle Plugin| 8.6.1
Gradle Wrapper| 8.7
Compile SDK| 35
Target SDK| 35
Minimum SDK| 23
Build Tools| 35.0.0

Use AndroidX and compatible, pinned dependency versions.

If a version causes a genuine compatibility problem, diagnose it and make a documented correction.

Do not randomly change versions.

---

4. NATIVE ANDROID ARCHITECTURE

The final product must be a genuine native Android application.

Do not use a WebView containing an HTML page as the primary application.

Use native Android components for:

- Application screens.
- Navigation.
- Location permissions.
- GPS checks.
- Prayer-time calculations.
- Notifications.
- Alarm scheduling.
- Adhan playback.
- Silence mode.
- Vibration.
- Prayer-specific settings.
- Quranic content.
- Adhkar.
- Tasbih.
- Qibla compass.
- Local data persistence.

Use an organized architecture with separate components where appropriate:

- MainActivity
- LocationRepository
- LocationPermissionManager
- PrayerTimesCalculator
- PrayerSettingsRepository
- PrayerAlarmScheduler
- PrayerAlarmReceiver
- BootReceiver
- AdhanService
- NotificationHelper
- QuranRepository
- AdhkarRepository
- QiblaCalculator
- PreferencesRepository

The project must compile as a real Android application.

---

5. MANDATORY GPS AND LOCATION GATE

The user must not enter the main application until location services are enabled, the required location permission is granted, and the application has successfully obtained a valid location.

This is a mandatory requirement.

5.1 First launch

On application launch:

1. Check location permissions.
2. Check whether Android location services are enabled.
3. Check precise-location permission.
4. Request the necessary permissions.
5. Obtain an actual device location.
6. Calculate prayer times from the obtained coordinates.
7. Allow access to the main application only after successful completion.

5.2 If GPS is disabled

Display a mandatory Arabic dialog:

العنوان: تفعيل الموقع مطلوب

"يحتاج تطبيق وقار المسلم إلى تفعيل خدمة الموقع لتحديد مواقيت الصلاة بدقة حسب موقعك الحالي. يرجى فتح إعدادات الموقع وتفعيلها للمتابعة."

Buttons:

- فتح إعدادات الموقع
- إغلاق التطبيق

Behavior:

- The dialog must not be dismissed by tapping outside it.
- The Android Back button must not bypass it.
- The main application must remain inaccessible.
- The location-settings button must open the actual Android location settings.
- Use "Settings.ACTION_LOCATION_SOURCE_SETTINGS".
- Provide a legitimate fallback if that settings intent is unavailable.
- Recheck location immediately when the user returns.
- If location remains disabled, show the dialog again.
- If location becomes enabled, continue the permission and location acquisition process.
- The exit button closes the application.

Android does not permit ordinary applications to silently turn on GPS. The user must enable it through the system interface.

5.3 If permission is denied

Request:

- "ACCESS_FINE_LOCATION"
- "ACCESS_COARSE_LOCATION"

Precise location is required for the application's intended location accuracy.

If the user grants approximate location only:

- Explain the limitation.
- Ask the user to grant precise location.
- Provide access to the application's permission settings.
- Do not falsely claim that precise location was granted.

If permission is permanently denied:

- Explain how to enable it through Android settings.
- Do not repeatedly trigger an unusable permission request.

5.4 Obtain an actual location

Use a proper native Android location provider.

Prefer Google Play services Fused Location Provider when available, with a suitable native Android fallback where appropriate.

Requirements:

- Obtain actual coordinates.
- Prefer an accurate current fix.
- Handle timeouts.
- Handle unavailable providers.
- Handle disabled GPS.
- Handle permission revocation.
- Never use hardcoded coordinates as the user's current location.
- Never substitute an assumed city for a successful location fix.

If location acquisition fails, display:

"تعذر تحديد موقعك الحالي. تحقق من تشغيل الموقع وصلاحيات التطبيق ثم أعد المحاولة."

Provide:

إعادة المحاولة

Do not allow entry to the main application until the required location conditions are met.

5.5 Continuous checks

Recheck location:

- On every launch.
- On every Activity resume.
- After returning from Android settings.
- After permission results.
- After returning from the background.
- When the user disables GPS while the application is running.

If location services are disabled, block access to the main features and display the mandatory dialog again.

5.6 Location privacy

- Do not upload coordinates to a remote server.
- Do not track location unnecessarily in the background.
- Keep location information locally.
- Request only necessary permissions.
- Do not expose coordinates in public logs.

5.7 GPS acceptance tests

Test all of the following:

1. First installation with GPS disabled.
2. First installation with GPS enabled.
3. Permission granted.
4. Permission denied.
5. Approximate location only.
6. Precise location granted.
7. GPS disabled while the application is open.
8. GPS disabled while the application is in the background.
9. Returning from settings without enabling GPS.
10. Enabling GPS and returning.
11. Location acquisition timeout.
12. Location provider unavailable.
13. Permission revoked in Android settings.

The main application must remain inaccessible until the required conditions are satisfied.

---

6. DESIGN AND VISUAL IDENTITY

Create a premium Islamic visual identity.

Colors:

- Dark emerald green.
- Ivory white.
- Polished gold.
- White marble and stone textures.

Design elements:

- Elegant Islamic geometric patterns.
- Refined mihrab-inspired arches.
- Subtle 3D depth.
- Controlled shadows.
- Professional Arabic typography.
- Clear RTL layout.
- Premium visual hierarchy.

Avoid:

- Cheap generic templates.
- Excessive decoration.
- Overly bright colors.
- Crowded layouts.
- Star of David or hexagram symbols.
- Political symbols.
- Inappropriate religious imagery.

The application must look like a professionally designed Android product.

---

7. APPLICATION ICON

Create an original premium 3D-style icon.

Requirements:

- Android adaptive icon.
- Correct Android launcher asset sizes.
- Emerald and polished gold.
- Distinctive silhouette.
- Subtle three-dimensional depth.
- Good contrast at small sizes.
- No unreadable text.
- No inappropriate symbols.

Include adaptive and legacy launcher resources.

---

8. MAIN DASHBOARD

Display:

1. Application identity.
2. Hijri date.
3. Gregorian date.
4. Actual current location.
5. Local time.
6. Five daily prayer times.
7. Sunrise time.
8. Next prayer.
9. Next prayer time.
10. Live countdown.
11. Notification and alarm status.
12. Daily Quran verse.

Update the dashboard when the date, location, time zone, calculation method, or manual adjustments change.

Never display invented information.

---

9. PRAYER TIME CALCULATIONS

Implement genuine astronomical calculations.

Support:

- Muslim World League.
- Egyptian General Authority of Survey.
- Umm al-Qura.
- Islamic Society of North America.

Allow selection of:

- Calculation method.
- Asr method.
- Manual prayer-time adjustments.

Support correct time zones and daylight-saving changes.

Calculate:

- Fajr.
- Sunrise.
- Dhuhr.
- Asr.
- Maghrib.
- Isha.

Use a verified calculation implementation.

Do not use arbitrary fixed times.

Do not assume a permanent city.

Save the last valid prayer times locally for temporary interruptions. Clearly distinguish saved times from newly calculated times.

---

10. INDIVIDUAL PRAYER SETTINGS

Every prayer must have an independent settings page.

Controls:

- Enable or disable notifications.
- Enable or disable Adhan.
- Enable or disable silence.
- Enable or disable vibration.
- Set silence duration.
- Set vibration duration.
- Adjust prayer time manually.
- Restore calculated prayer time.
- Save settings.

Default durations:

Prayer| Duration
Fajr| 35 minutes
Dhuhr| 25 minutes
Asr| 25 minutes
Maghrib| 25 minutes
Isha| 25 minutes
Sunrise| Notification only

Add a global restore-defaults button with confirmation.

Settings for one prayer must never unintentionally affect another prayer.

---

11. SILENCE AND VIBRATION

Silence and vibration must work independently.

Rules:

- Enabling silence must not enable vibration.
- Enabling vibration must not enable silence.
- Each option saves its own state.
- Each option has its own active visual state.
- Only the selected control illuminates green.

Implement real Android behavior.

Silence

Use the appropriate Android Do Not Disturb APIs.

- Check notification policy access.
- Request user authorization.
- Never bypass system restrictions.
- Restore the previous device state safely.
- Respect the configured duration.
- Avoid unnecessary global sound-setting changes.

Vibration

Use native Android vibration APIs.

- Check hardware availability.
- Respect device settings.
- Stop vibration after the configured duration.
- Avoid unnecessary background execution.

If Android prevents an action, explain why and provide the relevant settings shortcut.

Never display a successful status when the requested operation was blocked.

---

12. ADHAN PLAYBACK

Implement actual local Adhan playback.

Requirements:

- Include a properly licensed audio file.
- Do not depend on an unverified remote URL.
- Add a manual test button.
- Add a stop button.
- Respect individual prayer Adhan settings.
- Prevent duplicate playback.
- Handle audio interruptions.
- Manage service lifecycle correctly.
- Stop playback when requested.
- Use the appropriate foreground service when required.

Do not substitute the default notification ringtone for an Adhan recording.

Use the correct notification channel and Android foreground-service configuration.

---

13. NOTIFICATIONS AND ALARMS

Implement genuine Android alarms and notifications.

Requirements:

- Schedule enabled prayer notifications.
- Schedule Adhan only when enabled.
- Schedule silence and vibration independently.
- Provide a reminder 30 minutes before prayer.
- Prevent duplicate alarms.
- Recalculate after prayer-time changes.
- Reschedule after reboot.
- Handle time-zone changes.
- Handle date changes.
- Handle location changes.
- Respect Android battery and background restrictions.

Use AlarmManager and appropriate PendingIntent flags.

Use exact alarms only when the required access is available.

Provide a fallback when exact alarm access is unavailable.

Do not guarantee exact-second execution on all Android devices.

---

14. DAILY QURAN VERSE

Create a daily Quran verse section.

Requirements:

- Authentic Quranic text.
- Surah name.
- Verse number.
- Verified source.
- Copy button.
- Local offline content.
- Same verse throughout the day.
- New verse on the next day.
- No random changes every time the application opens.

Never invent Quranic quotations or references.

---

15. ADHKAR

Include:

- Morning Adhkar.
- Evening Adhkar.
- General Adhkar.

Requirements:

- Authentic Arabic texts.
- Correct repetition counts.
- Reliable references.
- Readable typography.
- Individual counters.
- Persistent state where appropriate.
- Reset function.
- Clear completed and incomplete states.

Do not invent religious texts or references.

---

16. TASBIH COUNTER

Include:

- سبحان الله.
- الحمد لله.
- الله أكبر.
- لا إله إلا الله.
- أستغفر الله.

Requirements:

- Large counter.
- Easy touch interaction.
- Optional vibration.
- Reset button.
- Local persistence.
- Selectable Dhikr.
- Correct counter behavior.

Must work offline.

---

17. QIBLA COMPASS

Implement a genuine Qibla compass.

Requirements:

- Actual user coordinates.
- Geographic calculation toward the Kaaba.
- Device sensor integration.
- Sensor accuracy checks.
- Compass calibration instructions.
- Error state if sensors are unavailable or unreliable.

Never display a fabricated direction.

---

18. WELCOME MESSAGE

Display a welcome dialog only once.

Use exactly:

"وقار المسلم رفيقك في المحافظة على حرمة الصلاة وطمأنينة المسجد. يساعدك على معرفة مواقيت الصلاة حسب موقعك، والاستعداد لها، وتشغيل الأذان في وقته، وضبط تنبيهات الصمت أو الهزاز وفق الصلاحيات التي يسمح بها هاتفك. صُمم ليجنبك حرج رنين الهاتف أثناء الصلاة، ويحفظ للمسجد سكينته، وللمصلين خشوعهم. فاحترام بيوت الله يبدأ من احترام لحظات العبادة."

Display the same text in:

نبذة عن التطبيق

Do not display the welcome message repeatedly after the first successful display.

---

19. PHONE SETTINGS

Provide a button:

إعدادات الهاتف

Open the actual Android system settings when required.

Provide appropriate shortcuts for:

- Location.
- Application permissions.
- Notifications.
- Do Not Disturb access.
- Exact alarm access.
- Battery optimization.

Do not create fake settings screens.

Do not display these removed dashboard controls:

- إعدادات عدم الإزعاج.
- إعدادات المنبهات الدقيقة.
- إعادة مزامنة المنبهات.

Their necessary permission flows must still work.

---

20. LOCAL STORAGE

Persist:

- Calculation method.
- Asr method.
- Prayer adjustments.
- Individual prayer settings.
- Silence settings.
- Vibration settings.
- Adhan settings.
- Notification settings.
- Last valid prayer times.
- Daily verse selection.
- Tasbih counter.
- User preferences.

Use SharedPreferences, Room, or other appropriate Android storage.

Settings must remain available after closing the application and restarting the device.

Do not store unnecessary sensitive data.

---

21. ANDROID MANIFEST AND PERMISSIONS

Review and configure AndroidManifest.xml correctly.

Use only required permissions, which may include:

- "INTERNET" when required.
- "ACCESS_FINE_LOCATION".
- "ACCESS_COARSE_LOCATION".
- "POST_NOTIFICATIONS".
- "RECEIVE_BOOT_COMPLETED".
- "VIBRATE".
- "FOREGROUND_SERVICE".
- Appropriate foreground-service permissions.
- "SCHEDULE_EXACT_ALARM" when justified.

Configure:

- Activity exported states.
- Service declarations.
- Receiver declarations.
- Notification permissions.
- Correct Android 12+ PendingIntent flags.
- Foreground service types.

Do not request unnecessary background location access.

---

22. COMPLETE ANDROID STUDIO PROJECT

The project root must be:

"android_build/"

Required structure:

android_build/
├── settings.gradle
├── build.gradle
├── gradle.properties
├── gradlew
├── gradlew.bat
├── gradle/
│   └── wrapper/
│       ├── gradle-wrapper.jar
│       └── gradle-wrapper.properties
├── app/
│   ├── build.gradle
│   └── src/
│       ├── main/
│       │   ├── AndroidManifest.xml
│       │   ├── java/
│       │   │   └── com/waqar/almuslim/
│       │   └── res/
│       └── test/
└── README.md

Include all additional required resources and tests.

The project must open in Android Studio and compile independently of the generator script.

---

23. GITHUB ACTIONS WORKFLOW

Create or repair:

".github/workflows/android.yml"

The workflow must:

- Run on "workflow_dispatch".
- Run on pushes to "main".
- Check out the repository.
- Install JDK 17.
- Install required Android SDK components.
- Validate the generator script.
- Generate the project if required.
- Verify the expected project directory.
- Verify the Gradle Wrapper.
- Resolve dependencies.
- Compile Java code.
- Run unit tests.
- Run lint.
- Assemble Debug APK.
- Verify the APK exists and is non-empty.
- Upload the APK.
- Upload relevant reports.

Required script validation step

Before running the generator, use:

set -euo pipefail

test -f scripts/generate_android_project.sh

bash -n scripts/generate_android_project.sh

chmod +x scripts/generate_android_project.sh

./scripts/generate_android_project.sh

test -f android_build/settings.gradle
test -f android_build/app/build.gradle
test -f android_build/app/src/main/AndroidManifest.xml

If any command fails, stop the workflow.

Do not continue with an incomplete project.

Required Gradle build

Use the correct project directory:

cd android_build

test -f gradlew
test -f gradle/wrapper/gradle-wrapper.properties
test -f gradle/wrapper/gradle-wrapper.jar

chmod +x gradlew

./gradlew --version
./gradlew clean
./gradlew testDebugUnitTest
./gradlew lintDebug
./gradlew assembleDebug

If a test or lint task is unavailable because the project is configured differently, correct the configuration or use the appropriate actual task. Do not hide the error.

APK verification

Verify:

test -s app/build/outputs/apk/debug/app-debug.apk

The expected APK is:

"android_build/app/build/outputs/apk/debug/app-debug.apk"

Upload it using a maintained official artifact action, such as:

"actions/upload-artifact@v4"

Use the artifact name:

"Waqar-Al-Muslim-Debug-APK"

The artifact must contain the real APK, not a renamed HTML file or an empty placeholder.

---

24. GRADLE WRAPPER

Verify that all wrapper files exist:

- "gradlew"
- "gradlew.bat"
- "gradle-wrapper.jar"
- "gradle-wrapper.properties"

If any file is missing:

1. Log the missing file.
2. Generate the wrapper explicitly.
3. Verify the generation command succeeds.
4. Verify the generated files exist.
5. Fail if generation is unsuccessful.

Prefer committing the complete wrapper into the repository.

Do not confuse wrapper generation success with application build success.

---

25. FAILURE DIAGNOSIS

If the build fails:

1. Identify the first actual failure.
2. Read the complete relevant error output.
3. Identify the failing file and line.
4. Determine the real cause.
5. Fix the source.
6. Run script validation again.
7. Run Gradle again.
8. Verify the final APK.

Never:

- Hide errors.
- Use "|| true".
- Claim success because a previous step succeeded.
- Skip compilation.
- Upload an empty APK.
- Replace a real application with a placeholder.

The workflow must fail when the real application cannot be built.

---

26. QUALITY ASSURANCE

Build tests

- Bash syntax.
- Project generation.
- Gradle configuration.
- Dependency resolution.
- Java compilation.
- Resource compilation.
- Manifest validation.
- APK generation.
- APK verification.

Functional tests

- Mandatory GPS gate.
- Location permission flow.
- Prayer calculations.
- Individual prayer settings.
- Silence behavior.
- Vibration behavior.
- Adhan playback.
- Notifications.
- Alarm scheduling.
- Daily verse persistence.
- Adhkar.
- Tasbih.
- Qibla calculation.
- Local storage.

Runtime tests

Use an Android emulator where available.

Use a physical Android device when possible.

Clearly distinguish:

- Compilation tests.
- Unit tests.
- Instrumentation tests.
- Emulator tests.
- Physical-device tests.

GitHub Actions cannot independently prove that GPS, vibration, silence, Adhan playback, or compass sensors work correctly on a real phone.

---

27. SECURITY AND PRIVACY

- Do not expose API keys.
- Do not hardcode private credentials.
- Do not upload location without explicit consent.
- Do not collect unnecessary personal information.
- Do not request unnecessary permissions.
- Do not use hidden background tracking.
- Keep local data protected.
- Explain permission requirements clearly.

---

28. ARABIC README

Create a complete Arabic README explaining:

1. Application purpose.
2. Project structure.
3. Opening in Android Studio.
4. Building the APK locally.
5. Downloading the APK from GitHub Actions.
6. Installing the APK on Android.
7. Enabling GPS.
8. Granting precise location.
9. Configuring prayer calculations.
10. Configuring Adhan.
11. Configuring silence and vibration.
12. Known Android restrictions.

---

29. FINAL DELIVERY

Deliver all of the following:

A. Complete Android source

A real Android Studio project under "android_build/".

B. Installable APK

A genuine Debug APK from a successful build.

C. Source ZIP

A ZIP archive containing the complete source project, excluding unnecessary temporary build files.

D. GitHub Actions

A working workflow that builds the actual project.

E. Documentation

Arabic installation and usage instructions.

Do not invent file links or claim that files exist when they have not been generated.

---

30. FINAL REPORT

At completion, report the actual status of:

- Shell script syntax validation.
- Project generation.
- Native Android architecture.
- GPS mandatory gate.
- Location permission handling.
- Prayer calculations.
- Notifications and alarms.
- Adhan.
- Silence.
- Vibration.
- Quran.
- Adhkar.
- Tasbih.
- Qibla.
- Unit tests.
- Lint.
- APK generation.
- Source ZIP generation.
- GitHub Actions result.
- Physical-device testing.

For each feature, distinguish:

- Implemented.
- Compiled.
- Unit tested.
- Emulator tested.
- Physical-device tested.
- Not yet verified.

Never mark an untested feature as verified.

---

FINAL EXECUTION INSTRUCTIONS

Start by inspecting the current repository.

First repair the syntax error in:

"scripts/generate_android_project.sh"

Its first line MUST be:

"#!/usr/bin/env bash"

The project title must be a comment, never plain text.

Validate it using:

"bash -n scripts/generate_android_project.sh"

Then inspect and repair the generator, ensuring that it creates the complete project under:

"android_build/"

Make sure the GitHub Actions workflow uses the same directory.

Then implement the complete native Android application.

The mandatory GPS gate in Section 5 must be fully implemented, including permissions, system settings navigation, location acquisition, continuous checking, and error handling.

Do not stop after repairing the script.

Do not stop after generating Gradle files.

Do not stop after generating a WebView or HTML page.

Do not stop after a successful wrapper command.

Continue until the actual Android application compiles and the Debug APK has been generated and verified.

FINAL PRIORITY: Deliver a genuine, functional, native Android application with a verified APK and complete source code. Never substitute a successful-looking script or workflow for the actual application.
