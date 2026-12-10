The Chain Warden 3D viewer (artifact slug 7b9169cf-5447-4158-8e6a-01080b3fedd6).
The host will not serve .glb, so warden.js (not committed) = window.CW_B64 = {w,l,h}: base64 of
assets/models/monsters/chain_warden_v1.glb, chain_warden_link.glb and chain_warden_hook.glb.
Rebuild (from this folder):
python3 -c "import base64,json;M='../../../assets/models/monsters/';b=lambda f:base64.b64encode(open(M+f,'rb').read()).decode();open('warden.js','w').write('window.CW_B64='+json.dumps({'w':b('chain_warden_v1.glb'),'l':b('chain_warden_link.glb'),'h':b('chain_warden_hook.glb')})+';')"
Then publish_files index.html + warden.js to the same slug.
