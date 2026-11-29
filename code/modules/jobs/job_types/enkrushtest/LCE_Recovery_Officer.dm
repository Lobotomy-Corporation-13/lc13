/datum/job/enkrush_recovery_officer
	title = "LCE Recovery Officer"
	faction = "Station"
	total_positions = 1
	spawn_positions = 1
	selection_color = "#ccccff"
	display_order = JOB_DISPLAY_ORDER_COMMAND

	exp_requirements = 360
	exp_type = EXP_TYPE_CREW
	minimal_player_age = 5

	outfit = /datum/outfit/job/command/lce_recovery_o

	access = list(ACCESS_COMMAND, ACCESS_SECURITY) // LC13:To-Do
	minimal_access = list(ACCESS_COMMAND, ACCESS_SECURITY)
	departments = DEPARTMENT_COMMAND
	maptype = "enkephalin_rush"

	job_important = "You are the Recovery Officer. Your job is to manage the expansion of the Departments, E.G.O. Equipment, and it's Distribution. Ultimately, your goal is to Repair the former Lobotomy Corporation branch."

	job_abbreviation = "LCE-RO"

	job_attribute_limit = 60
	roundstart_attributes = list(
		FORTITUDE_ATTRIBUTE = 60,
		PRUDENCE_ATTRIBUTE = 60,
		TEMPERANCE_ATTRIBUTE = 60,
		JUSTICE_ATTRIBUTE = 60,
	)

/datum/job/command/after_spawn(mob/living/carbon/human/outfit_owner, mob/M)
	. = ..()
	ADD_TRAIT(outfit_owner, TRAIT_COMBATFEAR_IMMUNE, JOB_TRAIT)
	ADD_TRAIT(outfit_owner, TRAIT_WORK_FORBIDDEN, JOB_TRAIT)
	ADD_TRAIT(outfit_owner, TRAIT_ATTRIBUTES_VISION, JOB_TRAIT)
	outfit_owner.grant_language(/datum/language/bong, TRUE, FALSE, LANGUAGE_MIND) //So they can understand the bong-bong but not speak it

//mainly just set up for when we do have official stuff
/datum/outfit/job/command/lce_recovery_o
	name = "LCE Recovery Officer"
	jobtype = /datum/job/command
	suit =  /obj/item/clothing/suit/armor/extraction
	ears = /obj/item/radio/headset/heads/extraction

	backpack_contents = list(
		/obj/item/price_tagger,
		/obj/item/extraction/delivery,
		/obj/item/extraction/upgrade_tool,
		/obj/item/extraction/key,
		/obj/item/extraction/key/lock,
		/obj/item/extraction/tool_extractor,
	)
