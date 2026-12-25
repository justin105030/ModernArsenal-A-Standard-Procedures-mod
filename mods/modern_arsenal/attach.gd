extends Node
const SP_OPTIONAL_ID := "modern_arsenal"
const SP_OPTIONAL_API := 2
const VERSION := "0.4.12"
# Stock AKS speed / interval is 200 / 0.095. The QBZ fires faster, so
# 170 / 0.080 keeps nominal raw damage per second within 1% of the AKS.
const DATA := {
	"qbz191": {title="QBZ-191", donor="aks", capacity=30, kick=5.9, interval=0.080, spread=0.525,
		speed=170.0, insert_time=0.18, carry=1.9, weight=3.3, auto_fire=true, tip=0.641328,
		note="Automatic rifle | 30-round QBZ-191 magazine."}
}
# Kit.get_loadout draws a random key. Its value is the number of spare magazines.
const RIFLE_POOLS := ["police_primary_item_options", "bandit_primary_item_options"]
# Keep two opening shots controllable. Shots 11 onward have the full penalty.
const HIP_MAX_SPREAD := 1.20
# Aimed values precede the game's own offhand and crouch modifiers.
const AIM_OPEN_SPREAD := 0.30
const AIM_MAX_SPREAD := 2.40
const AIM_STATE := 2
const MAX_BURST := 10.0
const RECOVERY_DELAY := 0.16
const RECOVERY_RATE := 20.0
const FRAME := Basis(Vector3(0,1,0),Vector3(0,0,1),Vector3(1,0,0))
var models := {}
var tracked := {}
var registered := false
var _active := false
var _generation := 0
var _owned_scenes := {}
var _kit_owner: WeakRef
var _stock_kit: Resource
var _extended_kit: Resource
var _added_fields: Array[String] = []
var prepared_mode := 0
var loading_since := -1
var next_report := 0

func _ready() -> void:
	# The game converts bullet_spread to its stance-adjusted angle each frame.
	process_priority = -10
	_spmod_setup()

func _spmod_setup() -> void:
	set_process(false)
	var spmod := get_node_or_null("/root/Globals/SPMod")
	if spmod == null or not spmod.has_method("spmod_register_optional_mod"):
		_activate()
		return
	# SPMod can call back synchronously, including before this call returns.
	var weapons: Array[String] = []
	for key in DATA:
		weapons.append(_id(key,false))
	var meta := {"display_name":"Modern Arsenal", "weapons":weapons,
		"description":"QBZ-191 automatic rifle with a 30-round magazine."}
	if not spmod.call("spmod_register_optional_mod", SP_OPTIONAL_ID, VERSION,
			SP_OPTIONAL_API, _on_spmod_active, meta):
		_deactivate()
		push_warning("[ModernArsenal] SPMod registration failed")

func _on_spmod_active(active: bool) -> void:
	if active:
		_activate()
	else:
		_deactivate()

func _activate() -> void:
	if _active:
		return
	_active = true
	set_process(true)
	# Register immediately in a ready match, otherwise wait for loading to end.
	_process(0.0)

func _deactivate() -> void:
	if not _active:
		return
	_active = false
	_generation += 1
	set_process(false)
	if get_tree().node_added.is_connected(_added):
		get_tree().node_added.disconnect(_added)
	_restore_rifleman()
	if registered:
		_remove_freeplay_entries()
		var globals := get_node_or_null("/root/Globals")
		var registry = globals.get("object_list") if globals != null else null
		if registry is Dictionary:
			for id in _owned_scenes:
				if registry.get(id) == _owned_scenes[id]:
					registry.erase(id)
	_owned_scenes.clear()
	registered = false
	prepared_mode = 0
	tracked.clear()
	models.clear()
	loading_since = -1
	next_report = 0

func _loading() -> bool:
	var net := get_node_or_null("/root/Network")
	if net == null:
		return true
	if net.get("paused") == true:
		var now := Time.get_ticks_msec()
		if loading_since < 0:
			loading_since = now
			next_report = now
		if now >= next_report:
			print("[ModernArsenal] Network paused for ",int((now-loading_since)/1000.0),"s. Registered: ",registered)
			next_report = now+10000
		return true
	if loading_since >= 0:
		print("[ModernArsenal] Network resumed")
		loading_since = -1
	return false

func _register_after_load() -> void:
	set_process(false)
	var globals := get_node_or_null("/root/Globals")
	if globals == null:
		set_process(true)
		return
	if not globals.get("object_list") is Dictionary:
		push_error("[ModernArsenal] Missing game registry")
		return
	var registry: Dictionary = globals.get("object_list")
	var pending := {}
	for key in DATA:
		if not _model(key):
			push_error("[ModernArsenal] Missing mesh for " + key)
			return
		for mag in [false,true]:
			var id := _id(key,mag)
			var packed := _clone(key,mag)
			if packed == null or registry.has(id):
				push_error("[ModernArsenal] Registration failed for " + id)
				return
			pending[id] = packed
	registry.merge(pending)
	_owned_scenes = pending
	registered = true
	get_tree().node_added.connect(_added)
	set_process(true)
	print("[ModernArsenal] Registered QBZ-191 and its magazine")

func _id(key: String, mag: bool) -> String:
	return ("magazine_" if mag else "") + "ma_" + key

func _model(key: String) -> bool:
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	if doc.append_from_file("res://mods/modern_arsenal/" + key + ".glb",state) != OK:
		return false
	var scene := doc.generate_scene(state)
	if scene == null:
		return false
	var parts := {}
	for node in scene.find_children("*","MeshInstance3D",true,false):
		parts[str(node.name)] = node.mesh
	scene.free()
	models[key] = parts
	return parts.has_all(["Body","Bolt","Magazine"])

func _clone(key: String, mag: bool) -> PackedScene:
	var spec: Dictionary = DATA[key]
	var kind := "magazine" if mag else "weapon"
	var src = load("res://objects/items/%ss/%s_%s.tscn" % [kind,kind,spec.donor])
	if not src is PackedScene:
		return null
	var item = src.instantiate()
	var title: String = spec.title + (" AMMO" if mag else "")
	item.set("id",_id(key,mag))
	item.set("inventory_name",title)
	item.set("description",("%d rounds for the %s." % [spec.capacity,spec.title]) if mag else spec.note)
	if "extra_description" in item:
		item.set("extra_description","")
	var ip = item.get_node_or_null("interaction_point")
	if ip != null:
		ip.set("title",title)
	if mag:
		item.set("max_bullets",spec.capacity)
		item.set("bullets_left",spec.capacity)
	else:
		var ids = item.get("valid_magazine_ids").duplicate()
		ids.clear()
		ids.append(_id(key,true))
		item.set("valid_magazine_ids",ids)
		_tune(item,spec)
		item.get_node("muzzle_point").position = Vector3(0,spec.tip,0.076)
		item.get_node("offhand_point").position = Vector3(-0.057,0.31,0.026)
	var pack := PackedScene.new()
	var err := pack.pack(item)
	item.free()
	return pack if err == OK else null

# Only called for our cloned scenes or an identified Modern Arsenal world instance.
func _tune(item: Node, spec: Dictionary) -> void:
	item.set("automatic",spec.auto_fire)
	item.set("recoil",spec.kick)
	item.set("firing_speed",spec.interval)
	item.set("bullet_spread",spec.spread)
	item.set("bullet_velocity",spec.speed)
	item.set("mag_insert_speed",spec.insert_time)
	item.set("carry_mass",spec.carry)
	item.set("mass",spec.weight)

func _added(n: Node) -> void:
	if n is RigidBody3D:
		_patch.call_deferred(n,_generation)

func _patch(n: Node, generation: int = -1) -> void:
	if not _active or not registered or (generation != -1 and generation != _generation):
		return
	if not is_instance_valid(n) or not n.is_inside_tree() or n.has_meta("modern_arsenal") or not "id" in n:
		return
	var id := str(n.get("id"))
	var mag := id.begins_with("magazine_ma_")
	if not mag and not id.begins_with("ma_"):
		return
	var key := id.trim_prefix("magazine_").trim_prefix("ma_")
	if not models.has(key):
		return
	if not mag:
		_tune(n,DATA[key])
	var ip := n.get_node_or_null("interaction_point")
	var old: MeshInstance3D
	if ip != null:
		var display = ip.get("display_mesh")
		if display is NodePath and not display.is_empty():
			old = ip.get_node_or_null(display) as MeshInstance3D
		elif is_instance_valid(display) and display is MeshInstance3D:
			old = display
	if old == null:
		old = n.find_child("Ammo*" if mag else "weapon_ak*",true,false) as MeshInstance3D
	if old == null:
		for mi in n.find_children("*","MeshInstance3D",true,false):
			if mag or mi.get_parent() is Skeleton3D:
				old = mi
				break
	if old == null:
		push_warning("[ModernArsenal] No donor mesh on " + id)
		return
	n.set_meta("modern_arsenal",true)
	var parts: Dictionary = models[key]
	if mag:
		for i in old.get_surface_override_material_count():
			old.set_surface_override_material(i,null)
		old.skin = null
		old.skeleton = NodePath("")
		old.mesh = parts.Magazine
		old.transform = Transform3D(FRAME,Vector3.ZERO)
		return
	old.hide()
	for part in ["Body","Bolt"]:
		var mi := MeshInstance3D.new()
		mi.name = "MA" + part
		mi.mesh = parts[part]
		mi.basis = FRAME
		n.add_child(mi)
		if part == "Bolt":
			tracked[n.get_instance_id()] = {
				weapon=n, bolt=mi, slide=n.get_node_or_null("anim_slide_manager"),
				hip_open=DATA[key].spread, aiming=false, last_flash=0, burst=0.0, idle=0.0
			}
		elif ip != null:
			if ip.get("display_mesh") is NodePath:
				ip.set("display_mesh",ip.get_path_to(mi))
			elif typeof(ip.get("display_mesh")) == TYPE_OBJECT:
				ip.set("display_mesh",mi)

func _process(dt: float) -> void:
	if not _active or _loading():
		return
	var gm := _current_mode()
	if gm != null and gm.get_instance_id() != prepared_mode:
		_prepare_mode(gm)
	for token in tracked.keys():
		var entry: Dictionary = tracked[token]
		if not is_instance_valid(entry.weapon) or not is_instance_valid(entry.bolt):
			tracked.erase(token)
			continue
		_update_spread(entry,dt)
		if is_instance_valid(entry.slide):
			var blend = entry.slide.get("parameters/blend_position")
			if blend is float:
				entry.bolt.position.y = -0.069 * clampf(blend,0.0,1.0)

func _prepare_mode(gm: Node) -> void:
	_restore_rifleman()
	var mode: String = gm.get_script().resource_path.get_file().get_basename()
	if mode not in ["gamemode_freeplay", "gamemode_hostage"]:
		prepared_mode = gm.get_instance_id()
		return
	if not registered:
		_register_after_load()
		if not registered:
			return
	prepared_mode = gm.get_instance_id()
	if mode == "gamemode_freeplay":
		_fill_freeplay_menu(gm,_generation)
	elif get_node("/root/Network").get("is_host") == true:
		_extend_rifleman(gm)

func _extend_rifleman(gm: Node) -> void:
	# Copy the kit before pregame draws it. Leave the cached resource and
	# any already selected loadouts intact.
	var kits = gm.get("kit_list")
	if not kits is Dictionary or not kits.get("high_rifleman") is Resource:
		push_warning("[ModernArsenal] Rifleman kit unavailable")
		return
	var original: Resource = kits["high_rifleman"]
	var rifleman: Resource = original.duplicate()
	for field in RIFLE_POOLS:
		var pool = rifleman.get(field)
		if not pool is Dictionary or not pool.has("aks"):
			push_warning("[ModernArsenal] Missing Rifleman options in " + field)
			continue
		var options: Dictionary = pool.duplicate()
		var id := _id("qbz191",false)
		if not options.has(id):
			options[id] = options["aks"]
			_added_fields.append(field)
		rifleman.set(field,options)
	if _added_fields.is_empty():
		return
	_kit_owner = weakref(gm)
	_stock_kit = original
	_extended_kit = rifleman
	kits["high_rifleman"] = rifleman

func _restore_rifleman() -> void:
	if _kit_owner == null:
		return
	var gm = _kit_owner.get_ref()
	if is_instance_valid(gm):
		var kits = gm.get("kit_list")
		if kits is Dictionary and kits.get("high_rifleman") == _extended_kit:
			for field in _added_fields:
				_extended_kit.get(field).erase(_id("qbz191",false))
			# Preserve any options other mods added to this copy.
			var unchanged := true
			for field in RIFLE_POOLS:
				if _extended_kit.get(field) != _stock_kit.get(field):
					unchanged = false
			if unchanged:
				kits["high_rifleman"] = _stock_kit
	_kit_owner = null
	_stock_kit = null
	_extended_kit = null
	_added_fields.clear()

func _update_spread(entry: Dictionary, dt: float) -> void:
	# Weapon.shoot_round creates one fresh flash tween per shot. A dry click,
	# working the bolt or holding the trigger on an empty magazine creates none.
	var weapon: Node = entry.weapon
	var flash := weapon.get("muzzle_light_tween") as Tween
	var before: float = entry.burst
	if flash != null and flash.get_instance_id() != entry.last_flash:
		entry.last_flash = flash.get_instance_id()
		entry.burst = minf(MAX_BURST,before + 1.0)
		entry.idle = 0.0
	elif before > 0.0:
		entry.idle += dt
		var recovery := clampf(float(entry.idle) - RECOVERY_DELAY,0.0,dt)
		entry.burst = maxf(0.0,before - recovery * RECOVERY_RATE)
	# A change of stance must also switch curves at rest and at the burst cap.
	var arm = weapon.get("anchor_master")
	var human = arm.get("human") if is_instance_valid(arm) else null
	var aiming: bool = is_instance_valid(human) and human.get("input_movement_state") == AIM_STATE
	if entry.burst != before or aiming != entry.aiming:
		entry.aiming = aiming
		var progress := clampf((entry.burst - 1.0) / (MAX_BURST - 1.0),0.0,1.0)
		var opening: float = AIM_OPEN_SPREAD if aiming else entry.hip_open
		var maximum := AIM_MAX_SPREAD if aiming else HIP_MAX_SPREAD
		weapon.set("bullet_spread",lerpf(opening,maximum,progress))

func _current_mode() -> Node:
	var g := get_node_or_null("/root/Globals")
	var gm = g.get("gamemode") if g != null else null
	if not is_instance_valid(gm) or gm.get_script() == null:
		return null
	return gm if gm.is_inside_tree() and gm.is_node_ready() else null

# A menu created after registration builds its own button. Only fill a missing entry.
func _fill_freeplay_menu(gm: Node, generation: int) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if not _active or generation != _generation:
		return
	if not is_instance_valid(gm) or _current_mode() != gm or _loading():
		return
	for box in get_tree().root.find_children("spawnable_item_box","HFlowContainer",true,false):
		var menu := box.get_node_or_null("../../..")
		if menu == null or not menu.has_method("spawn_item") or box.get_child_count() == 0:
			continue
		var existing := {}
		for child in box.get_children():
			if child is Button and not child.is_queued_for_deletion():
				var words = child.get("keywords")
				if words is Array:
					for word in words:
						existing[word] = true
		var scene := load("res://levels/gamemodes/listings/spawnable_listing.tscn") as PackedScene
		if scene == null:
			return
		for key in DATA:
			var id := _id(key,false)
			if existing.has(id):
				continue
			var button := scene.instantiate() as Button
			button.focus_mode = Control.FOCUS_NONE
			box.add_child(button)
			# The native setup() would instantiate another off-tree weapon just
			# to discover its title, type and ammo. We already have those values.
			button.text = DATA[key].title
			var keywords: Array[String] = [id,button.text,"weapon"]
			button.set("keywords",keywords)
			var icon := button.get_node_or_null("bg/icon_texturerect") as TextureRect
			if icon != null:
				icon.texture = get_node("/root/Globals").call("get_item_inventory_icon",id)
			var bg := button.get_node_or_null("bg_color") as ColorRect
			if bg != null:
				bg.color = Color(Color.WEB_GRAY,0.5)
			button.pressed.connect(Callable(menu,"spawn_item").bind(id))
			button.gui_input.connect(_freeplay_ammo.bind(menu,_id(key,true)))
		var filter_text = menu.get("filter_text")
		if filter_text is LineEdit and not filter_text.text.is_empty() and menu.has_method("filter"):
			menu.call("filter",filter_text.text)

func _remove_freeplay_entries() -> void:
	for box in get_tree().root.find_children("spawnable_item_box","HFlowContainer",true,false):
		for button in box.get_children():
			if not button is Button:
				continue
			var keywords = button.get("keywords")
			if keywords is Array and not keywords.is_empty() and _owned_scenes.has(keywords[0]):
				box.remove_child(button)
				button.queue_free()

func _freeplay_ammo(event: InputEvent, menu: Node, id: String) -> void:
	if _active and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		menu.call("spawn_item",id)
