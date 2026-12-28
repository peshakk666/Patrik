extends Control
# Hand-drawn, live observation plate within the dialogue folio.
var scene=0
var state={}
var seconds=0.
const GOLD=Color("f1c474")
const ICE=Color("8fded6")
const PAPER=Color("eee3cb")
const DIM=Color("435477")
const NIGHT=Color("11192e")
func _init():
	custom_minimum_size=Vector2(650,139)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
func _process(dt):
	seconds+=dt
	queue_redraw()
func disk(x,y,r,col):
	draw_circle(Vector2(x,y),r,col,true,-1,true)
func bar(x,y,w,h,col):
	draw_rect(Rect2(x,y,w,h),col)
func stroke(x,y,xx,yy,col,w=1.6):
	draw_line(Vector2(x,y),Vector2(xx,yy),col,w,true)
func ring(x,y,r,col):
	draw_arc(Vector2(x,y),r,0,TAU,64,col,1.3,true)
func tree(x,y,warm):
	stroke(x,y,x,y-33,DIM,5)
	for i in 12:
		disk(x+cos(i*4.4)*14,y-37+sin(i*4.4)*11,11,Color("34695a" if warm else "51475b"))
	for i in 4:disk(x-11+i*7,y-39+sin(i*4.)*10,3,GOLD if warm else DIM)
func _draw():
	var t=seconds
	var x=size.x*.5
	bar(0,0,size.x,139,NIGHT)
	for i in 63:disk(fposmod(i*193.1,size.x),fposmod(i*23.4,72.),.6+.34*sin(t+i),PAPER)
	match scene:
		0:
			var b=state.get("bank",0)
			var lamp=not state.get("dark",false)
			bar(0,68,size.x,71,Color("18334b"))
			for dx in [-87.,62.]:
				var u=x+dx-12*b
				var h=26. if dx<0 else 41.
				for j in 35:
					var v=11+j*.9
					bar(u-v,68-j*.9,2*v,1.3,Color("425275"))
				bar(u-12,44-h,24,h,Color("55658b"))
				bar(u-2,51-h,4,7,GOLD)
				for j in 20:
					var w=13+abs(j-16)*.47
					bar(u-w+sin(t*2+j)*4,69+j*3,2*w,1.6,DIM)
			var z=x-8+b*171
			stroke(z+48,5,z,16,DIM,4)
			stroke(z,16,z,41,PAPER)
			bar(z-5,33,10,14,GOLD if lamp else DIM)
			if lamp:
				disk(z,40,17,Color("ffc26a30"))
				for j in 18:
					var w=4+3*sin(j*2.9+t)+.28*j
					bar(z-w+3*sin(j+t),71+3*j,w*2,1.9,GOLD)
			ring(x,70,62,GOLD)
			for side in [-1,1]:stroke(x+side*50,70,x+side*72,70,PAPER)
			stroke(x,54,x,88,PAPER)
		1:
			for i in 3:
				var u=80+i*241
				var color=[ICE,GOLD,Color("c089eb")][i]
				var h=48+10*i
				draw_colored_polygon(PackedVector2Array([Vector2(u-13,115),Vector2(u-23,100-h),Vector2(u,79-h),Vector2(u+12,106-h),Vector2(u+9,115)]),Color(color,.7))
				stroke(u,79-h,u-4,115,color)
			for i in 218:
				var w=state.get("tone",0)+1
				var ramp=exp(-abs(i-47.)/25.)+.5*exp(-abs(i-135.)/23.)
				var v=sin(i*.33*w-t*6)*ramp
				stroke(27+i*3,72,27+i*3,72+v*38,ICE if i<98 else GOLD)
			if state.get("heard",false):
				for j in 3:disk(x-12+12*j,122,3,PAPER)
		2:
			bar(84,91,size.x-168,8,Color("88634a"))
			for i in [139,size.x-139]:bar(i,97,11,31,DIM)
			bar(x+51,57,79,34,PAPER)
			for i in 3:stroke(x+60,65+i*8,x+108+8*sin(i),65+i*8,NIGHT,1.)
			for i in 36:
				var v=fposmod(i*17+t*81.,88)
				stroke(i*21,v,i*21-3,v+8,DIM)
			for i in 3:disk(x-90+i*18,84,5+sin(t*3+i),ICE)
		3:
			var wet=state.get("rain",false)
			for j in 6:tree(92+93*j,83,j<3 or not wet or state.get("flow",0)==1)
			bar(0,109,size.x,14,Color("b09073"))
			for j in 6:
				stroke(80+93*j,82,80+93*j,96,ICE,4)
			stroke(24,93,626,93,ICE,6)
			if wet:
				stroke(x,90,x+35,138,Color("418397"),26)
				if state.get("flow")==1:
					for j in 7:bar(x-17+j*11,101,9,29,GOLD)
			for j in 24:disk(fposmod(28*j+t*87,608)+22,93,1.4,PAPER)
		4:
			disk(520,38,25,PAPER)
			disk(512,32,25,NIGHT)
			for i in 5:
				var u=x+(i-2)*56
				var h=22+6*sin(3*t+i)
				for j in 7:
					disk(u+sin(t*3+j*.24)*j*.7,106-j*h*.2,13-j*1.65,Color("fb9c45" if i%2==0 else "67c6c8"))
				disk(u,109,6,PAPER)
				ring(u,106,20,Color(GOLD,.3))
			stroke(x-149,129,x+149,129,GOLD)
		5,6,7,8:
			var probe=int(state.get("pero"+str(scene-5),-1))
			var result=int(state.get("volba"+str(scene-5),-1))
			if scene==5:
				for i in 15:
					if result==0 and i in [8,9,10]:continue
					bar(51+i*41,11,7,118,DIM)
				if probe==1 or result==1:
					for j in 9:
						var v=Vector2(100+j*57,103+8*sin(j*2.7))
						for u in [-1,0,1]:stroke(v.x,v.y,v.x+11,v.y+5*u,ICE)
				if probe==0:ring(x+64,61,23+sin(t*3)*3,Color(GOLD,.62))
				bar(35,38,613,6,GOLD)
				disk(x,61,8,NIGHT)
				ring(x,61,8,GOLD)
				stroke(x,61,x+73,8 if result==0 else 61,ICE,6)
			elif scene==6:
				var u=x+(0. if probe==1 else sin(t)*72)
				var shadow=Color("694747") if probe==0 or result==1 else NIGHT
				disk(u,74,51,GOLD)
				disk(u-1,87,37,shadow)
				disk(u+23,54,18,shadow)
				disk(u+27,53,2,GOLD)
				for i in 3:disk(u+12+i*8,37,5,shadow)
				stroke(u+32,53,u+47,57,shadow,6)
			elif scene==7:
				if result==1 or probe==0:disk(521,93,35,Color(GOLD,.24))
				for j in 31:
					var u=62+fposmod(j*23,577)
					var v=35+floor(j/25.)*40
					if j==30 and probe>=0:
						u=521 if result==1 else 462+sin(t*2)*8
						v=90.
						ring(u,v,19,Color(GOLD,.54))
					disk(u,v,6 if j<30 else 3,ICE if j<30 else GOLD)
					disk(u,v+11,8 if j<30 else 4,ICE if j<30 else GOLD)
				for j in 23:disk(90+j*23,116+4*sin(j),2.6,GOLD)
			else:
				if probe>=0:
					for j in 3:
						var radius=fposmod(t*17+j*24,72)
						ring(x,60,radius+.1,Color(ICE,.88-radius/88))
					if result==1:disk(x+132,52,5+2*sin(t*4),GOLD)
				for j in 20:
					var u=5+j*35
					var v=98+sin(.4*j)*23
					for d in [-5,0,5]:stroke(u,v,u+d,v-12,Color(GOLD,.7+.3*sin(t+j)))
	stroke(0,138,size.x,138,DIM)
