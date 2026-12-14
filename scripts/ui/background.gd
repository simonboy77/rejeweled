@tool
extends ColorRect

class Cloud:
	var sprite: Sprite2D
	var speed: float
	var limit: float

var gClouds:Array[Cloud] = [];

const minCooldown:float = 1.0
const maxCooldown:float = 4.0

var nextCloudTime:float = minCooldown
var timeSinceCloud:float = 0.0

# NOTE: make sure that there's enough space for z-index
const maxDistance = 6

# NOTE: for even more dynamic shit
var windSpeed:float = 1.0 # negative means the other way

func spawn_cloud():
	#NOTE: there are 4 clouds pics, with a 1-based index in the image name
	var cloudNum = (randi() % 4) + 1
	var imagePath = "res://sprites/background/cloud%d.png" % cloudNum
	
	var cloud = Cloud.new()
	cloud.sprite = Sprite2D.new()
	cloud.sprite.centered = false
	cloud.sprite.flip_h = (randf() > 0.5) # flip half of the time
	cloud.sprite.texture = load(imagePath)
	
	#NOTE: higher is further, used for scale, speed, transparancy, position and z-index
	var cloudDistance = randi() % (maxDistance + 1)
	var cloudCloseness = maxDistance - cloudDistance
	
	cloud.sprite.z_index = cloudCloseness + 1
	cloud.speed = (cloudCloseness + 1) * -10.0
	
	var cloudScale  = cloudCloseness + 1
	var cloudWidth  = cloud.sprite.get_rect().size.x * cloudScale
	var cloudHeight = cloud.sprite.get_rect().size.y * cloudScale
	
	cloud.sprite.scale = Vector2(cloudScale, cloudScale)
	cloud.sprite.modulate.a = remap(cloudDistance, 0, maxDistance, 1.0, 0.4)
	
	var yRange = get_rect().size.y / (maxDistance + 1)
	var yMin = get_rect().position.y + (yRange * cloudCloseness)
	var yPos = yMin + (randf() * yRange)
	
	if cloud.speed > 0.0: # positive speed (rightward)
		cloud.limit = get_rect().end.x
		cloud.sprite.set_position(Vector2(get_rect().position.x - cloudWidth, yPos))
	elif cloud.speed < 0.0: # negative speed (leftward)
		cloud.limit = get_rect().position.x - cloudWidth
		cloud.sprite.set_position(Vector2(get_rect().end.x, yPos))
	
	add_child(cloud.sprite)
	gClouds.push_back(cloud)

func despawn_cloud(cloudIndex:int):
	if cloudIndex < gClouds.size():
		remove_child(gClouds[cloudIndex].sprite)
		gClouds[cloudIndex].sprite.queue_free()
		gClouds.remove_at(cloudIndex)

func _process(delta: float) -> void:
	# NOTE: move clouds
	for cloud in gClouds:
		cloud.sprite.set_position(cloud.sprite.get_position() + Vector2(cloud.speed * delta, 0))
	
	#NOTE: check if clouds moved off screen (context: to be able to remove while looping)
	var cloudIndex = 0
	while cloudIndex < gClouds.size():
		var cloud = gClouds[cloudIndex]
		if cloud.speed > 0.0: # positive speed (rightward)
			if cloud.sprite.get_position().x >= cloud.limit:
				despawn_cloud(cloudIndex)
				cloudIndex -= 1
		elif cloud.speed < 0.0: # negative speed (leftward)
			if cloud.sprite.get_position().x <= cloud.limit:
				despawn_cloud(cloudIndex)
				cloudIndex -= 1
		
		cloudIndex += 1
	
	timeSinceCloud += delta
	if timeSinceCloud >= nextCloudTime:
		spawn_cloud()
		
		timeSinceCloud = 0.0
		nextCloudTime = minCooldown + (randf() * (maxCooldown - minCooldown))
