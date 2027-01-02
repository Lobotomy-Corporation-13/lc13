/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/TakeLogos()
	for(var/obj/item/lantern_fragment/logo in range(take_range, get_turf(src)))
		if(logo.complete)
			TakeLogo(logo)

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/TakeLogo(obj/item/lantern_fragment/logo)
	if(HoldsFaction(logo.faction))
		return
	logo.forceMove(src)
	logos += logo
	awareness_gain += logo_awareness_gain
	Weaken()
	var/message = logo_messages[length(logos)]
	for(var/mob/living/carbon/human/person in people_in_territory)
		if(person.stat == DEAD)
			continue
		show_blurb(person.client, logo_message_time, message, 5, 10, "#ffb84a", "#5c0000", "center", "CENTER-8,CENTER+4")
	if(length(logos) >= length(factions))
		Undistort()

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/Weaken()
	var/list/base = base_resistances.getList()
	var/list/weakened = list()
	for(var/damage_type in list(RED_DAMAGE, WHITE_DAMAGE, BLACK_DAMAGE, PALE_DAMAGE))
		weakened[damage_type] = base[damage_type] + resistance_step * length(logos)
	ChangeResistances(weakened)

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/HoldsFaction(datum/lantern_faction/faction)
	for(var/obj/item/lantern_fragment/logo in logos)
		if(logo.faction == faction)
			return TRUE
	return FALSE

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/Undistort()
	undistorting = TRUE
	if(hunted)
		EndHunt()
	walk(src, 0)
	can_act = FALSE
	territory.paused = TRUE
	add_filter("lantern_rays", 1, rays_filter(size = 4, color = light_color, offset = 0, density = 10, threshold = 0.15))
	transition_filter("lantern_rays", undistort_time, list("size" = 120, "offset" = 90), SINE_EASING | EASE_IN)
	addtimer(CALLBACK(src, PROC_REF(Unmanifest)), undistort_time)
