extends SceneTree
## Run with --script res://tools/capture_weapon_study.gd in a graphical session.
## Four armor rows for the sword, then four implements on each remaining page.
func _initialize() -> void:
	call_deferred("_review")

func _review() -> void:
	var viewer=load("res://src/debug/sword_study.tscn").instantiate()
	root.add_child(viewer)
	viewer.set_process(false)
	for child in viewer.get_children():
		if child is CanvasLayer:child.visible=false
	var output:="user://"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("capture="):output=arg.trim_prefix("capture=")
	for page in 3:
		var sheet:=Image.create(2000,1280,false,Image.FORMAT_RGB8)
		for row in 4:
			var id:=0 if page==0 else 1+row+4*(page-1)
			viewer._equip(id)
			viewer._dress(row if not id else [2,3,0,1][row])
			var hit:float=viewer.kit.HIT[id]
			for col in 5:
				viewer.index=[0,0,1,2,3][col] if not id else 0
				var t:float=[0.,.92,.38,.36,.23][col] if not id else [.0,hit*.71,hit,hit+.05,.81][col]
				viewer._seek(t)
				viewer.distance=3.55 if not id else (5.04 if id in [3,4] else 4.33)
				viewer.height=1.17 if id in [3,4] else .84
				viewer.pitch=.11
				viewer.yaw=[1.57,-.22,2.93,.72,1.05][col] if not id else [.42,1.54,.62,1.59,-.86][col]
				viewer._process(0.)
				viewer.cam.v_offset=0.
				await process_frame
				await RenderingServer.frame_post_draw
				var im:=root.get_texture().get_image()
				im.resize(580,356)
				im.convert(Image.FORMAT_RGB8)
				sheet.blit_rect(im,Rect2i(90,18,400,320),Vector2i(col*400,row*320))
		var file:=output.path_join("study-%s-%d.png"%[Time.get_datetime_string_from_system().replace(":","-"),page])
		if sheet.save_png(file)!=OK:
			quit(1)
			return
		print("Saved ",file)
	quit()
