extends SceneTree
## Close views of bare hands, reload, free arms, the sword turn and armored grips.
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
		[1,.16,.235,.29,.48,.697,.82],
		[2,.115,.2,.36,.432,.65,.743],
		[5,.37,.51,.62,.69,.774,.91],
		[6,.24,.36,.42,.57,.65,.83],
		[7,.21,.32,.40,.5,.55,.78],
		[0,.25,.51,.78,.85,.94,.99],
		[3,.16,.245,.343,.455,.734,.813],
		[4,.12,.225,.37,.505,.78,.843]]
	for page in 2:
		var sheet:=Image.create(2400,1280,false,Image.FORMAT_RGB8)
		for row in 4:
			var n:=row+page*4
			var id:int=cases[n][0]
			viewer._equip(id)
			viewer._dress([0,0,0,0,0,0,3,1][n])
			viewer.kit.heavy=false
			for col in 6:
				viewer._seek(cases[n][col+1])
				if id==0:
					viewer.index=0
					viewer.phase=cases[n][col+1]
					viewer.idle=false
					viewer.connector=0.
				viewer._process(0.)
				var f=viewer.actor.frames
				var side="_l" if id in [6,7] and col<3 else "_r"
				var center=f["hand"+side].origin.lerp(f["fore"+side].origin,.42)
				if id in [3,4,5]:center=f.hand_l.origin.lerp(f.hand_r.origin,.5)
				var yaw=[.65,1.6,-.62,-.75,1.3,.55][col]
				if side=="_l":yaw=-.92
				if id==0:yaw=-.55 if col>1 else 1.5
				var dist=1.47 if id in [3,4,5] else 1.31
				viewer.cam.position=center+Vector3(sin(yaw),.8 if col==4 else .18,-cos(yaw))*dist
				viewer.cam.look_at(center)
				viewer.cam.v_offset=0.
				await process_frame
				await RenderingServer.frame_post_draw
				var im:=root.get_texture().get_image()
				im.resize(580,356)
				im.convert(Image.FORMAT_RGB8)
				sheet.blit_rect(im,Rect2i(90,18,400,320),Vector2i(col*400,row*320))
		var file:=output.path_join("digits-%s-%d.png"%[Time.get_datetime_string_from_system().replace(":","-"),page])
		if sheet.save_png(file)!=OK:
			quit(1)
			return
		print("Saved ",file)
	quit()
