extends SceneTree
const N := 1024
const S := 16.
func _initialize():
	var mk := CaveMaker.new(42)
	var img := Image.create(N,N,false,Image.FORMAT_RGBA8)
	var count := 0
	for i in mk.trail.size():
		var p: Vector3 = mk.trail[i]
		if p.distance_to(mk.rooms[0].center)>32.5 or p.y > -36.: continue
		var d := Vector2(mk.trail_along[i].x,mk.trail_along[i].z).normalized()
		if d.length_squared()<.8:continue
		var c := Vector2(p.x-mk.rooms[0].center.x,p.z-mk.rooms[0].center.z)*S + Vector2.ONE*N*.5
		count += 1
		for y in range(maxi(0,int(c.y)-34),mini(N,int(c.y)+35)):
			for x in range(maxi(0,int(c.x)-34),mini(N,int(c.x)+35)):
				var q := (Vector2(x+.5,y+.5)-c)/S
				var across := absf(q.dot(d.orthogonal()))
				var along := absf(q.dot(d))
				var fade := 1.-smoothstep(.76,1.41,along)
				if across>1.52 or fade<=0:continue
				var course := Vector2(x,y).dot(d)/S
				var skew := .039*sin(course*1.31)+.018*sin(course*2.65)
				var ruts := 1.-smoothstep(.027,.159,absf(across-.53-skew))
				var edge := smoothstep(.78,.94,across)*(1.-smoothstep(1.1,1.33,across))
				var joint := smoothstep(.012,.065,absf(fposmod(course+.087*sin(course*2.1),.86)-.43))
				var dust := 1.-smoothstep(.53,1.26,across)
				var prev := img.get_pixel(x,y)
				img.set_pixel(x,y,Color(maxf(prev.r,ruts*fade),maxf(prev.g,edge*joint*fade),maxf(prev.b,dust*fade),maxf(prev.a,edge*fade)))
	print("Mapped road samples ",count)
	img.generate_mipmaps()
	quit(ResourceSaver.save(ImageTexture.create_from_image(img),"res://assets/models/ember/trail.res",ResourceSaver.FLAG_COMPRESS))
