"""
Patches renfield fsutils.py to store data relative to the executable.
Data is stored in: dist\renfield\data\
"""
from pathlib import Path
import sys

src = Path("src/renfield/renfield/lib/fsutils.py")
if not src.exists():
    print(f"ERROR: {src} not found")
    sys.exit(1)

src.write_text('''#!/usr/bin/env python3
"""
fsutils.py - Modified to store data relative to the executable.
Original: https://github.com/mbridak/renfield
"""
import os, sys, subprocess
from pathlib import Path

WORKING_PATH = Path(os.path.dirname(os.path.abspath(__file__)))
MODULE_PATH = WORKING_PATH
APP_DATA_PATH = MODULE_PATH / "../data"

def _get_data_path():
    if getattr(sys, "frozen", False):
        # PyInstaller exe is in: dist\\renfield\\renfield.exe
        # Store data in:         dist\\renfield\\data\\
        data_path = Path(sys.executable).parent / "data"
        os.makedirs(data_path, exist_ok=True)
        return data_path
    else:
        try:
            from appdata import AppDataPaths
            p = AppDataPaths(name="renfield")
            p.setup()
            return Path(p.app_data_path)
        except Exception:
            return Path.home() / "renfield"

USER_DATA_PATH = _get_data_path()
HOME_PATH = str(USER_DATA_PATH)
CONFIG_PATH = USER_DATA_PATH
CONFIG_FILE = CONFIG_PATH / "renfield.json"
LOG_FILE = USER_DATA_PATH / "renfield_debug.log"

def openFileWithOS(file):
    if sys.platform == "win32": os.startfile(file)
    elif sys.platform == "darwin": subprocess.Popen(["open", file])
    else: subprocess.Popen(["xdg-open", file])
''', encoding="utf-8")
print("renfield fsutils.py patched -> data stored in dist\\renfield\\data\\")
