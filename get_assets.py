import pathlib, urllib.request, zipfile, io, runpy
p=pathlib.Path(__file__).parent/'assets'
p.mkdir(exist_ok=True)
models={'Mage':'player','Knight':'knight','Barbarian':'barbarian','Rogue':'rogue','Rogue_Hooded':'hooded'}
if any(not (p/(v+'.glb')).exists() for v in models.values()):
    url='https://codeload.github.com/KayKit-Game-Assets/KayKit-Character-Pack-Adventures-1.0/zip/refs/heads/main'
    with zipfile.ZipFile(io.BytesIO(urllib.request.urlopen(url, timeout=90).read())) as z:
        for src,dest in models.items():
            name=next(n for n in z.namelist() if n.endswith('Characters/gltf/'+src+'.glb'))
            (p/(dest+'.glb')).write_bytes(z.read(name))
        name=next(n for n in z.namelist() if n.endswith('LICENSE.txt'))
        (p/'KAYKIT-LICENSE.txt').write_bytes(z.read(name))
runpy.run_path(str(pathlib.Path(__file__).parent/'assets_generate.py'))
runpy.run_path(str(pathlib.Path(__file__).parent/'portraits_generate.py'))
