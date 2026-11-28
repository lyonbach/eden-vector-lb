class_name FlightObstacles
extends RefCounted

# One geometry snapshot per physics step, shared by projectiles and loose bodies.
# Terrain samples use the same 12-unit grid as ExpeditionArt's visible rock face.
const STEP=12.0
const LEFT=-240.0
var rocks:Array[Dictionary]=[]
var floor_line=PackedVector2Array()
var ceiling_line=PackedVector2Array()
var terrain_motion=Vector2.ZERO
var terrain_step=STEP
var terrain_left=LEFT
var channel_cache:Dictionary={}

func refresh(world,dt:float=0.0)->void:
 rocks.clear();floor_line.clear();ceiling_line.clear();channel_cache.clear();terrain_motion=Vector2.ZERO
 for h in world.hazards:
  if h.get("kind")!="gate" or h.life<=0:continue
  for side in [-1,1]:
   var polygon=RockPassage.face(h,world.bounds(),side)
   var box=Rect2(polygon[0],Vector2.ZERO)
   for p in polygon:box=box.expand(p)
   var closed=polygon.duplicate();closed.append(closed[0])
   rocks.append({"closed":closed,"polygon":polygon,"box":box,"side":side,"motion":Vector2(h.get("v",Vector2.ZERO))*dt})
 if not ExpeditionLog.active(world.run) or world.run.exploration.activity.type not in ["surface","cave"]:return
 var profile=ExpeditionBiomes.for_world(world);var rect=ViewportLayout.flight_rect(world.get_viewport())
 var travel=ExpeditionFlight.terrain_travel(world,profile);var legacy=not world.run.exploration.activity.has("min_duration")
 terrain_motion=Vector2(-(150.0 if legacy else float(profile.speed))*dt,0) if world.salvage_left<0 else Vector2.ZERO
 terrain_step=world.bounds().x/ceili(world.bounds().x/STEP)
 terrain_left=-ceili(240/terrain_step)*terrain_step
 for i in range(ceili((world.bounds().x-terrain_left+240)/terrain_step)+1):
  var x=terrain_left+i*terrain_step
  if profile.cave:
   var gap=ExpeditionFlight.corridor_at(profile,rect,x+travel,legacy)
   ceiling_line.append(Vector2(x,gap.x));floor_line.append(Vector2(x,gap.y))
  else:floor_line.append(Vector2(x,ExpeditionFlight.floor_at(profile,rect,x+travel,legacy)))

static func edge_hit(a:Vector2,b:Vector2,c:Vector2,d:Vector2,radius:float)->float:
 if maxf(a.x,b.x)+radius<minf(c.x,d.x) or minf(a.x,b.x)-radius>maxf(c.x,d.x) or maxf(a.y,b.y)+radius<minf(c.y,d.y) or minf(a.y,b.y)-radius>maxf(c.y,d.y):return INF
 if Geometry2D.get_closest_point_to_segment(a,c,d).distance_squared_to(a)<=radius*radius:return 0.0
 var delta=b-a;var length=delta.length_squared()
 if length<.000001:return INF
 var first=INF;var normal=(d-c).orthogonal().normalized()*radius
 for offset in ([Vector2.ZERO] if radius<=0 else [normal,-normal]):
  var point=Geometry2D.segment_intersects_segment(a,b,c+offset,d+offset)
  if point!=null:first=minf(first,clampf((Vector2(point)-a).dot(delta)/length,0,1))
 if radius>0:
  for p in [c,d]:
   var t=Geometry2D.segment_intersects_circle(a,b,p,radius)
   if t>=0 and t<=1:first=minf(first,t)
 return first

func trace(from:Vector2,to:Vector2,radius:float=0.0)->Dictionary:
 if rocks.is_empty() and floor_line.is_empty():return {}
 var first=INF;var normal=Vector2.ZERO
 for rock in rocks:
  var a=from+rock.motion
  if not rock.box.grow(radius+.1).intersects(Rect2(a,Vector2.ZERO).expand(to).grow(.1),true):continue
  var polygon:PackedVector2Array=rock.polygon
  if rock.box.has_point(a) and Geometry2D.is_point_in_polygon(a,polygon):first=0.0;normal=(a-rock.box.get_center()).normalized();break
  for i in polygon.size():
   var c=polygon[i];var d=polygon[(i+1)%polygon.size()];var t=edge_hit(a,to,c,d,radius)
   if t<first:first=t;normal=(d-c).orthogonal().normalized()
 for ceiling in [false,true]:
  var line=ceiling_line if ceiling else floor_line
  if line.is_empty():continue
  var a=from+terrain_motion
  if a.x>=line[0].x and a.x<=line[-1].x:
   var edge_y=height_at(line,a.x)
   if (a.y<=edge_y if ceiling else a.y>=edge_y):first=0.0;normal=Vector2.DOWN if ceiling else Vector2.UP
  var start=clampi(floori((minf(a.x,to.x)-radius-terrain_left)/terrain_step),0,line.size()-2)
  var end=clampi(ceili((maxf(a.x,to.x)+radius-terrain_left)/terrain_step),0,line.size()-2)
  for i in range(start,end+1):
   var t=edge_hit(a,to,line[i],line[i+1],radius)
   if t<first:first=t;normal=(line[i+1]-line[i]).orthogonal().normalized()
 if first==INF:return {}
 return {"t":first,"point":from.lerp(to,first),"normal":normal}

func height_at(line:PackedVector2Array,x:float)->float:
 var i=clampi(floori((x-terrain_left)/terrain_step),0,line.size()-2)
 return lerpf(line[i].y,line[i+1].y,clampf((x-line[i].x)/terrain_step,0,1))

static func span(line:PackedVector2Array,left:float,right:float)->Vector2:
 var lo=INF;var hi=-INF
 for i in line.size()-1:
  var a=line[i];var b=line[i+1]
  if maxf(a.x,b.x)<left or minf(a.x,b.x)>right:continue
  if is_equal_approx(a.x,b.x):lo=minf(lo,minf(a.y,b.y));hi=maxf(hi,maxf(a.y,b.y));continue
  var y0=lerpf(a.y,b.y,clampf((left-a.x)/(b.x-a.x),0,1))
  var y1=lerpf(a.y,b.y,clampf((right-a.x)/(b.x-a.x),0,1))
  lo=minf(lo,minf(y0,y1));hi=maxf(hi,maxf(y0,y1))
 return Vector2(lo,hi)

func terrain_span(line:PackedVector2Array,left:float,right:float)->Vector2:
 if right<line[0].x or left>line[-1].x:return Vector2(INF,-INF)
 var i=clampi(floori((left-terrain_left)/terrain_step),0,line.size()-2)
 var j=clampi(ceili((right-terrain_left)/terrain_step),i+1,line.size()-1)
 return span(line.slice(i,j+1),left,right)

func channel(x:float,radius:float)->Vector2:
 # Nearby ore often shares a lane. Cache a conservative eight-unit cell, with
 # enough extra clearance to cover every center/radius assigned to that cell.
 var key=Vector2i(roundi(x/8.0),ceili(radius/4.0))
 if not channel_cache.has(key):channel_cache[key]=exact_channel(key.x*8.0,key.y*4.0+4.0)
 return channel_cache[key]

func exact_channel(x:float,radius:float)->Vector2:
 var low=-INF;var high=INF
 for rock in rocks:
  if x+radius<rock.box.position.x or x-radius>rock.box.end.x:continue
  var limits=span(rock.closed,x-radius,x+radius)
  if rock.side<0:low=maxf(low,limits.y+radius+1)
  else:high=minf(high,limits.x-radius-1)
 if not floor_line.is_empty():high=minf(high,terrain_span(floor_line,x-radius,x+radius).x-radius-1)
 if not ceiling_line.is_empty():low=maxf(low,terrain_span(ceiling_line,x-radius,x+radius).y+radius+1)
 return Vector2(low,high)

func steer_ship(from: Vector2, wanted: Vector2, radius: float, dt: float) -> Vector2:
 var climb := 240.0 * dt
 if rocks.is_empty():
  return Vector2(wanted.x, move_toward(from.y, wanted.y, climb))
 var drift: Vector2 = rocks[0].motion
 var limits := exact_channel(wanted.x, radius)
 var lead := clampf((wanted.x - from.x - drift.x) * 1.2 / maxf(dt, .001), -145.0, 145.0)
 var ahead := exact_channel(wanted.x + lead, radius)
 var room := Vector2(maxf(limits.x, ahead.x), minf(limits.y, ahead.y))
 var target_y := clampf(wanted.y, room.x, room.y) if room.x <= room.y else wanted.y
 var y := move_toward(from.y, target_y, climb)
 if y >= limits.x and y <= limits.y:
  return Vector2(wanted.x, y)
 # Stay on the same side of a blocked opening and slide with the rocks.
 var held_x := from.x + drift.x
 var held := exact_channel(held_x, radius)
 if held.x > held.y:
  return from + drift
 return Vector2(held_x, clampf(y, held.x, held.y))

func fit(at:Vector2,radius:float)->Vector2:
 if rocks.is_empty() and floor_line.is_empty():return at
 var limits=channel(at.x,radius)
 if limits.x<=limits.y:return Vector2(at.x,clampf(at.y,limits.x,limits.y))
 # Oversize bodies wait on the nearest free side instead of crossing the rock.
 var nearest=Vector2.INF;var distance=INF
 for rock in rocks:
  for x in [rock.box.position.x-radius-2,rock.box.end.x+radius+2]:
   var gap=channel(x,radius)
   if gap.x>gap.y:continue
   var candidate=Vector2(x,clampf(at.y,gap.x,gap.y))
   if candidate.distance_squared_to(at)<distance:nearest=candidate;distance=candidate.distance_squared_to(at)
 return nearest if nearest.is_finite() else at
