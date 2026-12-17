import pathlib, urllib.request, zipfile, io, runpy
p=pathlib.Path(__file__).parent/'assets'
p.mkdir(exist_ok=True)
if not (p/'player.glb').exists():
    url='https://codeload.github.com/KayKit-Game-Assets/KayKit-Character-Pack-Adventures-1.0/zip/refs/heads/main'
    with zipfile.ZipFile(io.BytesIO(urllib.request.urlopen(url, timeout=90).read())) as z:
        for suffix,out in [('Characters/gltf/Mage.glb','player.glb'),('LICENSE.txt','KAYKIT-LICENSE.txt')]:
            name=next(n for n in z.namelist() if n.endswith(suffix))
            (p/out).write_bytes(z.read(name))
runpy.run_path(str(pathlib.Path(__file__).parent/'assets_generate.py'))
