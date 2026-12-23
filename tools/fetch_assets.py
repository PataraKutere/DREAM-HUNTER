"""Fetch CC0 Poly Haven art at build time; the exported game is offline."""
import hashlib
import json
from pathlib import Path
import urllib.request
from concurrent.futures import ThreadPoolExecutor

root = Path(__file__).resolve().parents[1] / "assets"
def get(url):
    req = urllib.request.Request(url, headers={"User-Agent":"DreamHunter/0.7.0 (asset build)"})
    with urllib.request.urlopen(req, timeout=60) as response:
        return response.read()
def fetch(path, entry):
    path.parent.mkdir(parents=True, exist_ok=True)
    if path.exists() and hashlib.md5(path.read_bytes()).hexdigest() == entry["md5"]:
        return
    data = get(entry["url"])
    if hashlib.md5(data).hexdigest() != entry["md5"]:
        raise RuntimeError(f"Checksum mismatch: {path}")
    path.write_bytes(data)
def model(name):
    info = json.loads(get("https://api.polyhaven.com/files/"+name))
    spec = info["gltf"]["1k"]["gltf"]
    folder = root/name
    fetch(folder/"model.gltf",spec)
    for name, item in spec["include"].items():
        fetch(folder/name,item)
def texture(name):
    info = json.loads(get("https://api.polyhaven.com/files/"+name))
    for key, filename in [("Diffuse","diffuse.jpg"),("nor_gl","normal.jpg"),("Rough","rough.jpg")]:
        fetch(root/name/filename,info[key]["1k"]["jpg"])
if __name__ == "__main__":
    with ThreadPoolExecutor(max_workers=5) as pool:
        jobs = [pool.submit(model,n) for n in ["Sofa_01","ArmChair_01","WoodenTable_02","WoodenTable_03","ClassicConsole_01","GothicCabinet_01","GothicBed_01","Shelf_01","painted_wooden_chair_02","vintage_suitcase","vintage_grandfather_clock_01","wooden_crate_01","utility_box_02","Barrel_02","power_box_01"]]
        jobs += [pool.submit(texture,n) for n in ["wood_floor","painted_plaster_wall","dirty_carpet","worn_tile_floor"]]
        for job in jobs:
            job.result()
    print("CC0 assets downloaded and checksum verified.")
