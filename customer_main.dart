name: Build Tidjikja Taxi APKs

on:
  workflow_dispatch:
  push:
    branches: [ main, master ]

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - uses: actions/setup-java@v4
        with:
          distribution: 'temurin'
          java-version: '17'

      - uses: subosito/flutter-action@v2
        with:
          channel: 'stable'

      - name: Build Customer APK
        run: |
          flutter create taxi_customer
          cd taxi_customer
          flutter pub add geolocator http url_launcher record path_provider
          cp ../customer_main.dart lib/main.dart
          python3 -c 'p="android/app/src/main/AndroidManifest.xml"; t=open(p).read(); ins="<uses-permission android:name=\"android.permission.ACCESS_FINE_LOCATION\"/><uses-permission android:name=\"android.permission.ACCESS_COARSE_LOCATION\"/><uses-permission android:name=\"android.permission.RECORD_AUDIO\"/><uses-permission android:name=\"android.permission.INTERNET\"/><queries><intent><action android:name=\"android.intent.action.DIAL\"/><data android:scheme=\"tel\"/></intent><intent><action android:name=\"android.intent.action.VIEW\"/><data android:scheme=\"https\"/></intent></queries>\n<application"; open(p,"w").write(t.replace("<application",ins,1))'
          flutter build apk --release

      - name: Build Driver APK
        run: |
          flutter create taxi_driver
          cd taxi_driver
          flutter pub add socket_io_client geolocator url_launcher audioplayers path_provider
          cp ../driver_main.dart lib/main.dart
          python3 -c 'p="android/app/src/main/AndroidManifest.xml"; t=open(p).read(); ins="<uses-permission android:name=\"android.permission.ACCESS_FINE_LOCATION\"/><uses-permission android:name=\"android.permission.ACCESS_COARSE_LOCATION\"/><uses-permission android:name=\"android.permission.INTERNET\"/><queries><intent><action android:name=\"android.intent.action.DIAL\"/><data android:scheme=\"tel\"/></intent><intent><action android:name=\"android.intent.action.VIEW\"/><data android:scheme=\"https\"/></intent></queries>\n<application"; open(p,"w").write(t.replace("<application",ins,1))'
          flutter build apk --release

      - name: Upload Customer APK
        uses: actions/upload-artifact@v4
        with:
          name: taxi-customer-apk
          path: taxi_customer/build/app/outputs/flutter-apk/app-release.apk

      - name: Upload Driver APK
        uses: actions/upload-artifact@v4
        with:
          name: taxi-driver-apk
          path: taxi_driver/build/app/outputs/flutter-apk/app-release.apk
