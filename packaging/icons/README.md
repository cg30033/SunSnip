# Icons

This folder must contain the native icon files used by jpackage.
They are **not committed to the repository** (they are in `.gitignore`)
because they are generated from the source PNG at build time.

## How to generate them

### Windows
```
packaging\icons\generate-icons.bat
```
Produces `Ginj.ico`. Requires [ImageMagick](https://imagemagick.org/).

### Linux / macOS
```bash
bash packaging/icons/generate-icons.sh
```
Produces:
- `Ginj.png`  — used by the Linux `.deb` installer
- `Ginj.icns` — used by the macOS `.dmg` installer (macOS only)

Requires ImageMagick on Linux, or `sips` + `iconutil` on macOS (Xcode tools).

## File summary

| File        | Used by         | Format                    |
|-------------|-----------------|---------------------------|
| `Ginj.ico`  | Windows `.exe`  | Multi-resolution ICO      |
| `Ginj.icns` | macOS `.dmg`    | Apple Icon Image          |
| `Ginj.png`  | Linux `.deb`    | 512×512 PNG               |
