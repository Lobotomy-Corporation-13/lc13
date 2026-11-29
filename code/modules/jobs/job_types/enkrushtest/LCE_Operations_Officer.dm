/datum/job/command/enkrush_operations_officer
	title = "LCE Operations Officer"
	outfit = /datum/outfit/job/command/records
	exp_requirements = 600
	job_important = "You are the Limbus Company Operations Officer. Your job is to oversee the research of Abnormalities. You should be able to find some more information of them in the rubble."
//wanted to add more to this but i can't really think of anything else to add
//unrelated, SHUT THE FUCK UP COPILOT HOW DO I DISABLE YOU
	job_notice = "Being in charge of handling Abnormality documentation, you should also assist new Interns and Clerks in learning how to work at LCE."

	job_abbreviation = "OO"
	maptype = "enkephalin_rush"
	departments = DEPARTMENT_COMMAND

/datum/job/command/records/after_spawn(mob/living/outfit_owner, mob/M)
	. = ..()
	ADD_TRAIT(outfit_owner, TRAIT_WORK_KNOWLEDGE, JOB_TRAIT)
	var/datum/atom_hud/secsensor = GLOB.huds[DATA_HUD_SECURITY_ADVANCED]
	var/datum/atom_hud/medsensor = GLOB.huds[DATA_HUD_MEDICAL_ADVANCED]
	secsensor.add_hud_to(outfit_owner)
	medsensor.add_hud_to(outfit_owner)
	outfit_owner.apply_status_effect(/datum/status_effect/autovitals)

/datum/outfit/job/command/lce_operations_o
	name = "LCE Operations Officer"
	jobtype = /datum/job/command/records
	suit =  /obj/item/clothing/suit/armor/records
	ears = /obj/item/radio/headset/heads/records
	implants = list(/obj/item/organ/cyberimp/eyes/hud/medical)
	backpack_contents = list(
		/obj/item/portacopier,
		/obj/item/portablepredict,
		/obj/item/agent_preservation_tool,
		/obj/item/deepscanner/advanced,
		//obj/item/records_broadcast,		We'll add this in later.
	)

//RO passively gives people around him vitals sight
/datum/status_effect/autovitals
	id = "autovitals"
	status_type = STATUS_EFFECT_UNIQUE
	duration = -1
	tick_interval = 10
	alert_type = null

/datum/status_effect/autovitals/tick()
	if(!isliving(owner))
		qdel(src)
	for(var/mob/living/L in view(7, owner))
		if(!L.has_status_effect(/datum/status_effect/visualize_vitals))
			L.apply_status_effect(/datum/status_effect/visualize_vitals)
	. = ..()

