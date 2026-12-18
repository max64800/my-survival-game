extends RefCounted
# A single indexed finish per asset, built with the same bevels as the Shack.
var jig:=preload("res://src/art/timber_trim.gd").new()
static var paint:ShaderMaterial
const IRON=Color(.068,.073,.088)
const BRASS=Color(.62,.292,.084)
const BRONZE=Color(.245,.088,.031)
const OAK=Color(.161,.055,.023,.4)
const COAL=Color(.027,.014,.015,.4)
const HEAT=Color(1.,.16,.009,.1)
const CLOTH=Color(.31,.036,.016,.4)
const INK=Color(.018,.084,.087,.4)
const LINEN=Color(.59,.418,.225,.4)
const GEM=Color(.14,.64,.71,.1)
var used:=false

func bar(a:Vector3,b:Vector3,w:float,d:float,c:Color) -> void:
	used=true
	jig.st.set_color(c)
	jig.timber(a,b,w,d,Vector3.UP if absf((a-b).normalized().z)>.8 else Vector3.BACK)

func rail(x:float,y:float,z:float,l:float,w:float,d:float,c:Color) -> void:
	var a:=Vector3(x,y,z)
	bar(a-Vector3.RIGHT*l*.5,a+Vector3.RIGHT*l*.5,w,d,c)

func seal(p:Vector3,r:float,gem:Color) -> void:
	for s:float in [-1.,1.]:
		var corner:=p+Vector3.RIGHT*s*r
		for t:float in [-1.,1.]:
			bar(corner,p+Vector3.UP*t*r,r*.22,.029,BRASS)
	bar(p-Vector3.UP*r*.5,p+Vector3.UP*r*.5,r*.57,.034,gem)

func bench(x:float,y:float,z:float,w:float,leg:float,cloth:Color) -> void:
	rail(x,y,z,w,.131,.109,IRON)
	for sign_x:float in [-1.,1.]:
		rail(x,y+.053*sign_x,z+.05,w,.016,.022,BRONZE)
		var post:=x+leg*sign_x
		rail(post,y-.025,z-.079,.192,.175,.239,IRON)
		rail(post,y-.082,z-.079,.2,.029,.249,BRASS)
		bar(Vector3(post,y-.26,z-.092),Vector3(post-sign_x*.245,y-.023,z-.092),.103,.101,OAK)
		rail(post,y-.264,z-.093,.192,.071,.206,BRONZE)
	rail(x,y-.029,z+.064,.244,.206,.028,cloth)
	seal(Vector3(x,y-.036,z+.086),.085,BRASS if cloth==INK else BRONZE)

func facing(w:float,y:float,z:float,accent:Color) -> void:
	for side:float in [-1.,1.]:
		rail(0,y,z*side,w,.064,.05,accent)
		rail(0,y+.022,(z+.022)*side,w,.012,.014,BRASS)
		for sign_x:float in [-1.,1.]:
			rail((w*.5-.068)*sign_x,y,(z+.01)*side,.081,.075,.058,IRON)

func tools(x:float,y:float,z:float,width:float,n:int) -> void:
	rail(x,y+.04,z,width,.099,.108,OAK)
	rail(x,y+.054,z+.048,width,.038,.019,BRONZE)
	for i in n:
		var base:=Vector3(x+width*((i+.5)/n-.5),y+.076,z)
		var tip:=base+Vector3(.015*sin(i*4.),.095+.037*cos(i*3.),0)
		bar(base,tip,.028,.027,IRON)
		bar(tip,tip+Vector3.UP*.072,.045,.041,BRONZE if i%2==0 else OAK)
		bar(tip,tip+Vector3.UP*.016,.048,.044,BRASS)

func build(out:ArrayMesh,id:String) -> void:
	jig.st.begin(Mesh.PRIMITIVE_TRIANGLES)
	match id:
		"mine_prop":
			for x:float in [-.841,.841]:
				for y:float in [.215,2.184,2.789]:
					rail(x,y,0,.279,.142,.31,IRON)
					rail(x,y+.043,0,.282,.023,.315,BRONZE)
		"ceiling_panel":
			for x:float in [-.686,.686]:
				bar(Vector3(x,.046,-.964),Vector3(x,.046,.964),.091,.064,IRON)
		"ladder":
			for x:float in [-.403,.403]:
				for y:float in [.091,1.903]:
					rail(x,y,0,.109,.151,.118,IRON)
					rail(x,y+.049,0,.114,.022,.122,BRONZE)
					rail(x,y-.049,0,.114,.022,.122,BRONZE)
			for y:float in [.092,1.906]:
				rail(0,y,0,.809,.071,.071,OAK)
				rail(0,y,.035,.734,.018,.012,BRASS)
		"workbench":
			tools(.296,.919,-.324,.45,5)
			bench(0,.636,.234,1.43,.58,CLOTH)
			for s:float in [-1.,1.]:
				rail(.40*s,.794,.321,.072,.24,.102,BRONZE)
				rail(.40*s,.795,.372,.019,.23,.012,BRASS)
			# A carpenter's square lying flat against the slab.
			rail(-.36,.931,.135,.46,.023,.061,BRASS)
			bar(Vector3(-.56,.931,.16),Vector3(-.56,.931,-.165),.067,.026,IRON)
		"masonry_table":
			tools(-.491,.846,-.235,.262,3)
			bench(0,.613,.245,1.19,.49,INK)
			for j in 3:
				rail(.0,.319+j*.061,-.069,.79-j*.13,.061,.432,Color(.155,.141,.128,.4))
			rail(0,.257,-.071,.96,.08,.53,OAK)
		"carpenters_vise": bench(0,.629,.218,1.15,.478,INK)
		"armoury_bench":
			bench(-.06,.661,.283,1.51,.67,CLOTH)
			rail(.447,.848,-.206,.42,.085,.23,IRON)
			rail(.447,.911,-.206,.347,.057,.139,BRONZE)
			rail(.447,.955,-.206,.296,.051,.111,IRON)
		"gem_bench":
			bench(0,.682,.224,1.122,.45,INK)
			rail(.255,.871,.149,.304,.055,.15,BRONZE)
			for i in 3:
				var gem:=Vector3(.157+i*.098,.899,.15)
				bar(gem-Vector3(.018,.029,0),gem+Vector3(.014,.064+.042*sin(i*2.),0),.071,.064,[GEM,Color(.46,.105,.62,.1),HEAT][i])
		"rune_slab":
			rail(0,.155,.102,1.23,.13,.156,IRON)
			rail(0,.207,.178,1.16,.026,.02,BRASS)
			seal(Vector3(0,.164,.197),.107,GEM)
		"stone_saw": facing(.87,.63,.345,IRON)
		"chisel_rack":
			facing(.968,.39,.285,IRON)
			seal(Vector3(0,.385,.31),.067,BRONZE)
		"tool_rack":
			rail(0,.711,0,.99,.055,.089,IRON)
			for i in 4:
				rail(-.389+i*.117,.707,.041,.074,.033,.018,BRASS)
		"table","furn_table_long","furn_work_table":
			var top:float={"table":.9,"furn_table_long":.69,"furn_work_table":.81}[id]
			var width:float={"table":1.95,"furn_table_long":2.39,"furn_work_table":1.78}[id]
			var depth:float={"table":.486,"furn_table_long":.451,"furn_work_table":.444}[id]
			facing(width,top-.062,depth,BRONZE)
			rail(0,top-.002,0,.382,.021,depth*2.+.006,INK)
			for x:float in [-.159,.159]:
				rail(x,top+.007,0,.019,.01,depth*2.,LINEN)
		"bench": facing(1.96,.419,.209,IRON)
		"furn_bench_long": facing(2.16,.357,.188,BRONZE)
		"chair","furn_chair":
			rail(0,.444 if id=="chair" else .474,.243,.532,.065,.045,IRON)
			rail(0,1.037,-.206,.533,.078,.094,BRONZE)
			seal(Vector3(0,1.006,-.159),.066,INK)
		"bunk_bed":
			for height:float in [.23,.96]:
				rail(0,height+.038,0,1.693,.111,.786,INK)
				rail(-.603,height+.114,0,.371,.09,.716,LINEN)
				rail(.221,height+.097,0,1.207,.052,.79,CLOTH)
				for x:float in [-.327,.759]:
					rail(x,height+.122,0,.037,.023,.794,LINEN)
		"writing_desk":
			rail(0,.719,.293,1.124,.056,.04,BRONZE)
			rail(0,.707,.315,.936,.012,.014,BRASS)
		"bar_counter": facing(2.03,.974,.351,IRON)
		"shelf":
			for h:float in [.056,.596,1.144,1.734]:
				rail(0,h,.158,1.535,.053,.057,BRONZE)
		"furn_drawers","wardrobe","furn_cabinet","furn_bookcase","furn_shelf_wall":
			var box:=out.get_aabb()
			var high:=box.end.y
			var thick:=minf(.065,high*.096)
			rail(0,high-thick*.6,box.end.z-.026,box.size.x*.98,thick,.078,BRONZE)
			rail(0,high-thick*.47,box.end.z+.012,box.size.x*.96,.011,.012,BRASS)
			if id=="wardrobe":
				for x:float in [-.236,.236]:
					for d:float in [-1.,1.]:
						bar(Vector3(x,.98,.267),Vector3(x+.145*d,1.248,.267),.032,.05,BRONZE)
						bar(Vector3(x,1.516,.267),Vector3(x+.145*d,1.248,.267),.032,.05,BRONZE)
		"chest_small","chest_stone","chest_copper":
			var box:=out.get_aabb()
			if box.size.y>.33:
				var front:=box.end.z-.028
				rail(0,.081,front,box.size.x*.93,.048,.077,BRONZE)
				for x:float in [-.245,.245]:
					bar(Vector3(x,.09,front+.005),Vector3(x,.32,front+.005),.062,.062,IRON)
					rail(x,.285,front+.031,.07,.021,.021,BRASS)
		"crate_ore","crate":
			var box:=out.get_aabb()
			facing(box.size.x*.976,box.size.y-.063,box.end.z-.031,BRONZE)
	if not used: return
	if not paint:
		paint=ShaderMaterial.new()
		paint.shader=preload("res://src/art/workshop_trim.gdshader")
		paint.set_shader_parameter("brush",preload("res://assets/textures/kit/greystone_b.png"))
	jig.st.index()
	jig.st.set_material(paint)
	jig.st.commit(out)
