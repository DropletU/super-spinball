extends CharacterBody2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
var animationDone : bool

func spinAnimation():
	sprite.play("default")
	await sprite.animation_finished
	animationDone = true
	
