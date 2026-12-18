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

# Independent CC0 asset pack by Quaternius (not the template game's levels).
from urllib.parse import quote
q=p/'quaternius'
q.mkdir(exist_ok=True)
base='https://raw.githubusercontent.com/Godot-Templates/Godot2.5D/c8eddde5731d431e2c14a158ff2cbac9fd0b26ef/Ultimate%20Platformer%20Pack%20-%20Dec%202021/'
items={'Character.gltf':'Character/glTF/Character.gltf','Tree.gltf':'Nature/glTF/Tree.gltf','Tree_Fruit.gltf':'Nature/glTF/Tree_Fruit.gltf','Bush.gltf':'Nature/glTF/Bush.gltf','Grass_2.gltf':'Nature/glTF/Grass_2.gltf','Rock_1.gltf':'Nature/glTF/Rock_1.gltf','License.txt':'License.txt','Coin.gltf':'Powerups and Pickups/glTF/Coin.gltf','Bee.gltf':'Enemies/glTF/Bee.gltf'}
for dest,src in items.items():
    target=q/dest
    if not target.exists():
        data=urllib.request.urlopen(base+quote(src),timeout=90).read()
        target.write_bytes(data)
