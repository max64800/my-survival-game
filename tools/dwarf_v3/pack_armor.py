"""Extract a shared suit and four fitted beard meshes from the game models."""
import json
import struct
from pathlib import Path

BUILD = Path(__file__).parent / 'build'
FACES = ('happy', 'topknot', 'oldsly', 'blond')


def read(name):
    raw = (BUILD / (name+'.glb')).read_bytes()
    end = 20 + struct.unpack_from('<I', raw, 12)[0]
    return json.loads(raw[20:end]), memoryview(raw)[end+8:]


def joints(doc):
    return [doc['nodes'][j]['name'] for j in doc['skins'][0]['joints']]


def pack(tier):
    out = dict(asset={'version':'2.0'}, scene=0, scenes=[dict(nodes=[])], nodes=[], meshes=[],
               materials=[], textures=[], images=[], accessors=[], bufferViews=[])
    data = bytearray()
    folder = Path('assets/characters/dwarf').absolute()
    cap = 'armor_cap' if tier=='leather' else 'armor_'+tier+'_plate'
    files = [('armor_hide' if tier=='leather' else cap, 'happy', ('armor_',))]
    if tier!='leather':
        files.append(('armor_'+tier, 'happy', ('armor_legs_', 'armor_feet_')))
    files.extend(('hathair/'+cap+'_hair_'+face, face, ('armor_head_hair',)) for face in FACES[1:])
    for filename, face, slots in files:
        src, binary = read(str(folder / filename))
        target = joints(read(face+'.review')[0])
        assert [n.removesuffix('_even') for n in target] == joints(src), filename
        cache = {}

        def view(i):
            v = src['bufferViews'][i].copy()
            start = v.get('byteOffset',0)
            v['byteOffset'] = len(data)
            data.extend(binary[start:start+v['byteLength']])
            data.extend(bytes(-len(data)%4))
            out['bufferViews'].append(v)
            return len(out['bufferViews'])-1

        def accessor(i):
            a = src['accessors'][i].copy()
            a['bufferView'] = view(a['bufferView'])
            out['accessors'].append(a)
            return len(out['accessors'])-1

        def material(i):
            if i in cache:
                return cache[i]
            m = src['materials'][i]
            for channel in [m, m.get('pbrMetallicRoughness',{})]:
                for key, tex in channel.items():
                    if not key.endswith('Texture'):
                        continue
                    image = src['images'][src['textures'][tex['index']]['source']].copy()
                    image['bufferView'] = view(image['bufferView'])
                    tex['index'] = len(out['textures'])
                    out['textures'].append(dict(source=len(out['images'])))
                    out['images'].append(image)
            cache[i] = len(out['materials'])
            out['materials'].append(m)
            return cache[i]

        for node in src['nodes']:
            name = node['name']
            if not name.startswith(slots) or 'mesh' not in node:
                continue
            hair = name.startswith('armor_head_hair')

            for part in src['meshes'][node['mesh']]['primitives']:
                part['attributes'] = {k: accessor(v) for k,v in part['attributes'].items() if k in ('POSITION','NORMAL','TEXCOORD_0','JOINTS_0','WEIGHTS_0','TANGENT')}
                part['indices'] = accessor(part['indices'])
                if hair:
                    part.pop('material',None)  # Reuse this dwarf's painted head.
                else:
                    part['material'] = material(part['material'])
                out['scenes'][0]['nodes'].append(len(out['nodes']))
                out['nodes'].append(dict(mesh=len(out['meshes']),extras={'piece':name,'face':face if hair else ''}))
                out['meshes'].append(dict(primitives=[part]))
    out['buffers'] = [{'byteLength':len(data)}]
    header = json.dumps(out,separators=(',',':')).encode()
    header += b' '*(-len(header)%4)
    with (BUILD/(tier+'.kit.glb')).open('wb') as dest:
        dest.write(struct.pack('<4sIIII',b'glTF',2,28+len(header)+len(data),len(header),0x4E4F534A))
        dest.write(header)
        dest.write(struct.pack('<II',len(data),0x004E4942))
        dest.write(data)
    print(tier,len(out['nodes']),len(data))


if __name__ == '__main__':
    import sys
    for tier in sys.argv[1:] or ['leather','copper','bronze']:
        pack(tier)
