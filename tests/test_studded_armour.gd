extends TestCase
## F736 (owner Dec 10): the Studded set, medium armour between the leather clothes and the copper plate.
## Made on the Armoury Bench from leather + copper ingots, known once you have a copper ingot.

const SET := {head = ["cap_leather", "cap_studded", "helm_copper"], chest = ["tunic_leather", "jerkin_studded", "mail_copper"],
	legs = ["trousers_leather", "leggings_studded", "greaves_copper"], feet = ["boots_leather", "boots_studded", "boots_copper"]}


func test_studded_sits_between_leather_and_copper() -> void:
	for slot in SET:
		var ids: Array = SET[slot]
		var mid: String = ids[1]
		check_eq(Items.info(mid).get("slot", ""), slot, mid + " goes in the " + slot + " slot")
		check_eq(Items.info(mid).get("look", ""), "studded", mid + " wears the studded look")
		var lo: int = Items.info(ids[0]).armor
		var hi: int = Items.info(ids[2]).armor
		var a: int = Items.info(mid).armor
		check(a > lo and a < hi, "%s armour %d is between %d and %d" % [mid, a, lo, hi])
		check(ItemWeights.weight(mid) > ItemWeights.weight(ids[0]) and ItemWeights.weight(mid) < ItemWeights.weight(ids[2]),
			mid + " weighs between leather and copper")
		check(ResourceLoader.exists("res://assets/icons/%s.png" % mid), mid + " has an icon")
		check(ResourceLoader.exists("res://assets/models/items/%s.glb" % mid), mid + " has a dropped model")


func test_studded_recipes_need_copper() -> void:
	for slot in SET:
		var mid: String = SET[slot][1]
		var r := Recipes.get_recipe(mid)
		check_eq(r.get("station", ""), "armoury_bench", mid + " is made on the Armoury Bench")
		check(r.inputs.has("leather") and r.inputs.has("copper_ingot"), mid + " costs leather + copper")
		check(not Recipes.is_unlocked(mid, {leather = true}, {}), mid + " is hidden with only leather")
		check(Recipes.is_unlocked(mid, {copper_ingot = true}, {}), mid + " shows once you have a copper ingot")
		check_eq(Upgrades.material_for(mid), "leather", mid + " is upgraded with leather")


func test_studded_has_a_worn_model() -> void:
	check(ResourceLoader.exists(DwarfRig.ARMOR_FILES["studded"]), "the worn studded set exists")
	# (Dec 11: its own plate-method set, not the Hide set; the same file brings the legs and boots)
	check(DwarfRig.ARMOR_FILES["studded"] != DwarfRig.ARMOR_FILES["hide"], "studded has its own look")
	check(DwarfRig.ARMOR_PLATES.get("studded", "") == DwarfRig.ARMOR_FILES["studded"], "studded wears its plate set")
	var scene: Node = load(DwarfRig.ARMOR_FILES["studded"]).instantiate()
	for slot in ["head", "chest", "legs", "feet"]:
		check(scene.find_children("armor_%s_*" % slot, "MeshInstance3D").size() > 0, "the studded file has " + slot)
	scene.free()
