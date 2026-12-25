/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/TakeLogos()
	for(var/obj/item/lantern_fragment/logo in range(take_range, get_turf(src)))
		if(logo.complete)
			TakeLogo(logo)

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/TakeLogo(obj/item/lantern_fragment/logo)
	logo.forceMove(src)
	logos += logo
	if(length(logos) == 1)
		if(hunted)
			EndHunt()
		awareness.Cut()
		reflect_timer = addtimer(CALLBACK(src, PROC_REF(EndReflection)), reflect_time, TIMER_STOPPABLE)
	Weaken()
	visible_message(span_warning("The light wavers. [src] is staring at the logo of [logo.faction.name]."))
	if(length(logos) >= length(factions))
		Undistort()

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/Weaken()
	var/held = length(logos)
	if(held)
		burn_range = weakened_range
		set_light_range(weakened_light_range)
	else
		burn_range = initial(burn_range)
		set_light_range(initial(light_range))
	update_light()
	var/list/base = base_resistances.getList()
	var/list/weakened = list()
	for(var/damage_type in list(RED_DAMAGE, WHITE_DAMAGE, BLACK_DAMAGE, PALE_DAMAGE))
		weakened[damage_type] = base[damage_type] + resistance_step * held
	ChangeResistances(weakened)

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/EndReflection()
	reflect_timer = null
	for(var/obj/item/lantern_fragment/logo in logos)
		qdel(logo)
	logos.Cut()
	Weaken()
	visible_message(span_danger("The light flares back to its full strength. The logos [src] held crumble into ash."))

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/Undistort()
	deltimer(reflect_timer)
	reflect_timer = null
	can_act = FALSE
	territory.paused = TRUE
	say("I lost the way in favor of my own light...")
	add_filter("lantern_rays", 1, rays_filter(size = 4, color = light_color, offset = 0, density = 10, threshold = 0.15))
	transition_filter("lantern_rays", undistort_time, list("size" = 120, "offset" = 90), SINE_EASING | EASE_IN)
	addtimer(CALLBACK(src, PROC_REF(Unmanifest)), undistort_time)
