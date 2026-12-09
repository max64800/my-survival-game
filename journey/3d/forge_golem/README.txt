Forge Golem 3D viewer (artifact slug 24967b48-a406-4558-b0ce-9c65475d56e2).
The host will not serve .glb, so golem.js (not committed) = window.GOLEM_B64 = base64 of assets/models/monsters/forge_golem_v0.glb.
Rebuild: python3 -c "import base64;open('golem.js','w').write('window.GOLEM_B64=\"'+base64.b64encode(open('../../../assets/models/monsters/forge_golem_v0.glb','rb').read()).decode()+'\";')"
Then publish_files index.html + golem.js to the same slug.
