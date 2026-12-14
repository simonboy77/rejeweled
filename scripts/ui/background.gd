@tool
extends ColorRect

class Cloud:
	var sprite: Sprite2D
	
	var baseSpeed: float
	var limitLeft: float
	var limitRight: float

var gClouds:Array[Cloud] = [];
const startingClouds = 20

const minCooldown:float = 1.0
const maxCooldown:float = 4.0

var nextCloudTime:float = minCooldown
var timeSinceCloud:float = 0.0

# NOTE: make sure that there's enough space for z-index
const maxDistance = 6

# NOTE: for even more dynamic shit
var windSpeed:float = 1.0 # negative means the other way

# NOTE: spawnOffset should be between 0.0 (start of path) and 1.0 (end of path)
func spawn_cloud(spawnOffset:float = 0.0):
	# NOTE: there are 4 clouds pics, with a 1-based index in the image name
	var cloudNum = (randi() % 4) + 1
	var imagePath = "res://sprites/background/cloud%d.png" % cloudNum
	
	var cloud = Cloud.new()
	cloud.sprite = Sprite2D.new()
	cloud.sprite.centered = false
	cloud.sprite.flip_h = (randf() > 0.5) # flip half of the time
	cloud.sprite.texture = load(imagePath)
	
	# NOTE: higher is further, used for scale, speed, transparancy, position and z-index
	var cloudDistance = randi() % (maxDistance + 1)
	var cloudCloseness = maxDistance - cloudDistance
	
	cloud.sprite.z_index = cloudCloseness + 1
	cloud.baseSpeed = (cloudCloseness + 1) * -10.0
	
	var cloudScale  = cloudCloseness + 1
	var cloudWidth  = cloud.sprite.get_rect().size.x * cloudScale
	var cloudHeight = cloud.sprite.get_rect().size.y * cloudScale
	
	cloud.sprite.scale = Vector2(cloudScale, cloudScale)
	cloud.sprite.modulate.a = remap(cloudDistance, 0, maxDistance, 1.0, 0.4)
	
	var yRange = get_rect().size.y / (maxDistance + 1)
	var yMin = get_rect().position.y + (yRange * cloudCloseness)
	var yPos = yMin + (randf() * yRange)
	
	cloud.limitLeft  = get_rect().position.x - cloudWidth
	cloud.limitRight = get_rect().end.x
	var pathLength = cloud.limitRight - cloud.limitLeft
	
	if cloud.baseSpeed > 0.0: # positive speed (rightward)
		var xPos = cloud.limitLeft + (pathLength * spawnOffset)
		cloud.sprite.set_position(Vector2(xPos, yPos))
	elif cloud.baseSpeed < 0.0: # negative speed (leftward)
		var xPos = cloud.limitRight - (pathLength * spawnOffset)
		cloud.sprite.set_position(Vector2(xPos, yPos))
	
	add_child(cloud.sprite)
	gClouds.push_back(cloud)

func despawn_cloud(cloudIndex:int):
	if cloudIndex < gClouds.size():
		remove_child(gClouds[cloudIndex].sprite)
		gClouds[cloudIndex].sprite.queue_free()
		gClouds.remove_at(cloudIndex)

func _ready() -> void:
	for cloudNum in startingClouds:
		spawn_cloud(randf())

func _process(delta: float) -> void:
	# NOTE: move clouds
	for cloud in gClouds:
		cloud.sprite.set_position(cloud.sprite.get_position() + Vector2(cloud.baseSpeed * delta, 0))
	
	# NOTE: check if clouds moved off screen (context: to be able to remove while looping)
	var cloudIndex = 0
	while cloudIndex < gClouds.size():
		var cloud = gClouds[cloudIndex]
		if cloud.baseSpeed > 0.0: # positive speed (rightward)
			if cloud.sprite.get_position().x >= cloud.limitRight:
				despawn_cloud(cloudIndex)
				cloudIndex -= 1
		elif cloud.baseSpeed < 0.0: # negative speed (leftward)
			if cloud.sprite.get_position().x <= cloud.limitLeft:
				despawn_cloud(cloudIndex)
				cloudIndex -= 1
		
		cloudIndex += 1
	
	# NOTE: check if new cloud should be spawned
	timeSinceCloud += delta
	if timeSinceCloud >= nextCloudTime:
		spawn_cloud()
		
		timeSinceCloud = 0.0
		nextCloudTime = minCooldown + (randf() * (maxCooldown - minCooldown))
