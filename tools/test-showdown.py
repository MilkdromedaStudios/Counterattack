# Run from the repository root with Python 3. No external packages needed.
import json,re,xml.etree.ElementTree as ET
from pathlib import Path
root=Path(__file__).resolve().parents[1]
project=json.loads((root/'showdown-scripts.project.json').read_text())
# Plain `rojo serve` (default.project.json) serves the Showdown overlay.
assert json.loads((root/'default.project.json').read_text())['tree']=={'$path':'showdown-scripts.project.json'}
# The overlay syncs the whole Killers folder, so every fighter module (and any added later) reaches Studio.
assert project['tree']['ReplicatedStorage']['Characters']['Killers']['$path']=='src/ReplicatedStorage/Characters/Killers'
assert project['tree']['ReplicatedStorage']['Assets']['Characters']['$path']=='src/ReplicatedStorage/Assets/Characters'
killers=root/'src/ReplicatedStorage/Characters/Killers'
fighters={p.stem: {'$path': str(p.relative_to(root))} for p in sorted(killers.glob('*.luau')) if "Factory.New(" in p.read_text()}
assert len(fighters)==29
assert (root/'src/ReplicatedStorage/Characters/Killers/Superman.luau').is_file()
kinds={'melee','beam','burst','blast','area','dash','car','combo','snare','pull','blind','reveal','guard','parry','speed','stealth','heal','vault'}
for name, config in fighters.items():
    source=(root/config['$path']).read_text()
    moves=re.findall(r'\{"([^"]+)", "([^"]+)", (\d+), (\d+), ([\d.]+)\}',source)
    assert len(moves)==(5 if name=='Batman' else 4),(name,moves)
    assert len({m[0] for m in moves})==len(moves)
    for label,kind,damage,distance,cooldown in moves:
        assert kind in kinds and float(cooldown)>0,(name,label)
        assert int(damage)>=0 and int(distance)>=0
    # Marketplace rigs: binary .rbxm ones are checked by tools/verify-rigs.py on a built place;
    # the XML ones get the same R6 checks here.
    rigs=root/'src/ReplicatedStorage/Assets/Characters/Killer'
    if (rigs/f'{name}.rbxm').is_file():
        assert not (rigs/f'{name}.rbxmx').exists(),name
        assert (rigs/f'{name}.rbxm').read_bytes()[:8]==b'<roblox!',name
        continue
    model=ET.parse(rigs/f'{name}.rbxmx').getroot().find('Item')
    assert model is not None and model.get('class')=='Model'
    children=list(model.findall('Item'))
    by_name={i.findtext('Properties/string[@name="Name"]'):i for i in children}
    refs={i.get('referent') for i in model.iter('Item')}
    assert model.findtext('Properties/Ref[@name="PrimaryPart"]')==by_name['HumanoidRootPart'].get('referent')
    assert by_name['Humanoid'].findtext('Properties/token[@name="RigType"]')=='0'
    for part in ['Head','Torso','Left Arm','Right Arm','Left Leg','Right Leg','HumanoidRootPart']:
        assert by_name[part].get('class')=='Part'
    # Animate.client.luau waits for Torso["Right Shoulder"] etc.: RootJoint lives in the HumanoidRootPart, the rest in the Torso
    def motor_names(part): return {i.findtext('Properties/string[@name="Name"]') for i in part.findall('Item') if i.get('class')=='Motor6D'}
    assert motor_names(by_name['HumanoidRootPart'])=={'RootJoint'},name
    assert motor_names(by_name['Torso'])=={'Neck','Right Shoulder','Left Shoulder','Right Hip','Left Hip'},name
    assert len([i for i in model.iter('Item') if i.get('class')=='Motor6D'])==6
    for item in model.iter('Item'):
        if item.get('class') in {'Motor6D','WeldConstraint'}:
            # Rojo writes WeldConstraint refs as Part0Internal/Part1Internal
            assert all((item.findtext(f'Properties/Ref[@name="{p}"]') or item.findtext(f'Properties/Ref[@name="{p}Internal"]')) in refs for p in ('Part0','Part1'))
    assert not any(i.get('class') in {'Script','LocalScript','ModuleScript'} for i in model.iter('Item'))
print('29 fighter definitions and their rigs verified (XML R6 structure checked for .rbxmx); existing Superman present.')
