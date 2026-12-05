# ShadowLord-EternalKingdom.

name: Build Shadow Lord APK

on:
  workflow_dispatch:
  push:
    branches: [main]

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Java 17
        uses: actions/setup-java@v5
        with:
          distribution: temurin
          java-version: '17'

      - name: Install Android SDK packages
        run: |
          yes | sdkmanager --licenses
          sdkmanager "platforms;android-35" "build-tools;35.0.0"

      - name: Extract game project
        run: |
          unzip -o ShadowLord_GitHub_CloudBuild.zip -d source
          ls -la source

      - name: Build APK
        working-directory: source/ShadowLord_EternalKingdom
        run: gradle --no-daemon assembleDebug

      - name: Upload APK
        uses: actions/upload-artifact@v4
        with:
          name: Shadow-Lord-APK
          path: source/ShadowLord_EternalKingdom/app/build/outputs/apk/debug/app-debug.apk
