#!/usr/bin/env bash
set -e
mkdir -p .github/workflows android/app/src/main/java/com/example/webviewapp desktop frontend

cat << 'INNER' > .github/workflows/build.yml
name: Build APK and EXE
on: [push]
jobs:
  build-android:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Setup JDK
        uses: actions/setup-java@v4
        with:
          distribution: 'temurin'
          java-version: '17'
      - name: Build APK
        run: cd android && chmod +x ./gradlew && ./gradlew assembleDebug
      - uses: actions/upload-artifact@v4
        with:
          name: app-debug-apk
          path: android/app/build/outputs/apk/debug/app-debug.apk

  build-desktop:
    runs-on: windows-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 20
      - name: Install & Build EXE
        run: |
          cd desktop && npm install
          npx electron-builder build --win --portable
      - uses: actions/upload-artifact@v4
        with:
          name: app-windows-exe
          path: desktop/dist/*.exe
INNER

cat << 'INNER' > frontend/index.html
<!DOCTYPE html>
<html lang="tr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>GÜNEY TOLL PRO</title>
  <link rel="stylesheet" href="style.css">
</head>
<body>
  <div id="app">
    <h1>GÜNEYTOL</h1>
    <button id="btn-login">Giriş Yap</button>
    <p id="status"></p>
  </div>
  <script src="app.js"></script>
</body>
</html>
INNER

cat << 'INNER' > frontend/style.css
body { background-color: #0d061c; color: #e9d5ff; font-family: sans-serif; margin: 0; padding: 24px; }
h1 { letter-spacing: 4px; color: #c084fc; }
button { padding: 10px 18px; border: 0; border-radius: 8px; background: #9333ea; color: #fff; }
INNER

cat << 'INNER' > frontend/app.js
document.getElementById('btn-login')?.addEventListener('click', () => {
  document.getElementById('status').textContent = 'Hazır: ' + new Date().toLocaleTimeString();
});
INNER

cat << 'INNER' > android/settings.gradle
pluginManagement {
  repositories { google(); mavenCentral(); gradlePluginPortal() }
}
dependencyResolutionManagement {
  repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
  repositories { google(); mavenCentral() }
}
rootProject.name = "WebViewApp"
include ':app'
INNER

cat << 'INNER' > android/app/src/main/AndroidManifest.xml
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
  <uses-permission android:name="android.permission.INTERNET" />
  <application android:label="GÜNEY TOLL" android:usesCleartextTraffic="true">
    <activity android:name=".MainActivity" android:exported="true">
      <intent-filter>
        <action android:name="android.intent.action.MAIN" />
        <category android:name="android.intent.category.LAUNCHER" />
      </intent-filter>
    </activity>
  </application>
</manifest>
INNER

cat << 'INNER' > android/app/src/main/java/com/example/webviewapp/MainActivity.kt
package com.example.webviewapp

import android.annotation.SuppressLint
import android.app.Activity
import android.os.Bundle
import android.webkit.WebView
import android.webkit.WebViewClient

class MainActivity : Activity() {
  @SuppressLint("SetJavaScriptEnabled")
  override fun onCreate(savedInstanceState: Bundle?) {
    super.onCreate(savedInstanceState)
    val webView = WebView(this)
    webView.settings.javaScriptEnabled = true
    webView.settings.domStorageEnabled = true
    webView.webViewClient = WebViewClient()
    webView.loadUrl("file:///android_asset/index.html")
    setContentView(webView)
  }
}
INNER

cat << 'INNER' > desktop/package.json
{
  "name": "guneytoll-desktop",
  "version": "1.0.0",
  "main": "main.js",
  "scripts": {
    "start": "electron .",
    "build": "electron-builder"
  },
  "devDependencies": {
    "electron": "^31.0.0",
    "electron-builder": "^24.13.3"
  }
}
INNER

cat << 'INNER' > desktop/main.js
const { app, BrowserWindow } = require('electron');

const path = require('path');

function createWindow() {
  const win = new BrowserWindow({ width: 1000, height: 700 });
  win.loadFile(path.join(__dirname, '../frontend/index.html'));
}

app.whenReady().then(createWindow);
