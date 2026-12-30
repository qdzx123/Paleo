"""Split the large Godot files for static hosts. Run after build_web.py."""
import argparse
import hashlib
import json
import shutil
from pathlib import Path


WEB = Path(__file__).resolve().parents[1] / "build" / "web"
CHUNK_SIZE = 8 * 1024 * 1024

# Keep the streaming WebAssembly loader, progress and retry behavior. The local
# helper is scoped to the engine preloader, leaving all other requests alone.
LOADER = """
 async function loadGameFile(name) {
   const manifest = GAME_PARTS;
   if (!Object.hasOwn(manifest, name)) return fetch(name);
   const responses = await Promise.all(manifest[name].map(async path => {
     const part = await fetch(path);
     if (!part.ok) throw Error(path + ' · HTTP ' + part.status);
     return part;
   }));
   const stream = new ReadableStream({
     async start(controller) {
       for (const part of responses) {
         const reader = part.body.getReader();
         while (true) {
           const {done, value} = await reader.read();
           if (done) break;
           controller.enqueue(value);
         }
       }
       controller.close();
     }
   });
   const type = name.endsWith('.wasm') ? 'application/wasm' : 'application/octet-stream';
   return new Response(stream, {headers: {'Content-Type': type}});
 }
"""


def prepare(dest):
    dest.mkdir(parents=True, exist_ok=True)
    if dest.resolve() == WEB.resolve():
        raise ValueError("Choose a separate directory for the split files.")
    engine = (WEB / "index.js").read_text(encoding="utf-8")
    entry = "function loadFetch(file, tracker, fileSize, raw)"
    call = "return fetch(file).then(function (response)"
    if engine.count(entry) != 1 or engine.count(call) != 1:
        raise ValueError("Check Godot's loader before updating this build.")
    manifest = {}
    for asset in sorted(WEB.iterdir()):
        if not asset.is_file() or asset.name in (".nojekyll", "index.js"):
            continue
        if asset.name not in ("index.pck", "index.wasm"):
            shutil.copyfile(asset, dest / asset.name)
            continue
        parts = []
        with asset.open("rb") as src:
            while data := src.read(CHUNK_SIZE):
                digest = hashlib.sha256(data).hexdigest()[:16]
                name = f"game-{len(parts)}-{digest}{asset.suffix}"
                (dest / name).write_bytes(data)
                parts.append(name)
        manifest[asset.name] = parts
        if b"".join((dest / name).read_bytes() for name in parts) != asset.read_bytes():
            raise ValueError(f"Failed to verify {asset.name}")
    loader = LOADER.replace("GAME_PARTS", json.dumps(manifest))
    engine = engine.replace(entry, loader + entry).replace(call, call.replace("fetch(", "loadGameFile("))
    (dest / "index.js").write_text(engine, encoding="utf-8", newline="\n")
    print("Verified", {key: len(names) for key, names in manifest.items()})


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("destination", type=Path, help="A separate static output directory")
    prepare(parser.parse_args().destination)
