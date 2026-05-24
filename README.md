# Renfield Windows Installer

Windows installer for [Renfield](https://github.com/mbridak/renfield) —
the multi-op aggregation server for Not1MM contest logger.

Builds a standalone Windows executable. No Python installation required
on the target machine.

## Requirements

- Windows 10 or newer
- [Python 3.10+](https://www.python.org) — check "Add Python to PATH"
- [Git](https://git-scm.com/download/win) — use default settings

## Installation

1. Download and extract this repository
2. Run `INSTALLEER.bat` as Administrator
3. The build is placed in `dist\renfield\`

## Usage

Start Renfield with:
```
dist\renfield\Start_Renfield.bat
```

Data (server database, logs) is stored in:
```
dist\renfield\data\
```

## Multi-Op setup in Not1MM

In Not1MM go to **File → Settings → Group tab**:
- Connect to server: ✓
- Multicast Group: `239.1.1.1`
- Multicast Port: `2239`
- Interface IP: set to your local LAN IP (not `0.0.0.0` if you use a VPN!)

## Firewall

On first start, click "Allow access" in the Windows Firewall popup.
Or add a rule manually:
```powershell
netsh advfirewall firewall add rule name="Renfield UDP 2239" protocol=UDP dir=in localport=2239 action=allow
netsh advfirewall firewall add rule name="Renfield UDP 2239 Out" protocol=UDP dir=out localport=2239 action=allow
```

## Linux

On Linux, install and run directly without this installer:
```bash
pip3 install renfield
renfield
# or:
uvx renfield
```

## Patches applied

### patch_renfield.py
Fixes a crash when not1mm sends a NEWDB message before a contest
is selected (ContestName is None):
```
ModuleNotFoundError: No module named 'renfield.plugins.None'
```

### patch_fsutils_renfield.py
Stores data next to the executable instead of in AppData.

## Notes

- The PACC plugin is **not** patched in this installer.
  For the PACC multiplier fix, see
  [pacc-patch-not1mm-renfield](https://github.com/PE5JW/pacc-patch-not1mm-renfield)
- Renfield is developed by [mbridak](https://github.com/mbridak/renfield)
- Not1MM plugins are copied to renfield since renfield uses the same plugin format

## License

Installer scripts: MIT  
Renfield: GPL v3 — see [original repository](https://github.com/mbridak/renfield)
