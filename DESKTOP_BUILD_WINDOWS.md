# Dynamic Excel Builder - Windows Desktop EXE Build Guide

This project can be packaged as a Windows 10/11 desktop application using:

- .NET 8 WPF
- Microsoft WebView2
- Existing React frontend
- Existing FastAPI backend packaged with PyInstaller
- Inno Setup installer

The final user experience is:

```text
Download DynamicExcelBuilderSetup.exe → Install → Open → Use Offline
```

No Render hosting is required.

---

## What Was Added

```text
desktop/DesktopApp/                  .NET WPF desktop wrapper
desktop/installer/DynamicExcelBuilder.iss  Inno Setup installer config
scripts/build-windows-desktop.ps1    Full Windows build script
.github/workflows/windows-desktop-build.yml GitHub Actions Windows builder
```

---

## Build On Windows 10/11 Locally

### 1. Install Requirements

Install these on your Windows build machine:

1. Node.js 20+
2. Python 3.11+
3. .NET 8 SDK
4. Inno Setup 6
5. Git

### 2. Open PowerShell

From the project root:

```powershell
cd dynamic-excel-builder
powershell -ExecutionPolicy Bypass -File .\scripts\build-windows-desktop.ps1 -Version 1.0.0
```

### 3. Output

Portable app folder:

```text
release/DynamicExcelBuilder-1.0.0-win-x64/
```

Installer EXE:

```text
release/DynamicExcelBuilderSetup-1.0.0.exe
```

---

## Build Using GitHub Actions

1. Push the project to GitHub.
2. Open your repository on GitHub.
3. Go to **Actions**.
4. Select **Build Windows Desktop EXE**.
5. Click **Run workflow**.
6. After the build completes, download the artifact:

```text
DynamicExcelBuilder-Windows-Installer
```

Inside it you will get:

```text
DynamicExcelBuilderSetup-<version>.exe
```

---

## Runtime Behavior

When the desktop app opens:

1. WPF starts.
2. WPF launches the bundled backend:

```text
app/backend/dynamic-excel-backend.exe
```

3. Backend runs locally:

```text
http://127.0.0.1:8765
```

4. WebView2 loads frontend files from:

```text
app/frontend/index.html
```

5. The React app calls local backend only.

Everything works offline.

---

## Important Notes

- Build must be done on Windows because WPF targets Windows.
- The created installer is for Windows x64.
- WebView2 runtime is present on most Windows 10/11 machines. If missing, Microsoft installs it automatically with Edge/WebView2 runtime.
- No cloud hosting is needed.
