## The outline bake service makes outlined pictures fast to draw.
##
## Lots of pictures in the game (the balls, the dancing characters, the animals
## on the title screen) use outline.gdshader to draw a thick black line around
## their edges. That shader is very slow: for every single dot on the screen it
## looks at hundreds of nearby dots in the picture to decide if it's close to an
## edge. It does all of that work again 60 times every second, even though the
## outline never changes!
##
## This service fixes that by "baking" the outline. When a [Sprite2D] that uses
## the outline shader appears, the service draws that picture with the shader
## just one time into a hidden canvas, saves the result as a new picture, and
## gives that picture to the sprite instead. After that the sprite is just a
## normal picture that is very cheap to draw.
##
## You don't need to do anything special to use it. Keep putting the outline
## shader on sprites in the editor like before, and this service will take care
## of the rest when the game is running.
extends Node

const OUTLINE_SHADER: Shader = preload("res://shaders/outline.gdshader")

## The hidden canvas draws pixels with their colors already multiplied by how
## see-through they are ("premultiplied alpha"). This material tells Godot to
## draw the baked pictures that way too, so the soft edges of the outline don't
## look darker than they should. One shared material is used for every sprite.
var _premultiplied_material := CanvasItemMaterial.new()

## Pictures that have already been baked, so each one only gets baked once.
var _baked := {}

## Sprites that are waiting for a picture that's being baked right now.
var _waiting := {}


func _ready() -> void:
	_premultiplied_material.blend_mode = CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA
	# This signal fires every time any node is added anywhere in the game.
	get_tree().node_added.connect(_on_node_added)


func _on_node_added(node: Node) -> void:
	# The sprites this service uses for baking also use the outline shader, so
	# they must be ignored or the service would keep baking forever.
	if is_ancestor_of(node):
		return
	if node is Sprite2D and _uses_outline_shader(node):
		# Wait until the node has finished being added before changing it.
		_swap_to_baked.call_deferred(node)


func _uses_outline_shader(sprite: Sprite2D) -> bool:
	var shader_material := sprite.material as ShaderMaterial
	return shader_material != null and shader_material.shader == OUTLINE_SHADER


func _swap_to_baked(sprite: Sprite2D) -> void:
	if not is_instance_valid(sprite) or not _uses_outline_shader(sprite):
		return
	# Sprites that only show part of their picture (sprite sheets) can't be
	# baked this way, so they keep using the shader.
	if sprite.texture == null or sprite.region_enabled \
			or sprite.hframes > 1 or sprite.vframes > 1:
		return

	var shader_material: ShaderMaterial = sprite.material
	var thickness: float = shader_material.get_shader_parameter("outline_thickness")
	var outline_color: Color = shader_material.get_shader_parameter("outline_color")
	# With no outline to draw, the shader just shows the normal picture.
	if thickness <= 0.0 or outline_color.a <= 0.0:
		sprite.material = null
		return

	var key := _make_key(sprite.texture, shader_material)
	if _baked.has(key):
		_use_baked_picture(sprite, _baked[key])
		return
	# If another sprite is already baking this same picture, wait for it
	# instead of baking it twice.
	if _waiting.has(key):
		_waiting[key].append(sprite)
		return

	_waiting[key] = [sprite]
	var baked_picture := await _bake(sprite.texture, shader_material)
	_baked[key] = baked_picture
	for waiting_sprite in _waiting[key]:
		# A sprite might have disappeared while the picture was baking, for
		# example if the level ended.
		if is_instance_valid(waiting_sprite):
			_use_baked_picture(waiting_sprite, baked_picture)
	_waiting.erase(key)


## Two sprites can share a baked picture only if they have the same picture and
## the same outline settings.
func _make_key(texture: Texture2D, shader_material: ShaderMaterial) -> String:
	var texture_id := texture.resource_path
	if texture_id.is_empty():
		texture_id = str(texture.get_instance_id())
	return "%s|%s|%s|%s" % [
		texture_id,
		shader_material.get_shader_parameter("outline_thickness"),
		shader_material.get_shader_parameter("allow_out_of_bounds"),
		shader_material.get_shader_parameter("outline_color").to_html(),
	]


func _use_baked_picture(sprite: Sprite2D, baked_picture: Texture2D) -> void:
	# Sprites are centered on their position, and the baked picture has the
	# same amount of extra space on every side, so the sprite stays in exactly
	# the same place and size.
	sprite.texture = baked_picture
	sprite.material = _premultiplied_material


func _bake(texture: Texture2D, shader_material: ShaderMaterial) -> Texture2D:
	var thickness: float = shader_material.get_shader_parameter("outline_thickness")
	var allow_out_of_bounds: bool = shader_material.get_shader_parameter("allow_out_of_bounds")

	# When allow_out_of_bounds is on, the shader makes the picture bigger by
	# the outline's thickness on every side so the outline isn't cut off. The
	# hidden canvas has to be big enough to fit that.
	var padding := int(ceil(thickness)) if allow_out_of_bounds else 0

	# A SubViewport is like a hidden screen that draws into a picture instead
	# of onto the real screen.
	var canvas := SubViewport.new()
	canvas.size = Vector2i(texture.get_size()) + Vector2i(padding, padding) * 2
	canvas.transparent_bg = true
	canvas.disable_3d = true
	canvas.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	# Only draw one time, because that's all we need.
	canvas.render_target_update_mode = SubViewport.UPDATE_ONCE

	var drawing := Sprite2D.new()
	drawing.texture = texture
	drawing.material = shader_material
	drawing.centered = false
	drawing.position = Vector2(padding, padding)
	canvas.add_child(drawing)
	add_child(canvas)

	# Wait until Godot has finished drawing this frame, then copy the picture
	# out of the hidden canvas.
	await RenderingServer.frame_post_draw
	var image := canvas.get_texture().get_image()
	canvas.queue_free()

	# Mipmaps are smaller copies of the picture that help it look smooth when
	# it's drawn smaller than its real size.
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)
