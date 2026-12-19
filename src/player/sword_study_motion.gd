extends RefCounted
# Absolute keys in the dwarf's facing frame. Angles are unwrapped degrees.
# Rib yaw, lean, lateral weight, sink, drive / upper arm azimuth, lift /
# Wrist bend and deviation / sword azimuth, lift, edge roll / guard, hip yaw
const READY=[-3,1,0,0,0, 134,-77, 0,0, 4,0,-142, 0,-9]
const A=[-46,-4,-.028,.038,-.032, 116,-16, -5,3, 107,46,9, .88,-17]
const B=[73,23,.029,.088,.121, -44,-36, -4,-3, -58,-23,-27, -.95,33]
const C=[73,23,.029,.086,.12, -43,-46, 6,6, -69,-18,-120, -.85,29]
const D=[-35,-3,-.032,.06,.082, 100,17, -4,-2, 69,49,-211, .83,-26]
const LIFT=[-35,-3,-.032,.06,.082, 94,13, 6,1, 92,55,-31,.63,-19]
const HIGH=[-26,-9,-.068,-.018,.024, 112,44, 7,1, 3,139,-90, .55,-13]
const LOW=[42,24,.024,.129,.118, 8,-32, -4,0, 1,-19,-90, -.62,26]
# Keep wrist and edge roll fixed from the draw through the drive.
# Small changes in aim compensate for the shoulder crossing the target line.
const CHAMBER=[-15, 3, 0.008, 0.064, -0.01, 89, -18, -5, 0, -22.123, -0.532, -142, 0.37, -14.0]
const DRAW=[-62, -5, 0.028, 0.078, -0.087, 137, -6, -5, 0, -14.478, -0.848, -142, 0.94, -33.0]
const POINT=[48, 9, 0.05, 0.043, 0.254, -4, -36, -5, 0, -10.18, 11.137, -142, -0.58, 31.0]
const NAMES=["Crosscut","Rising return","Overhead","Thrust"]
const LENGTH=[.96,.80,1.26,1.14]
const RELEASE := .256 # End of the opening draw, in study phase.
const BEAT=[.51,.39,.54,.48]
# Roll through -120 degrees at the low seam. Continue to -207 for the
# rising cut, then unwind from -211 to -31 before the overhead load.
const KEYS=[
	[[0.,READY],[.052,READY],[.132,[-22,2,-.012,.019,-.018, 88,-39, 2,1, 41,33,-78,.51,-16]],
	[.256,A],[.294,[-42,-4,-.013,.044,-.021, 104,-17, -6,4, 99,47,10,.84,-6]],[.35,[-25,-1,.019,.05,.009, 60,-20, -8,5, 76,45,-4,.62,10]],
	[.405,[-5,4,.031,.058,.044, 24,-15, -8,5, 50,34,-16,.29,21]],
	[.51,[43,12,.039,.068,.096, -8,1, -4,4, -5,24,-27,-.42,30]],
	[.60,[57,15,.05,.08,.12, -21,-17,-5,0,-32,5,-37,-.75,34]],
	[.69,[64,18,.055,.091,.126, -32,-32, -5,-2, -49,-14,-44,-.9,35]],[.83,B],[1.,C]],
	[[0.,C],[.10,[72,22,.032,.083,.12,-47,-49,4,5,-82,-12,-187,-.91,20]],
	[.23,[55,17,.011,.074,.093, -34,-16, 1,-2,-70,-9,-207,-.55,-3]],
	[.39,[13,10,-.067,.088,.111, 16,-16, -4,1, -22,13,-205,.24,-19]],
	[.565,[-32,3,-.048,.082,.098, 85,4, -4,0, 52,40,-214,.8,-28]],[.72,D],[1.,LIFT]],
	[[0.,LIFT],[.20,[-31,-6,-.062,.012,.02, 106,33, 7,0, 36,111,-73,.65,-22]],
	[.327,HIGH],[.407,[-5,-3,-.014,.017,.061, 65,46, 3,0, 2,115,-90,.1,13]],
	[.54,[34,17,.041,.092,.115, 8,1, -6,0, -4,5,-90,-.57,26]],
	[.675,LOW],[.76,[39,14,.021,.10,.10, 6,-30, -2,0, 1,-16,-90,-.54,22]],
	[1.,CHAMBER]],
	[[0.0,CHAMBER],
	[0.12,[-45.63, -2.299, 0.019, 0.071, -0.061, 121.437, -10.279, -5, 0, -18.403, -0.996, -142, 0.753, -26.938]],
	[0.23,DRAW],
	[0.27,[-52.491, -2.273, 0.022, 0.076, -0.057, 128.29, -9, -5, 0, -16.751, 0.291, -142, 0.823, -22.047]],
	[0.31,[-32, 3, 0.012, 0.074, 0.003, 110, -12, -5, 0, -20.425, 2.714, -142, 0.6, -2.0]],
	[0.33,[-11.38, 6.433, 0.006, 0.074, 0.045, 95.275, -11.056, -5, 0, -22.212, 4.014, -142, 0.475, 10.175]],
	[0.35,[9, 10, 0.003, 0.074, 0.089, 76, -22, -5, 0, -21.16, 7.689, -142, 0.32, 20.0]],
	[0.375,[19.252, 13.194, 0.02, 0.08, 0.128, 48, -27, -5, 0, -19.129, 10.594, -142, 0.06, 24.362]],
	[0.401,[27, 10, 0.044, 0.06, 0.173, 24, -34, -5, 0, -16.519, 11.097, -142, -0.19, 27.0]],
	[0.44,[40.333, 10, 0.05, 0.05, 0.221, 3, -36, -5, 0, -12.27, 11.328, -142, -0.447, 29.702]],
	[0.48,POINT],
	[0.54,[47, 9, 0.05, 0.043, 0.253, -4, -36, -5, 0, -10.328, 11.129, -142, -0.56, 30.0]],
	[.71,[14,9,-.011,.073,.075, 45,-43, -4,1, -9,7,-142,.21,4]],[.955,READY],[1.,READY]]
]

# Each boot stays on its own world-space mark until it takes a step.
# Vector3 stores lateral position, depth and toe angle in degrees.
const R0=Vector3(.184,.113,27)
const L0=Vector3(-.182,-.095,-12)
const CUT=Vector3(.206,-.229,-8)
const BACK=Vector3(.17,.098,35)
const OPEN=Vector3(-.228,-.198,-5)
const CHOP=Vector3(.174,-.26,1)
const BRACE=Vector3(-.174,.052,-39)
const LUNGE=Vector3(.152,-.435,-4)
const RIGHT_STEPS=[
	[R0,.153,.455,CUT], [CUT,1.60,1.95,BACK],
	[BACK,2.28,2.496,CHOP], [CHOP,2.775,2.997,R0],
	[R0,3.20,3.435,LUNGE], [LUNGE,3.765,3.995,R0]]
const LEFT_STEPS=[[L0,1.026,1.333,OPEN],[OPEN,2.58,2.77,BRACE],[BRACE,3.56,3.76,L0]]

static func boot(mark:Vector3,steps:Array,t:float) -> Array:
	for event in steps:
		if t<=event[1]:break
		if t<event[2]:
			var u:float=(t-event[1])/(event[2]-event[1])
			mark=event[0].lerp(event[3],smoothstep(0.,1.,u))
			var lift:=pow(sin(PI*u),2.)
			var pitch:float=signf(event[0].y-event[3].y)*.31*lift*sin(2.*PI*(u-.08))
			return [mark.x,mark.y,mark.z,.066*lift,pitch]
		mark=event[3]
	return [mark.x,mark.y,mark.z,0.,0.]

static func slope(a:float,b:float) -> float:
	return 2.*a*b/(a+b) if a*b>0. else 0.

static func sample(move:int,phase:float,shield:=true) -> PackedFloat64Array:
	var pose:=upper_body(move,phase)
	# Load the supporting leg while the right boot moves. Let the hips
	# absorb the cut after contact, then settle into the original combo seam.
	if move==0 and shield:
		var weight:=smoothstep(.052,RELEASE,phase)*(1.-smoothstep(RELEASE,.455,phase))
		var settle:=smoothstep(.51,.69,phase)*(1.-smoothstep(.69,.96,phase))
		pose[2]+=-.032*weight+.014*settle
		pose[3]+=.022*weight+.021*settle
		pose[4]+=-.018*weight+.024*settle
		pose[13]+=-5.*weight+4.*settle
	var t:=float(move)+phase
	var right:=boot(R0,RIGHT_STEPS,t)
	var left:=boot(L0,LEFT_STEPS,t)
	# Slots 14..21 are two sets of (x, z, yaw, lift).
	pose.append_array(PackedFloat64Array(right.slice(0,4)))
	pose.append_array(PackedFloat64Array(left.slice(0,4)))
	# Toe pitches and the counterbalancing guard drop on the lunge.
	pose.append(right[4])
	pose.append(left[4])
	pose.append(smoothstep(3.23,3.48,t)*(1.-smoothstep(3.55,3.87,t)))
	# Keep a soft elbow through contact and ease into each reversal.
	var cut:=smoothstep(.25,.40,t)*(1.-smoothstep(.67,.94,t))
	var rise:=smoothstep(1.04,1.32,t)*(1.-smoothstep(1.56,1.82,t))
	pose.append(maxf(.93*cut,.61*rise))
	pose.append(smoothstep(.34,.55,t)*(1.-smoothstep(1.31,1.54,t)))
	# F1368: keep the elbow forward past contact so the shoulder spikes
	# clear the board. Retract in time for the low reversal.
	if move==0 and shield:
		pose[26]-=.24*smoothstep(.33,.48,t)*(1.-smoothstep(.60,.79,t))
	# Sweep the shield out of the sword lane during each drive.
	var sweep:=smoothstep(.24,.49,t)*(1.-smoothstep(1.45,1.8,t))
	var chop:=smoothstep(2.31,2.51,t)*(1.-smoothstep(2.72,2.99,t))
	var thrust:=smoothstep(3.21,3.46,t)*(1.-smoothstep(3.6,3.90,t))
	pose.append(maxf(sweep,maxf(chop,thrust)))
	# Support the low reversal with the elbow in front of the ribs.
	pose.append(smoothstep(.69,.83,t)*(1.-smoothstep(1.10,1.29,t)))
	# Proximal arm guide. Distal twist is applied to the entire closed grip.
	var seat:=smoothstep(.66,.84,t)-2.*smoothstep(.84,1.12,t)+smoothstep(1.12,1.34,t)
	var high:=smoothstep(1.655,1.76,t)-2.*smoothstep(1.76,1.98,t)+smoothstep(1.98,2.22,t)
	var load:=smoothstep(.114,.235,t)*(1.-smoothstep(.48,.80,t))
	var line:=smoothstep(.386,.515,t)*(1.-smoothstep(.53,.7,t))
	pose.append(-58.*seat+64.*high-89.*load-3.*line)
	pose.append(smoothstep(1.65,1.72,t)*(1.-smoothstep(2.,2.24,t)))
	# Drop the board to the side as the sword settles level.
	pose.append(1.-smoothstep(.06,.24,t)+smoothstep(3.68,3.955,t))
	# Correct the leading edge while retaining the elbow path.
	var bevel:=-10.*smoothstep(.19,.28,t)*(1.-smoothstep(.31,.36,t))
	bevel-=15.*smoothstep(.32,.375,t)*(1.-smoothstep(.38,.425,t))
	bevel+=6.*smoothstep(.39,.43,t)*(1.-smoothstep(.43,.466,t))
	bevel+=9.*smoothstep(.44,.485,t)*(1.-smoothstep(.49,.55,t))
	bevel+=6.*smoothstep(.545,.62,t)*(1.-smoothstep(.63,.71,t))
	bevel+=8.*smoothstep(.64,.675,t)*(1.-smoothstep(.675,.72,t))
	bevel-=10.*smoothstep(.70,.745,t)*(1.-smoothstep(.745,.80,t))
	bevel+=11.*smoothstep(1.04,1.15,t)*(1.-smoothstep(1.15,1.26,t))
	pose[11]+=bevel
	pose[29]-=bevel
	# Open the line past the cuirass before committing the point.
	var drive:=smoothstep(2.79,3.03,t)*(1.-smoothstep(3.55,3.85,t))
	var draw:=smoothstep(3.,3.23,t)*(1.-smoothstep(3.23,3.35,t))
	pose[5]-=4.*draw-3.6*smoothstep(3.36,3.44,t)*(1.-smoothstep(3.55,3.72,t))
	pose[9]+=3.7*drive+4.4*draw
	pose[2]-=.178*draw
	pose.append(draw)
	pose[29]+=38.*smoothstep(.69,.98,t)*(1.-smoothstep(1.12,1.34,t))
	return pose

static func upper_body(move:int,phase:float) -> PackedFloat64Array:
	var seq:Array=KEYS[move]
	if phase<=0.:return PackedFloat64Array(seq[0][1])
	if phase>=1.:return PackedFloat64Array(seq[-1][1])
	var i:=0
	while i<seq.size()-2 and phase>seq[i+1][0]:i+=1
	var a:Array=seq[maxi(0,i-1)]
	if i==0 and move>0:
		var prev:Array=KEYS[move-1][-2]
		a=[(prev[0]-1.)*LENGTH[move-1]/LENGTH[move],prev[1]]
	var b:Array=seq[i]
	var c:Array=seq[i+1]
	var d:Array=seq[mini(seq.size()-1,i+2)]
	if i+2==seq.size() and move<3:
		var next:Array=KEYS[move+1][1]
		d=[1.+next[0]*LENGTH[move+1]/LENGTH[move],next[1]]
	var dt:float=c[0]-b[0]
	var u:=clampf((phase-b[0])/dt,0.,1.)
	var result:=PackedFloat64Array()
	for j in READY.size():
		var sec:float=(c[1][j]-b[1][j])/dt
		var pre:=slope((b[1][j]-a[1][j])/maxf(.001,b[0]-a[0]),sec)
		var post:=slope(sec,(d[1][j]-c[1][j])/maxf(.001,d[0]-c[0]))
		result.append(lerpf(b[1][j],c[1][j],u*u*(3.-2.*u))+dt*u*(1.-u)*((1.-u)*pre-u*post))
	return result

static func recover(i:int,u:float) -> PackedFloat64Array:
	var start:=sample(i,1.)
	var end:=sample(i,0.)
	var via:=[18,5,0,.059,.046, 53,-64, 0,0, 23,15,-60,.28,0]
	if i==3:
		via=[-8,3,0,.03,0, 100,-46, -3,0, -10,2,-142,.25,-8]
	for channel in [26,27,28,29,30,31]:start[channel]=lerpf(start[channel],end[channel],smoothstep(.1,.9,u))
	for offset in [14,18]:
		var u0:=smoothstep(.01,.49,u) if offset==14 else smoothstep(.51,.99,u)
		var span:=Vector2(start[offset]-end[offset],start[offset+1]-end[offset+1]).length()
		for j in 3:start[offset+j]=lerpf(start[offset+j],end[offset+j],u0)
		start[offset+3]=minf(.06,span*.34)*sin(PI*u0)
	for k in via.size():
		start[k]=lerpf(start[k],via[k],smoothstep(0.,.54,u)) if u<=.54 else lerpf(via[k],end[k],smoothstep(.54,1.,u))
	return start
