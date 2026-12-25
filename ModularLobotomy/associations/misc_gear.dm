/obj/item/storage/box/medical
	name = "Surgical Kit"
	desc = "A small box using P Corp's singularity to house essential surgical gear. Contents will <b>not</b> be able to be re-inserted once removed."
	w_class = WEIGHT_CLASS_BULKY
	component_type = /datum/component/storage/concrete/medical
	custom_price = 5000

/obj/item/storage/box/medical/PopulateContents()
	new /obj/item/retractor(src)
	new /obj/item/hemostat(src)
	new /obj/item/cautery(src)
	new /obj/item/scalpel(src)
	new /obj/item/circular_saw(src)
	new /obj/item/surgical_drapes(src)
	new /obj/item/defibrillator/loaded(src)

/datum/component/storage/concrete/medical
	can_hold = list(
		/obj/item/retractor = TRUE,
		/obj/item/hemostat = TRUE,
		/obj/item/cautery = TRUE,
		/obj/item/scalpel = TRUE,
		/obj/item/circular_saw = TRUE,
		/obj/item/surgical_drapes = TRUE,
		/obj/item/defibrillator = TRUE,
	)

/obj/item/storage/box/quiver_kit
	name = "shi east assassin's quiver kit"
	desc = "A small box using P Corp's singularity to house all the trimmings a bowblade needs. Contents will <b>not</b> be able to be re-inserted once removed."
	w_class = WEIGHT_CLASS_BULKY
	component_type = /datum/component/storage/concrete/quiver_kit

/obj/item/storage/box/quiver_kit/PopulateContents()
	new /obj/item/storage/belt/shi_east_quiver(src)
	for(var/i = 1 to 2)
		new /obj/item/shi_east_arrow(src)
	for(var/i = 1 to 2)
		new /obj/item/shi_east_arrow/withering(src)

/datum/component/storage/concrete/quiver_kit
	can_hold = list(
		/obj/item/storage/belt/shi_east_quiver = TRUE,
		/obj/item/shi_east_arrow = TRUE,
		)

