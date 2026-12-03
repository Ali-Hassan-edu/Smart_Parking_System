import pathlib

root = pathlib.Path(r"f:/Smart_Parking_System/SmartPark-FYP/apps/smartpark/lib")
import_line = "import 'package:smartpark/shared/navigation/app_back_button.dart';\n"
skip = {
    "admin_login_screen.dart",
    "login_screen.dart",
    "register_screen.dart",
    "screen_gallery_screen.dart",
    "splash_screen.dart",
    "onboarding_screen.dart",
}
changed = []
for path in root.rglob("*.dart"):
    if path.name in skip:
        continue
    text = path.read_text(encoding="utf-8")
    if "AppBar(title:" not in text:
        continue
    lines = []
    dirty = False
    for line in text.splitlines(keepends=True):
        if "AppBar(title:" in line and "leading:" not in line and "DriverMenuButton" not in line:
            line = line.replace("AppBar(title:", "AppBar(leading: const AppBackButton(), title:", 1)
            dirty = True
        lines.append(line)
    if not dirty:
        continue
    text = "".join(lines)
    if "app_back_button.dart" not in text:
        idx = text.rfind("import ")
        end = text.find("\n", idx)
        text = text[: end + 1] + import_line + text[end + 1 :]
    path.write_text(text, encoding="utf-8")
    changed.append(path.name)
print(f"updated {len(changed)}")
for name in changed:
    print(name)
