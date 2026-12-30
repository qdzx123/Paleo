"""Build a self-contained GitHub Pages directory from a temporary Godot project."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

root = Path(__file__).resolve().parents[1]
output = root / "build" / "web"
godot = os.environ.get("GODOT", "godot")


def web_font(project):
    """Keep game text, Latin, and common Chinese characters. Never change the source font."""
    from fontTools import subset
    from fontTools.ttLib import TTFont
    path = project / "assets/fonts/NotoSansSC-VF.ttf"
    font = TTFont(path)
    points = set(range(32, 0x250)) | set(range(0x2000, 0x2070)) | set(range(0x3000, 0x3040))
    for folder, ext in (("locales", "*.json"), ("scripts", "*.gd"), ("data", "*.json")):
        for f in (project / folder).rglob(ext):
            points.update(map(ord, f.read_text(encoding="utf-8")))
    for first in range(0xb0, 0xd8):
        for second in range(0xa1, 0xff):
            points.update(map(ord, bytes([first, second]).decode("gb2312", "ignore")))
    opt = subset.Options()
    opt.name_IDs = ["*"]
    selection = subset.Subsetter(opt)
    selection.populate(unicodes=points)
    selection.subset(font)
    for record in font["name"].names:
        if record.nameID in (1, 3, 4, 6, 16, 21):
            name = "PaleoSCWeb" if record.nameID == 6 else "Paleo SC Web"
            record.string = name.encode(record.getEncoding())
    font.save(path)


def run(project, *args):
    subprocess.run([godot, "--headless", "--path", str(project), *args], check=True)


def build():
    output.mkdir(exist_ok=True, parents=True)
    with tempfile.TemporaryDirectory(dir=output.parent) as tmp:
        project = Path(tmp)
        for name in ("assets", "data", "locales", "scenes", "scripts", "web"):
            shutil.copytree(root / name, project / name)
        for name in ("project.godot", "export_presets.cfg"):
            shutil.copy2(root / name, project)
        web_font(project)
        run(project, "--import")
        run(project, "--export-release", "Web", str(output / "index.html"))
    for asset in ("misc/copertina.webp", "ui/roccia.webp", "fonts/OFL-NotoSansSC.txt"):
        shutil.copy2(root / "assets" / asset, output)
    (output / ".nojekyll").touch()
    for file in ("index.html", "index.pck", "index.wasm", "index.js"):
        print(file, (output / file).stat().st_size)


if __name__ == "__main__":
    build()
