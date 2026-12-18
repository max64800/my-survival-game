extends SceneTree
## Matched spear, mace, spinning strikes and rear armor views.
## Use -- capture=OUTPUT_DIRECTORY to select an existing output directory.
func _initialize() -> void:
	call_deferred("_review")

func _review() -> void:
	var viewer=load("res://src/debug/sword_study.tscn").instantiate()
	root.add_child(viewer)
	viewer.set_process(false)
	for child in viewer.get_children():
		if child is CanvasLayer:child.visible=false
	var output:=ProjectSettings.globalize_path("res://../").simplify_path()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("capture="):output=arg.trim_prefix("capture=")
	var cases=[
		[2,.0,.115,.2,.36,.59,.743],
		[1,.145,.218,.275,.446,.524,.585],
		[3,.61,.63,.682,.746,.813,.88],
		[4,.56,.603,.669,.723,.78,.843],
		[2,0.,.115,.2,.36,.59,.743],
		[3,.16,.245,.525,.63,.74,.813],
		[4,.16,.225,.505,.61,.72,.78],
		[1,.145,.446,.757,.789,.837,.895]]
	for page in 2:
		var sheet:=Image.create(2400,1280,false,Image.FORMAT_RGB8)
		for row in 4:
			var n:=row+page*4
			var id:int=cases[n][0]
			viewer._equip(id)
			viewer._dress([3,0,3,2,3,3,2,3][n])
			viewer.kit.heavy=false
			for col in 6:
				viewer._seek(cases[n][col+1])
				if id==0:
					viewer.index=2
					viewer.phase=cases[n][col+1]
					viewer.idle=false
					viewer.connector=0.
				viewer._process(0.)
				var f=viewer.actor.frames
				var center=Vector3(0,.83,-.12)
				var yaw=1.57 if n==0 else .15
				var dist=4.85
				if n in [2,3]:dist=5.95
				if n==0:
					dist=2.68
					center=f.chest.origin+Vector3(0,-.11,-.16)
				if n in [4,5,6]:
					center=viewer.actor.transform*f.chest.origin
					dist=2.12
					yaw=PI+viewer.actor.rotation.y
					if n==4:yaw=PI
				if n in [1,7]:yaw=1.35 if col in [0,2,3,5] else .42
				viewer.cam.position=center+Vector3(sin(yaw),.115 if n==0 else .065,-cos(yaw))*dist
				viewer.cam.look_at(center)
				viewer.cam.v_offset=0.
				await process_frame
				await RenderingServer.frame_post_draw
				var im:=root.get_texture().get_image()
				im.resize(580,356)
				im.convert(Image.FORMAT_RGB8)
				sheet.blit_rect(im,Rect2i(90,18,400,320),Vector2i(col*400,row*320))
		var file:=output.path_join("sweep-%s-%d.png"%[Time.get_datetime_string_from_system().replace(":","-"),page])
		if sheet.save_png(file)!=OK:
			quit(1)
			return
		print("Saved ",file)
	quit()
