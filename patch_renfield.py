"""
Patches renfield __main__.py to fix crash when ContestName is None.

When not1mm sends a NEWDB message before a contest is selected,
ContestName is None causing:
  ModuleNotFoundError: No module named 'renfield.plugins.None'
"""
from pathlib import Path

target = Path("src/renfield/renfield/__main__.py")
if not target.exists():
    print(f"ERROR: {target} not found")
    exit(1)

content = target.read_text(encoding="utf-8")

if "_contest_name" in content:
    print("renfield __main__.py already patched.")
    exit(0)

old1 = '            self.active_contest = json_data.get("ContestName", "")\n            self.contest = doimp(json_data.get("ContestName"))'
new1 = ('            self.active_contest = json_data.get("ContestName", "")\n'
        '            _contest_name = json_data.get("ContestName")\n'
        '            if _contest_name is None:\n'
        '                self.log_info("NEWDB: ContestName is None, skipping")\n'
        '                return\n'
        '            self.contest = doimp(_contest_name)')

old2 = ('        if json_data.get("cmd") == "CURRENT_CONTEST":\n'
        '            self.active_contest = json_data.get("ContestName", "")\n'
        '            self.server_msg.on_update("")\n'
        '            self.contest = doimp(self.active_contest)')
new2 = ('        if json_data.get("cmd") == "CURRENT_CONTEST":\n'
        '            self.active_contest = json_data.get("ContestName", "")\n'
        '            self.server_msg.on_update("")\n'
        '            if not self.active_contest:\n'
        '                self.log_info("CURRENT_CONTEST: ContestName empty, skipping")\n'
        '                return\n'
        '            self.contest = doimp(self.active_contest)')

count = 0
if old1 in content:
    content = content.replace(old1, new1)
    count += 1
    print("Fix 1 applied: NEWDB None check")
else:
    print("WARNING: Fix 1 pattern not found")

if old2 in content:
    content = content.replace(old2, new2)
    count += 1
    print("Fix 2 applied: CURRENT_CONTEST empty check")
else:
    print("WARNING: Fix 2 pattern not found")

target.write_text(content, encoding="utf-8")
print(f"renfield __main__.py patched ({count} fixes applied)")
