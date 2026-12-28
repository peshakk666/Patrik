extends Node3D
const ID="trosky.svedek.01"
var head
var mantle
var hand
var t=0.
var speaking=false

var fire
var is_martin=false
func setup(f,martin=false):
	is_martin=martin
	name="Martin" if martin else "Jan"
	var cloth=ShaderMaterial.new()
	cloth.shader=preload("res://echo/cloth.gdshader")
	var st=f.surface()
	var prev=[]
	for row_i in 6:
		var row=[]
		for i in 48:
			var a=i*TAU/48
			var h=[.025,.069,.11,.84,1.42,1.62][row_i]
			var r=([.47,.47,.47,.335,.37,.16][row_i]+.038*cos(11*a)*(.98-h*.45))
			row.append(Vector3(r*sin(a),h+r*.05*sin(a*5),r*.78*cos(a)+.045))
		if row_i:
			for i in 48:
				var tint=Color(.026,.143,.214) if martin else Color(.231,.094,.045)
				if i>=21 and i<=28:tint=Color(.258,.061,.16) if martin else Color(.19,.21,.066)
				if row_i==2 or i in [21,28]:tint=Color(.75,.453,.127)
				f.tri(st,prev[i-1],prev[i],row[i],tint)
				f.tri(st,prev[i-1],row[i],row[i-1],tint)
		prev=row
	mantle=f.finish(self,st,cloth)
	var dark=f.mat("175168" if martin else "684128")
	var gold=f.mat("fbc977",.49)
	var skin=f.mat("de9876" if martin else "e5a078",.065)
	var hair=f.mat("df4381" if martin else "513426",.09)
	var beard=f.mat("908280" if martin else "4d372d")
	var sash=f.mat("c44378" if martin else "984529")
	head=f.group(self,Vector3(0,1.63,0))
	f.ball(head,Vector3(0,.026,-.058),Vector3(.426,.51,.435),skin)
	f.ball(head,Vector3(0,.081,.013),Vector3(.477,.43,.446) if martin else Vector3(.431,.37,.391),hair)
	f.ball(head,Vector3(0,-.116,-.127),Vector3(.366,.258 if martin else .369,.351),beard)
	f.ball(head,Vector3(0,-.008,-.287),Vector3(.073,.089,.057),skin)
	f.ball(head,Vector3(0,-.071,-.293),Vector3(.098,.027,.02),sash)
	for sign_ in [-1,1]:
		var x=sign_*.088
		f.ball(head,Vector3(x,.047,-.261),Vector3(.031,.029,.026),f.mat("241a18"))
		f.ball(head,Vector3(x,.09,-.25),Vector3(.118,.032,.029),beard).rotation.z=sign_*.09
		f.stem(self,Vector3(.31*sign_,1.41,0),Vector3(.395*sign_,.94,-.11),.123,dark)
		f.stem(self,Vector3(.26*sign_,1.48,-.124),Vector3(0,1.27,-.264),.012,gold)
		if martin:
			for i in 5:
				var pos=Vector3(sign_*.125,.22,.11-i*.058)
				for k in 6:
					var to=Vector3(sign_*(.245+.037*sin(i+k*1.9)+.022*k),.162-k*(.103+i*.009),pos.z-.033*k+.04*cos(i+k))
					f.stem(head,pos,to,.061-.006*k,hair if i%2 else sash)
					pos=to
		else:
			f.ball(head,Vector3(sign_*.058,-.042,-.303),Vector3(.153,.065,.044),beard).rotation.z=-sign_*.3
	f.ring(self,Vector3.UP*1.41,.295,.073,sash if martin else dark).rotation.x=.29
	f.ring(self,Vector3.UP*.89,.331,.056,sash).scale.z=.8
	var side=-1. if martin else 1.
	hand=f.group(self,Vector3(.402*side,.96,-.08))
	f.stem(hand,Vector3.ZERO,Vector3(.014,.15,-.28),.083,dark)
	f.ball(hand,Vector3(.014,.165,-.32),Vector3(.174,.131,.171),skin)
	f.stem(self,Vector3(-.395*side,.94,-.11),Vector3(-.53*side,.95,-.314),.088,dark)
	f.ball(self,Vector3(-.53*side,.95,-.34),Vector3.ONE*.138,skin)
	if martin:
		for a in [-1,1]:
			var x=.015 if a==-1 else 1.33
			var start=Vector3(x,.12 if a==-1 else -.01,-.32)
			var tip=start+Vector3(a*.19,.22,-.41)
			f.stem(hand,start,tip,.021,f.mat("b97c42"))
			f.ball(hand,tip,Vector3.ONE*.064,gold)
			f.stem(head,Vector3(.057*a,.136,-.255),Vector3(0,.208,-.218),.009,dark)
		f.stem(head,Vector3(-.057,.136,-.255),Vector3(.057,.136,-.255),.009,dark)
	else:
		fire=f.group(hand,Vector3(.014,.232,-.326))
		f.light(fire,Vector3.UP*.11,"ff992f",1.17,1.49)
		for i in 5:
			var a=TAU*i/5.
			f.ball(fire,Vector3(.039*cos(a),.101,.039*sin(a)),Vector3(.087,.19+.061*cos(a),.082),f.mat("ff8b24",2.5)).rotation.z=cos(a)*.37
		f.ball(fire,Vector3(0,.075,0),Vector3(.112,.166,.119),f.mat("ffda66",3.))
		f.solid(self,Vector3.UP*.94,Vector3(.74,1.88,.74),0,true)
	var sun=Vector3(0,1.255,-.322)
	f.ring(self,sun,.075,.012,gold).rotation.x=PI*.5
	f.ball(self,sun,Vector3(.122,.122,.042),gold)
	for i in 13:
		var v=Vector3.UP.rotated(Vector3.BACK,TAU*i/13.)
		f.stem(self,sun+v*.083,sun+v*.12,.008,gold)
	for i in 3:
		f.box(self,Vector3(0,.95-i*.147,-.32),Vector3(.047,.047,.015),gold).rotation.z=.785

func pose(direction,_speed,state,dt):
	speaking=state=="TALKING"
	tick(dt,position+direction)

func tick(dt,target):
	t+=dt
	if fire:fire.scale.y=1.+.17*sin(t*12.)+.11*sin(t*23.)
	var d=target-position
	if d.length()<12.:
		rotation.y=lerp_angle(rotation.y,atan2(-d.x,-d.z),1.-exp(-dt*1.6))
	head.rotation.x=lerpf(head.rotation.x,(-.27 if d.length()>7 else -.06)+(.08*sin(t*4.) if speaking else 0.),minf(1,dt*2))
	head.rotation.y=.061*sin(t*1.4)
	head.position.y=1.63+.009*sin(t*1.73)
	mantle.scale.y=1.+.006*sin(t*1.73)
	hand.rotation.x=lerpf(hand.rotation.x,.54+sin(t*3.)*.2 if speaking else 0.,minf(1,dt*3))
