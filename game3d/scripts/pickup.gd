extends Area3D
## Objeto en el suelo. item = {"kind": "weapon"|"consumable"|"ammo", ...}
## La munición se recoge al pasar; armas y consumibles con [E].

const Mats := preload("res://scripts/materials.gd")
const Items := preload("res://scripts/items.gd")

var item: Dictionary = {}
## Ronda en la que apareció (v0.4a7): main.gd lo retira dos rondas después.
var born := 1
var expiring := false            # última ronda: parpadea
var _visual: Node3D
var _t := 0.0


func setup(it: Dictionary) -> void:
	item = it
	collision_layer = 8
	collision_mask = 0
	monitorable = true
	monitoring = false
	add_to_group("pickups")
	var cs := CollisionShape3D.new()
	var sph := SphereShape3D.new()
	sph.radius = 1.2
	cs.shape = sph
	cs.position = Vector3(0, 0.5, 0)
	add_child(cs)
	_visual = Node3D.new()
	add_child(_visual)
	_t = randf() * 10.0
	var col := Items.item_color(item)

	match item["kind"]:
		"weapon":
			var w: Dictionary = Items.WEAPONS[item["id"]]
			var gun := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = (w["size"] as Vector3) * 1.6
			gun.mesh = bm
			gun.material_override = Mats.flat("gun_r%d" % item["rarity"], col.darkened(0.3), 0.35, 0.6, col, 1.2)
			_visual.add_child(gun)
			var stock := MeshInstance3D.new()
			var sm := BoxMesh.new()
			sm.size = Vector3(0.12, 0.3, 0.14)
			stock.mesh = sm
			stock.material_override = gun.material_override
			gun.add_child(stock)
			stock.position = Vector3(0, -0.2, 0.1)
		"consumable":
			var box := MeshInstance3D.new()
			var cm: Mesh
			if item["id"].begins_with("pocion"):
				var c := CylinderMesh.new()
				c.top_radius = 0.12
				c.bottom_radius = 0.2
				c.height = 0.45
				cm = c
			else:
				var b := BoxMesh.new()
				b.size = Vector3(0.45, 0.3, 0.35)
				cm = b
			box.mesh = cm
			box.material_override = Mats.flat("cons_%s" % item["id"], col, 0.4, 0.0, col, 1.5)
			_visual.add_child(box)
		_:
			var crate := MeshInstance3D.new()
			var b2 := BoxMesh.new()
			b2.size = Vector3(0.55, 0.35, 0.4)
			crate.mesh = b2
			crate.material_override = Mats.flat("ammo_box", Color(0.18, 0.25, 0.12), 0.6, 0.2, Color(0.5, 0.9, 0.3), 0.6)
			_visual.add_child(crate)

	var light := OmniLight3D.new()
	light.light_color = col
	light.light_energy = 1.4
	light.omni_range = 3.5
	light.light_volumetric_fog_energy = 0.6
	add_child(light)
	light.position = Vector3(0, 0.8, 0)

	# Columna de luz por rareza (solo armas)
	if item["kind"] == "weapon" and item["rarity"] >= 2:
		var beam := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.05
		cyl.bottom_radius = 0.25
		cyl.height = 3.0
		beam.mesh = cyl
		var bmat := StandardMaterial3D.new()
		bmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		bmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		bmat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		bmat.albedo_color = Color(col.r, col.g, col.b, 0.25)
		beam.material_override = bmat
		beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(beam)
		beam.position = Vector3(0, 1.5, 0)


func label() -> String:
	var n := Items.item_name(item)
	if item["kind"] == "weapon":
		return "%s (%s)" % [n, Items.RARITY_NAMES[item["rarity"]]]
	if item["kind"] == "consumable":
		return "%s x%d" % [n, item["count"]]
	return "Munición %s x%d" % [n, item["count"]]


func _process(delta: float) -> void:
	_t += delta
	_visual.position.y = 0.55 + sin(_t * 2.2) * 0.12
	_visual.rotation.y += delta * 1.2
	if expiring:
		_visual.visible = fmod(_t, 0.8) < 0.55


## Se desvanece y desaparece (botín viejo).
func vanish() -> void:
	remove_from_group("pickups")
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector3.ONE * 0.01, 0.4)
	tw.tween_callback(queue_free)
