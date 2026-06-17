# How to build and release EVO3X SunSnip

EVO3X SunSnip uses **Maven** to compile and **jpackage** (built into JDK 14+) to produce
native installers. No commercial or third-party tools are required.

---

## Prerequisites

| Tool | Version | Notes |
|------|---------|-------|
| JDK | **14 or later** | Must include `jpackage` (all JDK 14+ distributions do) |
| Maven | 3.6+ | `mvn` must be on your PATH |
| ImageMagick | any | Only needed once, to generate icon files |
| WiX Toolset 3.x | 3.x | **Windows only**, needed for `.exe` output. [wixtoolset.org](https://wixtoolset.org/) — free & open source. Skip if you only need `.msi`. |

Verify your setup:
```bash
java -version      # must say 14 or higher
jpackage --version # must exist
mvn -version
```

---

## One-time setup: generate icons

Icons are derived from the source PNG at `src/main/resources/img/app-icon-64.png`
and are not stored in the repository.

**Windows:**
```bat
packaging\icons\generate-icons.bat
```
Produces `packaging\icons\SunSnip.ico`.

**Linux / macOS:**
```bash
bash packaging/icons/generate-icons.sh
```
Produces `packaging/icons/Ginj.png` (Linux) and `packaging/icons/SunSnip.icns` (macOS).

---

## Updating the version number

Change the version string in **three places** before a release:

1. `src/main/java/info/ginj/Ginj.java` — `APP_VERSION = "1.x.x"`
2. `pom.xml` — `<version>0.x.y</version>` **and** `<app.version>0.x.y</app.version>`

That's it. The old `build_installer.install4j` file is no longer used and can be deleted.

---

## Build commands

### Quick test (fat jar only — no installer)

```bash
mvn clean package
java -jar target/SunSnip.jar
```
This is the fastest way to test a change. No installer is produced.

---

### Full build with native installer

Run the script for your platform. Each script does the Maven build and
then calls jpackage automatically.

#### Windows
```bat
build-windows.bat
```
Output: `target\installer\EVO3X_SunSnip-1.x.x.msi`

#### Linux
```bash
bash build-linux.sh
```
Output: `target/installer/sunsnip_1.x.x_amd64.deb`

Install the result with:
```bash
sudo dpkg -i target/installer/sunsnip_*.deb
```

#### macOS
```bash
bash build-macos.sh
```
Output: `target/installer/EVO3X_SunSnip-1.x.x.dmg`

---

### Building from Maven directly

If you prefer to call Maven yourself:

```bash
# Compile + fat jar only
mvn clean package

# Compile + fat jar + Windows installer
mvn clean verify -P package-windows

# Compile + fat jar + Linux .deb
mvn clean verify -P package-linux

# Compile + fat jar + macOS .dmg
mvn clean verify -P package-macos
```

---

## What jpackage does

jpackage (built into the JDK) replaces Install4j entirely:

- Bundles a trimmed JRE automatically — no separate JDK download needed by end users
- Bundles the ffmpeg binaries from `ffmpeg4.3.1/<platform>/` into an `ffmpeg/` subfolder next to the launcher, exactly as before
- Produces a native installer (`.exe`, `.deb`, `.dmg`) on the platform you run it on
- No licence, no commercial tool, fully open source build

---

## Releasing on GitHub

1. Build the installer on each platform (or use GitHub Actions — see `.github/workflows/`)
2. Go to https://github.com/Ginj-capture/Ginj/releases → **Draft a new release**
3. Fill in:
   - **Tag version**: `v0.x.y`
   - **Release title**: `Release v0.x.y`
   - **Description**: list of changes (use hyphens)
4. Upload files:
   - `target/SunSnip.jar` (the fat jar, for users who have Java already)
   - `target/installer/EVO3X SunSnip-*.msi` (Windows)
   - `target/installer/EVO3X SunSnip-*.dmg` (macOS)
   - `target/installer/sunsnip_*.deb` (Linux)
5. If this is a pre-release, check **"This is a pre-release"**
6. Click **Publish release**

---

## GitHub Actions CI (optional)

A CI workflow that builds all three platform installers automatically on every
tag push can be found at `.github/workflows/release.yml`.
This means you never need to build the macOS or Linux installer on your local
machine — just push a tag and the installers appear as release assets.

---

## Troubleshooting

| Error | Fix |
|-------|-----|
| `jpackage: command not found` | Make sure you have JDK 14+ (not just JRE). Run `java -version` and `javac -version`. |
| `WiX toolset not found` | Install WiX 3.x from [wixtoolset.org](https://wixtoolset.org/) or switch `<type>EXE</type>` to `<type>MSI</type>` in `pom.xml`. |
| `packaging/icons/SunSnip.ico not found` | Run `packaging\icons\generate-icons.bat` first (Windows). |
| Build succeeds but ffmpeg is missing | Place ffmpeg binary in `ffmpeg4.3.1/<platform>/ffmpeg[.exe]`. |
