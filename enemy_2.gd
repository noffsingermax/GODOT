extends CharacterBody3D


const SPEED = 5.0
const JUMP_VELOCITY = 4.5
var grabbed = false

var state = "roam"#grabbed, roam, thrown    #I think thats all I need for grabbed objects in general
#add attack states for enemies?

var throwvector = Vector3(0,0,0)#z should always be 0. if not...                           ...fuck.
var movevector  = Vector3(0,0,0)
const THROWDECAY = -0.03
var currentthrowdecay = 0


func _physics_process(delta: float) -> void:
	if state == "roam":
		
		self.show()
		if abs(get_node("../player").position.y - self.position.y) < 10: 
			if  abs((get_node("../player").position.x )-self.position.x)>15:
				self.position.x += ( (get_node("../player").position.x )-self.position.x)/50
			if  abs((get_node("../player").position.z )-self.position.z)>15:
				self.position.z += ((get_node("../player").position.z )-self.position.z)/50
			pass
		if not is_on_floor():
			self.position.y -= 1
	elif state == "grabbed":
		
		self.position = get_node("../player").get_child(2).get_child(1).global_position
		
		self.hide()
		
		throwvector = get_node("../player").rotation
		currentthrowdecay = 0
		
	elif state == "thrown":
		
		if is_on_floor():
			state = "roam"
		
		grabbed == false
		
		movevector.x = -2*cos(throwvector.y+ (3*PI/2)) * cos(throwvector.x) 
		movevector.z = 2*sin(throwvector.y+(3*PI/2))* cos(throwvector.x) 
		
		
		movevector.y = sin(throwvector.x) + currentthrowdecay
		
		currentthrowdecay += THROWDECAY
		
		
		self.position.y += movevector.y
		self.position.x += movevector.x
		self.position.z += movevector.z
		
		
		
		
		
		
		self.show()
		
		
		
	

	move_and_slide()
