/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/TrackLights(turf/T)
	TrackFixtures(T)
	DimLamps(T)

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/TrackFixtures(turf/T)
	for(var/obj/machinery/light/fixture in T)
		if(fixture in fixtures)
			continue
		fixtures[fixture] = fixture.no_emergency
		fixture.no_emergency = TRUE
		RegisterSignal(fixture, COMSIG_PARENT_QDELETING, PROC_REF(OnLightDeleted))
		SetFixtureLit(fixture, FALSE)

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/OnLightDeleted(datum/source)
	SIGNAL_HANDLER
	UnregisterSignal(source, COMSIG_PARENT_QDELETING)
	fixtures -= source
	lamps -= source

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/SetFixtureLit(obj/machinery/light/fixture, lit)
	if(QDELETED(fixture))
		return
	fixture.on = lit && fixture.has_power()
	fixture.update(FALSE)

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/FlickerFixtures()
	if(world.time < next_flicker)
		return
	next_flicker = world.time + flicker_interval
	for(var/i in 1 to min(flicker_count, length(fixtures)))
		var/obj/machinery/light/fixture = pick(fixtures)
		SetFixtureLit(fixture, TRUE)
		addtimer(CALLBACK(src, PROC_REF(SetFixtureLit), fixture, FALSE), rand(flicker_time_min, flicker_time_max))

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/RelightFixtures()
	for(var/obj/machinery/light/fixture in fixtures)
		fixture.no_emergency = fixtures[fixture]
		SetFixtureLit(fixture, TRUE)

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/DimLamps(turf/T)
	for(var/obj/structure/lamp in T)
		if(!istype(lamp, /obj/structure/fluff/street_light) && !istype(lamp, /obj/structure/city_prop/lamppost))
			continue
		if(lamp in lamps)
			continue
		lamp.set_light_on(FALSE)
		lamp.update_light()
		lamps += lamp
		RegisterSignal(lamp, COMSIG_PARENT_QDELETING, PROC_REF(OnLightDeleted))

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/RelightLamps()
	for(var/obj/structure/lamp in lamps)
		lamp.set_light_on(TRUE)
		lamp.update_light()

/mob/living/simple_animal/hostile/distortion/advanced/lantern/UnregisterAll()
	for(var/obj/machinery/light/fixture in fixtures)
		OnLightDeleted(fixture)
	for(var/obj/structure/lamp in lamps)
		OnLightDeleted(lamp)
	if(hunted)
		OnHuntedDeleted(hunted)
	return ..()
