# 📱 SauceLabs Mobile Test Automation Framework
[![Mobile Test Automation CI](https://github.com/myasiru/saucelabs-appium-java-bdd/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/myasiru/saucelabs-appium-java-bdd/actions/workflows/ci.yml)

> Appium 2.x · Java 21 · Maven · JUnit 5 · Cucumber BDD

Mobile test framework for the [Sauce Labs My Demo App (Android)](https://github.com/saucelabs/my-demo-app-android). 10 Gherkin scenarios (5 login, 5 products) with Page Object Model (screen objects), W3C gesture actions, and GitHub Actions CI. Personal portfolio project.

**Scope:** Tested on an Android emulator (Pixel_7, API 34).

[![Java](https://img.shields.io/badge/Java-21-orange?logo=openjdk)](https://adoptium.net/)
[![Appium](https://img.shields.io/badge/Appium-2.x-purple?logo=appium)](https://appium.io)
[![Cucumber](https://img.shields.io/badge/Cucumber-7.x-green?logo=cucumber)](https://cucumber.io)
[![JUnit 5](https://img.shields.io/badge/JUnit-5-red?logo=junit5)](https://junit.org/junit5/)
[![UiAutomator2](https://img.shields.io/badge/Driver-UiAutomator2-blue?logo=android)](https://github.com/appium/appium-uiautomator2-driver)

---

## 📋 Table of Contents

1. [⚡ Quick Start (5 Minutes to First Run)](#-quick-start-5-minutes-to-first-run)
2. [Architecture Overview](#architecture-overview)
3. [Project Structure](#project-structure)
4. [Prerequisites](#prerequisites)
5. [Environment Setup](#environment-setup)
6. [Configuration](#configuration)
7. [Running Tests](#running-tests)
8. [Test Suites & Tag Strategy](#test-suites--tag-strategy)
9. [Framework Design Decisions](#framework-design-decisions)
10. [CI/CD Strategy](#cicd-strategy)
11. [Reporting](#reporting)
12. [Troubleshooting & Common Issues](#troubleshooting--common-issues)
13. [Extending the Framework](#extending-the-framework)

---

## ⚡ Quick Start (5 Minutes to First Run)

Follow these steps right after cloning the repository:

### 1. Clone the repository
```bash
git clone https://github.com/myasiru/saucelabs-appium-java-bdd.git
cd saucelabs-appium-java-bdd
```

### 2. Verify Prerequisites
Ensure Java 21, Maven, Node.js, and Android platform-tools are installed:
```bash
java -version    # Must be 21+
mvn -version     # Must be 3.9+
node -v          # Must be 18+ LTS
adb version      # Android Debug Bridge
```

### 3. Start Android Emulator
Launch your emulator via Android Studio Device Manager, or via CLI:
*(If this is your first time setting up or your emulator is not ready yet, see the step-by-step [Android Studio & Emulator Setup Guide](#2-android-studio--emulator-avd-setup-guide) below)*
```bash
# Start emulator (example: Pixel_7)
emulator -avd Pixel_7

# Verify connected device (should display 'device' status)
adb devices
```

### 4. Install & Start Appium Server
```bash
# 1. Install Appium globally (one-time setup)
npm install -g appium

# 2. Install UiAutomator2 driver (one-time setup)
appium driver install uiautomator2

# 3. Start Appium server (runs on http://127.0.0.1:4723 by default)
appium
```
> Keep this terminal window open while tests are running.

### 5. Execute Tests!
In a separate terminal, run:

- **macOS / Linux (Bash/Zsh):**
  ```bash
  mvn test
  ```
- **Windows (PowerShell):**
  ```powershell
  mvn test "-Dcucumber.tags=@smoke"
  ```
> 💡 *Note: The APK (`apps/SauceLabsApp.apk`) is bundled directly in the repository. No manual build or download is needed!*

---

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────┐
│                   CI / Local CLI                            │
│              mvn test -P<profile>                           │
└────────────────────────┬────────────────────────────────────┘
                         │
                    ┌────▼─────┐
                    │  Maven   │  pom.xml profiles + Surefire
                    └────┬─────┘
                         │
               ┌──────────▼──────────┐
               │   JUnit Platform    │  Suite engine
               │    CukesRunner      │
               └──────────┬──────────┘
                          │
            ┌─────────────▼──────────────┐
            │      Cucumber Engine       │
            │  Features → Step Defs      │
            └──┬───────┬────────┬────────┘
               │       │        │
          ┌────▼──┐ ┌──▼───┐ ┌─▼──────┐
          │Hooks  │ │Login │ │Products│  Step Definitions
          │(Before│ │Steps │ │Steps   │
          │/After)│ └──┬───┘ └─┬──────┘
          └────┬──┘    │       │
               │   ┌───▼───────▼───┐
               │   │  Page Objects  │  Screen Object Model
               │   │ (SOM Pattern)  │
               │   │ LoginPage      │
               │   │ ProductsPage   │
               │   │ BasePage       │
               │   └───────┬───────┘
               │           │
          ┌────▼───────────▼──────────┐
          │      Utility Layer        │
          │  Driver  (ThreadLocal)    │
          │  WaitUtils (Explicit/     │
          │            Fluent waits)  │
          │  GestureUtils (W3C Acts)  │
          │  ConfigurationReader      │
          └────────────┬──────────────┘
                       │
               ┌───────▼────────┐
               │ Appium 2.x     │
               │ UiAutomator2   │
               └───────┬────────┘
                       │
               ┌───────▼────────┐
               │ Android Device │
               │ / Emulator     │
               └────────────────┘
```

---

## Project Structure

```
saucelabs-appium-java-bdd/
├── apps/
│   └── SauceLabsApp.apk                 ← Bundled Android target application
├── .github/
│   └── workflows/
│       └── ci.yml                       ← GitHub Actions CI pipeline
├── src/
│   └── test/
│       ├── java/
│       │   └── com/saucelabs/
│       │       ├── debug/
│       │       │   └── PageSourceDumper.java ← Diagnostic utility for XML page dumps
│       │       ├── pages/
│       │       │   ├── BasePage.java    ← Abstract SOM base with guarded interactions
│       │       │   ├── LoginPage.java   ← Login screen object (Fluent pattern)
│       │       │   └── ProductsPage.java← Products catalog screen object
│       │       ├── runners/
│       │       │   ├── CukesRunner.java ← Primary JUnit Platform Suite runner
│       │       │   └── FailedTestRunner.java ← Re-run failed scenarios runner
│       │       ├── step_definitions/
│       │       │   ├── Hooks.java       ← @Before/@After lifecycle + screenshot
│       │       │   ├── LoginStepDefs.java
│       │       │   └── ProductsStepDefs.java
│       │       └── utilities/
│       │           ├── ConfigurationReader.java ← Singleton property loader
│       │           ├── Driver.java       ← ThreadLocal driver factory (Android/iOS)
│       │           ├── WaitUtils.java    ← Explicit + Fluent wait helpers
│       │           └── GestureUtils.java ← W3C Action gesture library
│       └── resources/
│           ├── features/
│           │   ├── Login.feature        ← 5 login scenarios (BDD)
│           │   └── Products.feature     ← 5 product scenarios (BDD)
│           ├── configuration.properties ← All runtime parameters
│           └── logback-test.xml         ← Structured logging config
└── pom.xml                              ← Maven build descriptor
```

---

## Prerequisites

| Tool | Version | Purpose | Download / Guide |
|------|---------|---------|------------------|
| **JDK** | 21+ | Java Runtime & Compiler | [Adoptium Temurin 21](https://adoptium.net/) |
| **Maven** | 3.9+ | Build & Dependency Management | [Maven Download](https://maven.apache.org/download.cgi) |
| **Android Studio** | Latest | AVD Manager + Android SDK | [Android Studio](https://developer.android.com/studio) |
| **Node.js** | 18+ LTS | Appium CLI runtime | [Node.js](https://nodejs.org/) |
| **Appium CLI** | 2.x / 3.x | Mobile automation server | `npm install -g appium` |
| **UiAutomator2** | Latest | Android driver | `appium driver install uiautomator2` |
| **Android SDK** | API 33/34 | System images & platform-tools | Installed via Android Studio SDK Manager |

---

## Environment Setup

### 1. Install Java 21
Verify that `JAVA_HOME` points to your JDK 21 installation:
```bash
java -version
```

---

### 2. Android Studio & Emulator (AVD) Setup Guide

To run the tests after cloning the repository, you need the Android SDK and an Android Emulator (or a physical Android device). Follow the steps below to get the emulator ready in 3–5 minutes.

#### Option A: Setup via Android Studio GUI (Recommended)

1. **Download and Install Android Studio:**
   - Download the official installer from [developer.android.com/studio](https://developer.android.com/studio) and install it with the default settings.

2. **Install Required SDK Components:**
   - Open Android Studio and go to **More Actions** (or **Tools** from the top menu) → **SDK Manager**.
   - In the **SDK Platforms** tab:
     - ☑️ Select `Android 14.0 ("UpsideDownCake") - API Level 34`.
   - In the **SDK Tools** tab, make sure the following components are checked:
     - ☑️ `Android SDK Build-Tools`
     - ☑️ `Android SDK Command-line Tools (latest)`
     - ☑️ `Android Emulator`
     - ☑️ `Android SDK Platform-Tools`
   - Click **Apply** → **OK** to finish downloading.

3. **Create the Virtual Device (AVD):**
   - Open **Device Manager** in Android Studio (**Tools** → **Device Manager**).
   - Click **Create Virtual Device** (or the **+** button).
   - **Select Hardware:** Choose **Pixel 7** under the Phone category and click **Next**.
   - **System Image:**
     - Select **API Level 34** (`UpsideDownCake`, ABI: `x86_64`, Target: `Google APIs`). (If a download icon appears next to it, click to download).
     - Click **Next**.
   - **Verify Configuration (Important!):**
     - Set **AVD Name** to `Pixel_7` exactly. (`configuration.properties` defines `android.avdName=Pixel_7` by default).
     - Keep **Graphics** as `Automatic` or `Hardware - GLES 2.0`.
   - Click **Finish** to complete the setup.

4. **Start and Verify the Emulator:**
   - Click the **Play (▶)** button next to `Pixel_7` in the Device Manager list.
   - Once the emulator boots to the home screen, run the following command in your terminal:
     ```bash
     adb devices
     ```
   - You should see the device listed as ready:
     ```text
     List of devices attached
     emulator-5554    device
     ```

---

#### Option B: Setup via Terminal / CLI (Advanced)

If you prefer to create and launch the emulator directly from the command line without opening the Android Studio GUI:

```bash
# 1. Download SDK components and the API 34 system image
sdkmanager "platform-tools" "platforms;android-34" "system-images;android-34;google_apis;x86_64"

# 2. Create an emulator named Pixel_7
avdmanager create avd -n "Pixel_7" -k "system-images;android-34;google_apis;x86_64" --device "pixel_7"

# 3. Start the emulator
emulator -avd Pixel_7
```

---

#### Option C: Using a Physical Android Device (Alternative)

If you want to run tests on your own Android phone instead of an emulator:
1. On your phone, go to **Settings** → **About phone** → tap **Build number** 7 times to enable **Developer options**.
2. In **Developer options**, enable **USB debugging**.
3. Connect the phone to your computer via USB cable (accept the *"Allow USB debugging?"* prompt on your phone and choose *Always allow*).
4. Run `adb devices` in your terminal and copy the device serial number (e.g., `RF8M1234567`).
5. Set `android.deviceName` in `src/test/resources/configuration.properties` to that serial number (or override it via `-Dandroid.deviceName=RF8M1234567`).

---

### 3. Configure Android SDK Environment Variables

To run `adb` and `emulator` commands from any terminal window and allow Appium to locate the Android SDK automatically, configure your environment variables:

#### Windows
1. Open the Start Menu, search for **"Environment Variables"**, and open it.
2. Under **User variables**, click **New**:
   - **Variable name:** `ANDROID_HOME`
   - **Variable value:** `C:\Users\<YourUsername>\AppData\Local\Android\Sdk`
3. Select the **Path** variable under **User variables**, click **Edit**, and add:
   - `%ANDROID_HOME%\platform-tools`
   - `%ANDROID_HOME%\emulator`
   - `%ANDROID_HOME%\cmdline-tools\latest\bin`

*Or set them in PowerShell with:*
```powershell
[System.Environment]::SetEnvironmentVariable("ANDROID_HOME", "$env:LOCALAPPDATA\Android\Sdk", "User")
[System.Environment]::SetEnvironmentVariable("Path", "$env:Path;$env:ANDROID_HOME\platform-tools;$env:ANDROID_HOME\emulator", "User")
```

#### macOS / Linux (`~/.zshrc` or `~/.bashrc`)
```bash
export ANDROID_HOME=$HOME/Library/Android/sdk
export PATH=$PATH:$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator
```

Verify in a new terminal window:
```bash
adb version
```

---

### 4. Install Appium and Drivers
```bash
# 1. Install Appium CLI
npm install -g appium

# 2. Install the UiAutomator2 Android driver
appium driver install uiautomator2

# 3. Verify the installation
appium driver list --installed
# uiautomator2 should appear in the output.
```

---

### 5. Start the Appium Server
```bash
appium
```
By default, the server listens on `http://127.0.0.1:4723`. Keep this terminal open while the tests run.

---

## Configuration

All runtime configurations live in [`src/test/resources/configuration.properties`](src/test/resources/configuration.properties):

```properties
# Platform: android | ios
platform=android

# Appium Server URL
appium.server.url=http://127.0.0.1:4723

# Android Device Capabilities
# (Ensure android.deviceName matches your 'adb devices' output)
android.deviceName=emulator-5554
android.platformVersion=14.0
android.apiLevel=34
android.avdName=Pixel_7

# Application Path (relative to project root, auto-resolved)
android.app=apps/SauceLabsApp.apk
android.appPackage=com.saucelabs.mydemoapp.android
android.appActivity=com.saucelabs.mydemoapp.android.view.activities.SplashActivity
android.automationName=UiAutomator2
android.noReset=false
android.fullReset=false
android.newCommandTimeout=60
android.autoGrantPermissions=true
android.chromedriverAutodownload=true

# Wait Timeouts (seconds)
explicit.wait.timeout=20
fluent.wait.timeout=15
fluent.wait.polling=500
implicit.wait.timeout=0

# Test Credentials
valid.username=bob@example.com
valid.password=10203040
invalid.password=wrongPass99
unregistered.email=notfound@example.com
locked.username=alice@example.com

# Reporting
screenshot.on.failure=true
```

> **Note:** The credentials above are the public demo credentials of the Sauce Labs demo app, not real accounts.

> **Runtime Override:** Any configuration property can be overridden from the command line:
> ```bash
> mvn test "-Dandroid.deviceName=emulator-5556"
> ```

---

## Running Tests

> ⚠️ **Important for Windows PowerShell users:**
> In PowerShell, Maven `-D` parameters containing dots (like `-Dcucumber.tags=@smoke`) **must be enclosed in double quotes**:
> `mvn test "-Dcucumber.tags=@smoke"`
> If not quoted, PowerShell splits the argument and Maven throws: `[ERROR] Unknown lifecycle phase ".tags=@smoke"`.

### Run by Tags

```bash
# ── Run smoke tests (default profile)
mvn test

# ── Explicit profile runs
mvn test -Psmoke
mvn test -Pregression
mvn test -Pall

# ── Run by Feature
# All Login tests (5 scenarios)
mvn test "-Dcucumber.tags=@login"

# All Product tests (5 scenarios)
mvn test "-Dcucumber.tags=@products"

# ── Run a Specific Scenario by Test Case ID
# Scenario 1 in Login.feature
mvn test "-Dcucumber.tags=@TC1"

# Scenario 2 in Products.feature
mvn test "-Dcucumber.tags=@TC7"

# Run multiple specific test cases
mvn test "-Dcucumber.tags=@TC7 or @TC9"

# ── Combined Tag Filters
mvn test "-Dcucumber.tags=@smoke and @login"
mvn test "-Dcucumber.tags=@regression and not @ignore"
```

### Re-run Failed Tests
If any tests fail during a test run, Cucumber automatically records the failed scenario lines into `target/rerun.txt`. You can immediately re-run only the failed tests:

```bash
mvn test -Dtest=FailedTestRunner "-Dcucumber.features=@target/rerun.txt"
```

---

## Test Suites & Tag Strategy

| Tag | Target | Description |
|-----|--------|-------------|
| `@smoke` | Critical happy-path scenarios | Runs by default on `mvn test` |
| `@regression` | Full feature validation suite | Detailed edge cases, validations, sorting |
| `@login` | `Login.feature` | All 5 login scenarios |
| `@products` | `Products.feature` | All 5 product catalog & cart scenarios |
| `@TC1` | Login Scenario 1 | Successful login with valid credentials |
| `@TC6` | Products Scenario 1 | Default catalog display (titles & prices) |
| `@TC7` | Products Scenario 2 | Navigate to product detail page |
| `@TC8` | Products Scenario 3 | Scroll down using W3C gesture actions |
| `@TC9` | Products Scenario 4 | Add product to cart & verify badge counter |
| `@TC10`| Products Scenario 5 | Apply price sorting (Low to High) |

---

## Framework Design Decisions

### 1. Thread-Safe Driver (`Driver.java`)
Uses `ThreadLocal<AppiumDriver>` so each test thread holds its own driver session. Tests currently run sequentially on a single emulator; the design allows parallel runs when multiple devices are available.

### 2. Screen Object Model (SOM) + Fluent Pattern
Pages inherit from `BasePage.java` which encapsulates element wait guards. Action methods return page instances enabling fluent chaining:
```java
productsPage = loginPage
        .enterUsername("bob@example.com")
        .enterPassword("10203040")
        .tapLoginButton();
```

### 3. W3C Gesture Actions (`GestureUtils.java`)
Mobile interactions (scrolls, swipes, drags) strictly implement the modern **W3C Actions API** (`PointerInput` and `Sequence`). Legacy, deprecated `TouchAction` APIs are avoided.

### 4. Smart Synchronization (`WaitUtils.java`)
- **Zero Implicit Waits**: Prevents polling delays and conflicting timeout behaviors.
- **Explicit & Fluent Waits**: Used before every click and text retrieval with configurable polling intervals.

---

## CI/CD Strategy

The repository includes a GitHub Actions workflow in [`.github/workflows/ci.yml`](.github/workflows/ci.yml):
- Configures Java 21, Android SDK, and KVM hardware acceleration.
- Starts an Android emulator (API 34) and Appium server.
- Executes `mvn test -Psmoke`.
- Uploads HTML reports and screenshots as build artifacts.

---

## Reporting

After test execution, reports are generated automatically under `target/`:

| Report File | Format | Description |
|-------------|--------|-------------|
| `target/cucumber-reports/cucumber-report.html` | HTML | Visual interactive report with embedded failure screenshots |
| `target/cucumber-reports/cucumber-report.json` | JSON | Machine-readable report for CI tools (Allure/Jenkins) |
| `target/rerun.txt` | Text | List of failed scenario line numbers for easy retry |

### View Reports
- **Windows:**
  ```powershell
  Invoke-Item target/cucumber-reports/cucumber-report.html
  ```
- **macOS / Linux:**
  ```bash
  open target/cucumber-reports/cucumber-report.html
  ```

---

## Troubleshooting & Common Issues

### 1. Maven Error: `Unknown lifecycle phase ".tags=@..."`
- **Cause:** Windows PowerShell parses `-Dcucumber.tags=@smoke` as a sub-command.
- **Solution:** Enclose property arguments in quotes:
  ```powershell
  mvn test "-Dcucumber.tags=@smoke"
  ```

### 2. Appium Error: `Connection refused: http://127.0.0.1:4723`
- **Cause:** Appium server is not running.
- **Solution:** Open a new terminal and run `appium`. Wait until you see:
  `[Appium] Appium REST http interface listener started on http://0.0.0.0:4723`

### 3. `Could not find a connected Android device`
- **Cause:** Emulator is not booted or `adb` connection is offline.
- **Solution:**
  1. Run `adb devices`.
  2. If the emulator is `offline`, restart it.
  3. Reset the adb daemon: `adb kill-server && adb start-server`.
  4. Ensure `android.deviceName` in `configuration.properties` matches the device serial from `adb devices`.

---

## Extending the Framework

### Adding a New Screen
1. Create `src/test/java/com/saucelabs/pages/CartPage.java` extending `BasePage`.
2. Define `@AndroidFindBy` elements using `accessibilityId`, `id`, or `xpath`.
3. Implement fluent user interaction methods.

### Adding New Feature Scenarios
1. Create or edit a `.feature` file in `src/test/resources/features/`.
2. Annotate scenarios with appropriate tags (e.g. `@smoke`, `@regression`, `@TC...`).
3. Implement step definitions in `com.saucelabs.step_definitions`.

---

*Built with ❤️ using Appium 2.x, Java 21, Cucumber 7.x, and JUnit 5.*
