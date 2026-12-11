"""App Store ekran görüntülerini doğrular: tam 1320x2868 ve RGB (alfa yok).

Kullanım (depo kökünden):
    python tool/screenshots/verify_screenshots.py
"""

import glob
import os
import sys

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
EXPECTED = (1320, 2868)

files = sorted(glob.glob(os.path.join(ROOT, "store", "screenshots_ios", "*", "*.png")))
files.append(os.path.join(ROOT, "store", "iap_review_premium.png"))

ok = True
for path in files:
    rel = os.path.relpath(path, ROOT)
    if not os.path.exists(path):
        print(f"YOK   {rel}")
        ok = False
        continue
    with Image.open(path) as im:
        good = im.size == EXPECTED and im.mode == "RGB"
        print(f"{'TAMAM' if good else 'HATA '} {rel}  {im.size[0]}x{im.size[1]}  {im.mode}  {os.path.getsize(path) // 1024} KB")
        ok = ok and good

count = len(files)
print(f"{count} dosya; {'hepsi geçerli' if ok else 'HATA VAR'}")
sys.exit(0 if ok and count == 11 else 1)
