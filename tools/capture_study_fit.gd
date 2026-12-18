extends SceneTree
## Spear clearance, axe return, shovel leverage and rear armor views.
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
		[2,.0,.115,.2,.36,.59,.743],
		[1,.145,.218,.275,.446,.524,.585],
		[4,.135,.2,.323,.417,.47,.77],
		[8,0.,.15,.41,.565,.76,.831],
		[8,0.,.15,.41,.565,.76,.831],
		[4,.135,.2,.323,.417,.47,.77],
		[3,.16,.245,.525,.63,.74,.813]]
	for page in 2:
		var sheet:=Image.create(2400,1280,false,Image.FORMAT_RGB8)
		for row in 4:
			var n:=row+page*4
			var id:int=cases[n][0]
			viewer._equip(id)
			viewer._dress([3,3,3,3,0,3,2,3][n])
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
				var center=Vector3(0,.74,-.42)
				var yaw=.5
				var dist=4.3
				if n==0:
					yaw=1.57
					dist=2.8
					center=f.chest.origin+Vector3(0,-.12,-.15)
				if n in [1,2,6,7]:
					center=viewer.actor.transform*f.chest.origin
					dist=1.9
					yaw=PI if n==1 else PI+f.chest.basis.get_euler().y+atan2(viewer.actor.basis.z.x,viewer.actor.basis.z.z)
				if n==3:dist=5.2
				if n==4:yaw=1.45
				if n==5:
					yaw=-.81
					dist=2.55
					center=f.chest.origin+Vector3(0,-.15,-.35)
				viewer.cam.position=center+Vector3(sin(yaw),.15 if n in [0,4,5] else .04,-cos(yaw))*dist
				viewer.cam.look_at(center)
				viewer.cam.v_offset=0.
				await process_frame
				await RenderingServer.frame_post_draw
				var im:=root.get_texture().get_image()
				im.resize(580,356)
				im.convert(Image.FORMAT_RGB8)
				sheet.blit_rect(im,Rect2i(90,18,400,320),Vector2i(col*400,row*320))
		var file:=output.path_join("edgefit-%s-%d.png"%[Time.get_datetime_string_from_system().replace(":","-"),page])
		if sheet.save_png(file)!=OK:
			quit(1)
			return
		print("Saved ",file)
	quit()
