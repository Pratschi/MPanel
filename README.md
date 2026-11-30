# MPanel
A Service and App for Windows/Linux Servers that allows for their easy management.

[![Build Status](https://github.com/pratschi/proyectopersonal/actions/workflows/build.yml/badge.svg)](https://github.com/pratschi/proyectopersonal/actions/workflows/build.yml)
[![Latest Release](https://img.shields.io/github/v/release/pratschi/proyectopersonal?display_name=tag&sort=semver)](https://github.com/pratschi/proyectopersonal/releases/latest)

[![Commits Since Release](https://img.shields.io/github/commits-since/pratschi/proyectopersonal/latest?sort=semver)](https://github.com/Pratschi/proyectopersonal/commits/main/)
[![Last Commit](https://img.shields.io/github/last-commit/pratschi/proyectopersonal)](https://github.com/pratschi/proyectopersonal/commits/main/)

<br>

## Installation

### Automated installer (Linux x86_64)
The installer downloads the latest release and installs MPanel to
`/usr/local/bin/mpanel`. On Debian and Ubuntu, it also installs PHP CLI if it is
not already available.

```bash
curl -fsSL https://raw.githubusercontent.com/Pratschi/MPanel/main/scripts/linux-installer.sh | sudo bash
```

### Automated installer (Windows x86_64)
Run in CMD/PowerShell:
```powershell
curl.exe -fsSL https://raw.githubusercontent.com/Pratschi/MPanel/main/scripts/windows-installer.bat -o "%TEMP%\mpanel-installer.bat" && "%TEMP%\mpanel-installer.bat"
```

### APT (Debian/Ubuntu amd64)
Add the MPanel Signing key:
```bash
sudo install -d -m 0755 /usr/share/keyrings
curl -fsSL https://mpanel.github.io/apt/mpanel-archive.asc | sudo gpg --dearmor --yes -o /usr/share/keyrings/mpanel-archive.gpg
```

Add the Repository:
```bash
echo "deb [arch=amd64 signed-by=/usr/share/keyrings/mpanel-archive.gpg] https://mpanel.github.io/apt stable main" | sudo tee /etc/apt/sources.list.d/mpanel.list >/dev/null
```

Install MPanel:
```bash
sudo apt update
sudo apt install mpanel
```

The APT package installs the required PHP CLI dependency automatically.

**Get more information about:**
* **Usage:** `docs/Usage.md`
* **Compilation:** `docs/Compilation.md`
* **Github Workflows:** `docs/Workflows.md`