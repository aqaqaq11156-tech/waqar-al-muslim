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

      - name: Validate and run generator script
        run: |
          set -euo pipefail
          test -f scripts/generate_android_project.sh
          bash -n scripts/generate_android_project.sh
          chmod +x scripts/generate_android_project.sh
          ./scripts/generate_android_project.sh

      - name: Verify Gradle 8.7 Wrapper and build APK
        run: |
          set -euo pipefail
          cd android_build
          test -f gradlew
          test -f gradlew.bat
          test -s gradle/wrapper/gradle-wrapper.jar
          test -f gradle/wrapper/gradle-wrapper.properties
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
