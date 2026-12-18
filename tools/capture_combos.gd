extends SceneTree
## Run with --script res://tools/capture_combos.gd in a graphical session.
## Combo contacts, two-handed heavy attacks, reload and tool motion.
func _initialize() -> void:
	call_deferred("_review")

func _review() -> void:
	var viewer=load("res://src/debug/sword_study.tscn").instantiate()
	root.add_child(viewer)
	viewer.set_process(false)
	for child in viewer.get_children():
		if child is CanvasLayer:child.visible=false
	var output:=ProjectSettings.globalize_path("user://").simplify_path()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("capture="):output=arg.trim_prefix("capture=")
	var cases=[
		[1,.16,.235,.35,.48,.708,.797],
		[2,.115,.2,.36,.432,.65,.743],
		[3,.17,.245,.4,.525,.75,.837],
		[4,.126,.225,.373,.505,.66,.78],
		[3,.19,.41,.46,.53,.59,.63],
		[4,.118,.362,.429,.492,.54,.584],
		[5,.36,.51,.61,.69,.778,.86],
		[5,.402,.55,.69,.783,.86,.92],
		[6,.0,.26,.38,.52,.627,.74],
		[7,.0,.21,.32,.42,.55,.81],
		[8,.0,.21,.41,.5,.64,.83],
		[1,.12,.275,.532,.69,.82,.94]]
	for page in 3:
		var sheet:=Image.create(2400,1280,false,Image.FORMAT_RGB8)
		for row in 4:
			var n:=row+page*4
			var id:int=cases[n][0]
			viewer._equip(id)
			viewer._dress([2,3,0,1,3,2,0,3,3,1,2,0][n])
			viewer.kit.heavy=n in [4,5]
			for col in 6:
				viewer._seek(cases[n][col+1])
				viewer.distance=5.34 if id in [3,4,6] else (3.15 if id==5 else 4.36)
				viewer.height=1.09 if id in [3,4,6] else .88
				viewer.pitch=.13 if n!=7 else .87
				viewer.yaw=[.4,1.43,-.62,.33,1.2,.52][col] if n!=7 else -.72
				viewer._process(0.)
				viewer.cam.v_offset=0.
				await process_frame
				await RenderingServer.frame_post_draw
				var im:=root.get_texture().get_image()
				im.resize(580,356)
				im.convert(Image.FORMAT_RGB8)
				sheet.blit_rect(im,Rect2i(90,18,400,320),Vector2i(col*400,row*320))
		var file:=output.path_join("combo-%s-%d.png"%[Time.get_datetime_string_from_system().replace(":","-"),page])
		if sheet.save_png(file)!=OK:
			quit(1)
			return
		print("Saved ",file)
	quit()
