extends SceneTree
# Run in project root after Blender writes grasp.raw and loose.raw there.
func _initialize():
	for pose in ["grasp","loose","wrist"]:
		var input:=FileAccess.open("res://"+pose+".raw",FileAccess.READ)
		var count:=input.get_32()
		var triangles:=input.get_32()
		var data:=input.get_buffer(count*24).to_float32_array()
		var source:=input.get_buffer(triangles*12).to_int32_array()
		for side in ["_r","_l"]:
			if pose=="wrist" and side=="_l":continue
			var a:=[]
			a.resize(Mesh.ARRAY_MAX)
			var positions:=PackedVector3Array()
			var normals:=PackedVector3Array()
			# Thumb faces local +Z on the right and -Z on the left.
			var mirror:=-1. if side=="_r" and pose!="wrist" else 1.
			for j in range(0,data.size(),6):
				positions.append(Vector3(data[j],data[j+1],data[j+2]*mirror))
				normals.append(Vector3(data[j+3],data[j+4],data[j+5]*mirror))
			var indices:=source.duplicate()
			if mirror<0:indices.reverse()
			a[Mesh.ARRAY_VERTEX]=positions
			a[Mesh.ARRAY_NORMAL]=normals
			a[Mesh.ARRAY_INDEX]=indices
			var mesh:=ArrayMesh.new()
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
			var path:String="res://assets/models/equipment/study_"+pose+side+".res"
			if ResourceSaver.save(mesh,path,ResourceSaver.FLAG_COMPRESS)!=OK:
				quit(1)
				return
	quit()
