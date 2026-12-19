extends RefCounted
## Local rig space is +Z forward. The game owns movement, hit timing and physics.
## Each tripod supports the animal for 56% of a cycle. A short overlap lets
## the weight pass from the rear legs to the front before the next foot lifts.
const TOE := [Vector3(.078,-.35,.131),Vector3(.116,-.35,-.096),Vector3(.098,-.35,-.151)]
var body: MeshInstance3D
var limbs: Array = []
var jaws: Array = []
var feelers: Array = []
var clock := 0.
var phase := 0.
var drive := 0.
var running := 0.
var last := -1.
var cycle_rate := 0.
var stride := 0.
var shell_roll := 0.0


func _init(root: Node3D) -> void:
	body=root.find_child("body",true,false) as MeshInstance3D
	for s: float in [-1.,1.]:
		var letter:="l" if s<0 else "r"
		var jaw:=root.find_child("mandible_"+letter,true,false) as Node3D
		var feeler:=root.find_child("soft_stalk_"+letter,true,false) as Node3D
		jaws.append([jaw,jaw.transform,s])
		feelers.append([feeler,feeler.transform,s])
		for j in 3:
			var key:=letter+str(j)
			var leg:=root.find_child("leg_"+key,true,false) as Node3D
			var shin:=leg.find_child("shin_"+key,true,false) as Node3D
			var toe:Vector3=TOE[j]*Vector3(s,1.,1.)
			var foot:=leg.position+shin.position+toe
			var offset:=fposmod((.5 if s<0 else 0.)+.5*j+.038*j,1.)
			limbs.append([leg,shin,leg.position,shin.position,toe,foot,s,j,offset])


func advance(time: float, speed: float, size: float) -> void:
	var dt:=clampf(time-last,0.,.12)
	clock=time
	var pace:=absf(speed)/maxf(.5,size*.88)
	var amount:=smoothstep(.02,.9,pace)
	var blend:=1. if last<0. or time<last else 1.-exp(-dt*18.)
	drive=lerpf(drive,amount,blend)
	running=lerpf(running,smoothstep(2.,6.,pace),blend)
	cycle_rate=clampf(1.68+.78*pace,1.68,6.85)
	stride=clampf(.56*pace/cycle_rate,.14,.46)*drive
	phase=fposmod(phase+cycle_rate*drive*dt,1.)
	last=time


# Two-bone solve. The pole follows the natural outward bend of the knee.
func plant(row: Array, hip: Vector3, target: Vector3) -> void:
	var upper: Node3D=row[0]
	var shin: Node3D=row[1]
	var thigh: Vector3=row[3]
	var toe: Vector3=row[4]
	var ray:=target-hip
	var a:=thigh.length()
	var b:=toe.length()
	var d:=clampf(ray.length(),absf(a-b)+.002,a+b-.001)
	var axis:=ray.normalized()
	var proj:=(d*d+a*a-b*b)/(2.*d)
	var pole:=(thigh-axis*thigh.dot(axis)).normalized()
	var knee:=axis*proj+pole*sqrt(maxf(0.,a*a-proj*proj))
	var rotation:=Basis(Quaternion(thigh.normalized(),knee.normalized()))
	upper.transform=Transform3D(rotation,hip)
	shin.basis=rotation.transposed()*Basis(Quaternion(toe.normalized(),(axis*d-knee).normalized()))


# One quick snap, a short hold with the tips touching, then a slower release.
static func click_weight(t:float) -> float:
	return smoothstep(0.,.077,t)*(1.-smoothstep(.126,.296,t))


func sway_shell(angle: float) -> void:
	if is_equal_approx(angle, shell_roll):
		return
	var pivot := Vector3(0, 0.52, 0)
	var tilt := Basis(Vector3.BACK, angle - shell_roll)
	var shift := Transform3D(tilt, pivot - tilt * pivot)
	body.transform = shift * body.transform
	for part in jaws + feelers:
		var node: Node3D = part[0]
		node.transform = shift * node.transform
	shell_roll = angle


func pose(tell:float,bite:float,hurt:float,charging:bool,stagger:=0.) -> void:
	if not is_zero_approx(shell_roll):
		return  # Hold the planted stance while the shell sways.
	var t:=clock
	var wind:=smoothstep(0.,.84,tell)
	var clamp_jaw:=smoothstep(.4,1.,bite)
	var recoil:=sin(bite*PI)
	var ready:=wind
	if charging:
		ready=smoothstep(0.,.15,tell)*(1.-smoothstep(.38,.54,tell))
		wind=ready
		clamp_jaw=0.
	else:
		# Begin closing before contact so the tips meet on the damage frame.
		var release:=smoothstep(.86,1.,tell)
		wind*=1.-release
		ready=wind
		clamp_jaw=maxf(clamp_jaw,release)
	var wave:=phase*TAU
	var breath:=sin(t*2.65)+.29*sin(t*5.3-.8)
	var tremor:=ready*sin(t*49.)
	var impact:=hurt*hurt
	var pitch:=.021*breath+.052*drive*cos(2.*wave)+.13*ready-.084*clamp_jaw-.18*impact
	var roll:=.062*drive*sin(wave)+.013*sin(t*1.8)+.13*hurt*sin(6.*hurt)+.22*stagger*sin(t*4.)
	var yaw:=.043*(1.-drive)*sin(t*1.45)+.033*drive*cos(wave)-.14*impact
	var move:=Vector3(.025*drive*sin(wave),.013*breath+.024*drive*sin(wave*2.)-.046*ready+.025*impact-.075*stagger,
		-.078*ready+.115*clamp_jaw+.034*recoil-.086*impact+.007*tremor)
	var pivot:=Vector3(0,.52,0)
	var rot:=Basis.from_euler(Vector3(pitch,yaw,roll))
	var frame:=Transform3D(rot,move+pivot-rot*pivot)
	body.transform = frame
	# Keep both tips level at contact. Suppress idle clicks during combat.
	var beat:=fposmod(t,3.5)
	var clicks:=click_weight(beat-.48)+click_weight(beat-.84)
	var idle:=1.-clampf(maxf(maxf(wind,clamp_jaw),maxf(hurt,stagger)),0.,1.)
	if charging: idle=0.
	var spread:=.074+.037*sin(t*3.2)+.21*smoothstep(.18,.46,beat)*(1.-smoothstep(1.11,1.37,beat))*idle
	var contact:=maxf(clamp_jaw,clicks*idle)
	var flare:=lerpf(spread+.64*wind+.34*hurt+.25*stagger,-.19,contact)
	for j in jaws:
		var node: Node3D=j[0]
		var s:float=j[2]
		node.transform=frame*j[1]*Transform3D(Basis.from_euler(Vector3(.058*sin(4.*t+s)*(1.-contact)+.105*ready,s*(flare+.033*tremor),s*.11*wind)),Vector3.ZERO)
	for f in feelers:
		var antenna:Node3D=f[0]
		var s:float=f[2]
		var flick:=pow(maxf(0.,sin(t*3.8+s*1.1)),9.)
		var lift:=.13*sin(t*3.1+s)+.2*flick+.32*drive+.32*wind-.48*impact
		antenna.transform=frame*f[1]*Transform3D(Basis.from_euler(Vector3(-lift,s*(.18*cos(t*2.6+s)+.16*drive),s*.12*sin(t*5.+s))),Vector3.ZERO)
	for row in limbs:
		var foot:Vector3=row[5]
		var side:float=row[6]
		var index:int=row[7]
		var u:=fposmod(phase+float(row[8]),1.)
		var swing:=clampf((u-.56)/.44,0.,1.)
		var arch:=sin(PI*swing)
		var z:=.5-u/.56 if u<.56 else smoothstep(0.,1.,swing)-.5
		foot.z+=stride*z
		foot.y+=arch*arch*(.112+.076*running)*drive
		foot.x+=side*(arch*.035*drive+.039*ready+.055*stagger)
		foot.z+=float(1-index)*(.097*ready+.044*clamp_jaw)
		if index==0:
			var paw:=maxf(0.,sin(19.*t+side*1.57))*ready
			foot.y+=.064*paw+.073*recoil
			foot.z-=.056*paw
		foot.y+=impact*(.09+.057*side)
		plant(row,frame*row[2],foot)


# The standalone inspection stage has no physics world. Relax the limbs
# after impact here; the game hands the same joints to its corpse rigidbody.
func collapse(elapsed:float) -> void:
	var fall:=smoothstep(.08,.63,elapsed)
	var kick:=sin(elapsed*29.)*exp(-elapsed*3.)
	for row in limbs:
		var upper:Node3D=row[0]
		var shin:Node3D=row[1]
		var s:float=row[6]
		upper.rotation.z+=s*(fall*.79+kick*.41)
		shin.rotation.z-=s*(fall*.78+kick*.42)
	for j in jaws:
		var node:Node3D=j[0]
		node.rotation.y+=float(j[2])*.41*fall
