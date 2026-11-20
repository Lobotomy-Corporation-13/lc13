//Kcorp Simplemob Leader
/datum/job/kcorpdrone
	title = "Kcorp Lead Film Director"
	department_head = list("Kcorp Lead Film Director")
	faction = "Station"
	supervisors = "the director."
	selection_color = "#26294F"
	total_positions = 0
	spawn_positions = 0
	leader = /datum/job/kcorpdrone
	faction_positions = 1
	display_order = 110
	trusted_only = FALSE
	access = list("kcorp")
	minimal_access = list("kcorp")
	radio_channel_name = "Kcorp"
	radio_channel_color = COLOR_VERY_PALE_LIME_GREEN
	departments = DEPARTMENT_CITY_ANTAGONIST
	paycheck = 200
	maptype = list("city")

/datum/job/kcorpdrone/equip(mob/living/carbon/human/H, visualsOnly = FALSE, announce = TRUE, latejoin = FALSE, datum/outfit/outfit_override = null, client/preference_source)
	if(!H)
		return FALSE
	var/mob/living/L = H.change_mob_type(/mob/living/simple_animal/hostile/kcorp/drone/kcorp_recorder,H.loc,"Director [H.real_name]",TRUE)
	L.job = title
	return L

/datum/job/cyborg/after_spawn(mob/living/simple_animal/hostile/kcorp/drone/kcorp_recorder/recorder, mob/M, latejoin = FALSE)
	RegisterJobRadioChannel("Kcorp", COLOR_VERY_PALE_LIME_GREEN)
	return ..()
