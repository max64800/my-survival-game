The Soot Moth 3D viewer (F1317).
The host will not serve .glb, so moth.js (not committed) = window.SM_B64 = base64 of assets/models/monsters/soot_moth_v1.glb.
Rebuild (from this folder):
python3 -c "import base64,json;open('moth.js','w').write('window.SM_B64='+json.dumps(base64.b64encode(open('../../../assets/models/monsters/soot_moth_v1.glb','rb').read()).decode())+';')"
Then publish_files index.html + moth.js to the same slug, and delete moth.js.
Published page (slug): 469710ca-1deb-4fe6-b414-854ff9c3e98c  (the older Dec 9 'The Soot Moth' page with sounds is a different one; leave it alone)
