extends CharacterBody3D
var mouse = Vector2(0,0)
var oldmouse = Vector2(400,0)

const MOUSE_SENSITIVITY = 0.15
const MOVEMENT_SPEED = 2.5
var movelist = []

var diffmouse = Vector2(0,0)
var playervector = Vector2(0,0)#x = x, y = z
var dashcount = 0
const DASHCOOLDOWN = 10
const DASHFRAMES = 30
var dashdur = 0


var quit = false

var jump = false
const JUMP_MAGNITUDE =1.7
const JUMPFORCE = 2.3
const JUMPFRAMES = 12
var jumplist = JUMPFORCE
var jump_state = 0
var jumpcount = JUMPFRAMES

const ARMLENGTH = 8
var armdistance = ARMLENGTH
var grabbingsomething = false
var grabreturn = false
const GRABCOOLDOWN = 1
var cangrab = true

var grabbed_object = null










func arm_area_entered(enemy: Area3D) -> void:
	if armdistance < ARMLENGTH and grabbingsomething == false:
		grabbingsomething = true
		enemy.get_parent().state = "grabbed"
		grabbed_object = enemy.get_parent()


func _physics_process(_delta: float) -> void:
	# Add the gravity.
	diffmouse = abs(oldmouse - mouse)
	mouse = get_viewport().get_mouse_position()
	if quit == false:
		Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)

	#camera movement
	#locks mouse in place
	if oldmouse.y > mouse.y:
		$Node3D.rotation.x += PI/(80/(diffmouse.y*MOUSE_SENSITIVITY))
	if oldmouse.x > mouse.x:
		self.rotation.y += PI/(80/(diffmouse.x*MOUSE_SENSITIVITY))
	if oldmouse.x < mouse.x:
		self.rotation.y -= PI/(80/(diffmouse.x*MOUSE_SENSITIVITY))
	if oldmouse.y < mouse.y:
		$Node3D.rotation.x -= PI/(80/(diffmouse.y*MOUSE_SENSITIVITY))
	if $Node3D.rotation.x >= PI*0.30:
		$Node3D.rotation.x = PI*0.30
	if $Node3D.rotation.x <= -PI*0.25:
		$Node3D.rotation.x = -PI*0.25
	if quit == false:
		oldmouse = Vector2(400,400)
	if quit == false:
		Input.warp_mouse(oldmouse)
	move_and_slide()
	if Input.is_action_pressed("pause"):
		quit = true
		
	#movement horizontal
	playervector = Vector2(0,0)
	if dashdur == 0:
		movelist = []
		print(movelist)
		
		if Input.is_action_pressed("forward"):
			movelist.append(0)
		elif Input.is_action_pressed("down"):
			movelist.append(PI)
		if Input.is_action_pressed("right"):
			movelist.append(3*PI/2)
			if movelist[0] == 0:
				movelist[0] = 2*PI
		elif Input.is_action_pressed("left"):
			movelist.append( PI/2)
	elif movelist == []:
		movelist.append(PI)
	if len(movelist) > 0:
		if len(movelist) ==2:
			movelist[0] = (movelist[0] + movelist[1])/2
			movelist.pop_back()
		playervector.y -= cos(self.rotation.y + movelist[0])/MOVEMENT_SPEED
		playervector.x -= sin(self.rotation.y + movelist[0])/MOVEMENT_SPEED
			
	''' USE THE ROTATION, JUST AVERAGE THE ROTATION THEN CONVERT IT TO RADIANS
				OPTIMIZED MOVEMENT FUCK YEAH
	playervector = Vector2(0,0)
	if Input.is_action_pressed("forward"):
		playervector.y -= cos(self.rotation.y)/MOVEMENT_SPEED 
		playervector.x -= sin(self.rotation.y)/MOVEMENT_SPEED 
	if Input.is_action_pressed("down"):
		playervector.y += cos(self.rotation.y)/MOVEMENT_SPEED 
		playervector.x += sin(self.rotation.y)/MOVEMENT_SPEED 
	if Input.is_action_pressed("right"):
		playervector.y += cos(self.rotation.y + PI/2)/MOVEMENT_SPEED
		playervector.x += sin(self.rotation.y + PI/2)/MOVEMENT_SPEED
	if Input.is_action_pressed("left"):
		playervector.y += cos(self.rotation.y - PI/2)/MOVEMENT_SPEED
		playervector.x += sin(self.rotation.y - PI/2)/MOVEMENT_SPEED
	'''
	
	#DASH#####################
	if Input.is_action_pressed("dash") and dashcount == 0 and dashdur == 0:
		dashdur = DASHFRAMES
		jump_state = 1
	if dashdur > 0:
		dashdur -= 1
		playervector.y *= dashdur * 0.2
		playervector.x *= dashdur * 0.2
	if dashdur == 1:
		dashcount = DASHCOOLDOWN
	if dashcount > 0:
		dashcount -= 1

	self.position.z +=  playervector.y      
	self.position.x +=  playervector.x 
##########################END OF HORIZONTAL MOVEMENT######
		
	#JUMPING
	if is_on_floor():
		jump_state = 0
		jumplist = JUMPFORCE
		if Input.is_action_pressed("jump"):
			jump_state = 3
			jumpcount = JUMPFRAMES
			self.position.y += JUMP_MAGNITUDE * JUMPFORCE
			
			
			
	elif not is_on_floor():
		self.position.y -= 2
		if is_on_ceiling():
			jump_state = 1
			jumplist = 2/JUMP_MAGNITUDE -.02
		
		if jump_state == 3:
			self.position.y += JUMP_MAGNITUDE * JUMPFORCE
			if jumpcount <= 0:
				jump_state = 1
			jumpcount -= 1
				
				
			if not Input.is_action_pressed("jump"):
				jump_state = 1
				
		elif jump_state == 2:
			if not Input.is_action_pressed("jump"):
				jump_state = 1
			self.position.y += 1
		elif jump_state == 1:
			self.position.y += JUMP_MAGNITUDE * jumplist
			jumplist *= 0.96
		elif jump_state == 0:
			jump_state = 1
			jumplist = 2/JUMP_MAGNITUDE -0.1
			
	#grab##############################
	
	if Input.is_action_pressed("grab") and cangrab == true and grabbingsomething == false:#grab
		
		cangrab = false
		$Node3D/Arm/grabcooldown.start(GRABCOOLDOWN)
		armdistance = 0
	elif armdistance <= ARMLENGTH:
		
		armdistance += 0.2
	if grabbingsomething == true and Input.is_action_pressed("grab") and cangrab == true:#Throwing something
		
		
		grabbed_object.state = "thrown"
		grabbed_object.throwvector = self.rotation
		armdistance = ARMLENGTH
		
		cangrab = false
		$Node3D/Arm/grabcooldown.start(GRABCOOLDOWN)
		grabbingsomething = false
		
	
	if ($Node3D/Arm.has_overlapping_bodies() or $Node3D/Arm.has_overlapping_areas()) and armdistance < ARMLENGTH/2 and grabbingsomething == false:#deals with sending arm back when grab collides with something
		armdistance = ARMLENGTH - armdistance
		print("fuck")
	
	
	#Actually calculates the arm position?
	$Node3D/Arm.position.z = (armdistance* (armdistance-ARMLENGTH)) -0.855
	
	if armdistance >= ARMLENGTH:
		$Node3D/Arm.position.z = -0.855
		armdistance = ARMLENGTH
	 
		
	
	
	'''
	if Input.is_action_pressed("grab") and grab == false and armdistance == 0 and grabcooloff <= 0:
		grab = true
		grabreturn = false
		armdistance = 0
		grabcooloff = GRABCOOLDOWN
	if grab == true:
		if ($Arm.has_overlapping_bodies() and grabreturn == false):
				armdistance = -armdistance +ARMLENGTH
				grabreturn = true
		if armdistance < ARMLENGTH/2:
			$Arm.position.z -= 1
			
			
		elif armdistance >= ARMLENGTH/2:
			$Arm.position.z += 1
		armdistance += 1
		if armdistance >= ARMLENGTH:
			grab = false
			armdistance = 0
		if armdistance == 0:
			$Arm.position = Vector3(0.855,0.855,-0.855)
	grabcooloff -= 1
	'''
		

	
	'''
	if not is_on_floor():
		self.position.y -= 3
		jumplist *= 0.96
		self.position.y += jumplist
	else: 
		jumplist = 3
		jump = false
		
	if Input.is_action_pressed("jump") :
		if is_on_floor():
			jump = true
			
		else:
			self.position.y += jumplist
			jumplist  = 3
	if jump == true:
		self.position.y += JUMP_MAGNITUDE * jumplist
		'''
	'''
	if is_on_floor() and Input.is_action_pressed("jump"):
		jump = true
		jumplist = 3
		self.position.y += JUMP_MAGNITUDE
	elif is_on_ceiling():
		
		jumplist -=1
		
	elif not is_on_floor() and Input.is_action_pressed("jump") and jump == true:
		
		self.position.y += JUMP_MAGNITUDE * jumplist +2
		jumplist = jumplist * 0.96
		
	elif is_on_floor():
		jump = false
		jumplist = 3
	elif  not is_on_floor() and jump == true:
		self.position.y += JUMP_MAGNITUDE * jumplist
		jumplist = jumplist * 0.96
	elif not is_on_floor():
		self.position.y += jumplist
		jumplist = jumplist *0.96
	elif not is_on_floor() and Input.is_action_pressed("jump"):
		self.position.y += 2
		
		
		
		MII RIFF IN 9/8: https://musiclab.chromeexperiments.com/Song-Maker/song/4845446138298368
	'''
		
	
	move_and_slide()






func _on_grabcooldown_timeout() -> void:
	cangrab = true
