/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/GatherPeople()
	for(var/mob/living/carbon/human/person in GLOB.human_list)
		var/turf/T = get_turf(person)
		if(!T) // so, funny bug here. turns out the icon you see in the preference menu, is a real mob with same name.
				// so yep, make sure that they are on a real turf
			continue
		if(territory.Contains(T))
			people_in_territory += person
			continue
		ClearScreens(person)
		if(person.stat != DEAD && awareness[person.real_name])
			awareness[person.real_name] = max(0, awareness[person.real_name] - awareness_decay)

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/GainAwareness()
	for(var/mob/living/carbon/human/person in people_in_territory)
		if(person.stat == DEAD)
			continue
		awareness[person.real_name] = min(awareness_max, awareness[person.real_name] + LightGain(get_turf(person)))

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/LightGain(turf/T)
	var/light = T.get_lumcount()
	if(light < awareness_dark)
		return 0
	return awareness_gain * light

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/UpdateHunt()
	if(hunted && (hunted.stat == DEAD || !territory.Contains(get_turf(hunted))))
		EndHunt()
	if(hunted)
		if(chasing)
			MatchSpeed()
			if(!follow_timer && get_dist(src, hunted) > follow_distance)
				FollowEscape(hunted, get_turf(hunted), "A light starts burning at your feet. He is coming!")
		return
	for(var/mob/living/carbon/human/person in people_in_territory)
		if(person.stat == DEAD || awareness[person.real_name] < awareness_max)
			continue
		StartHunt(person)
		return

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/StartHunt(mob/living/carbon/human/person)
	hunted = person
	RegisterSignal(person, COMSIG_PARENT_QDELETING, PROC_REF(OnHuntedDeleted))
	RegisterSignal(person, COMSIG_MOVABLE_PRE_MOVE, PROC_REF(OnHuntedMove))
	RegisterSignal(person, COMSIG_LIVING_DEATH, PROC_REF(ForgetHunted))
	if(!chase_channel)
		// should be a easy way to make a new channel without making a whole new define, like pianist
		chase_channel = SSsounds.reserve_sound_channel(src) // copied from code\controllers\subsystem\processing\instruments.dm, line 54
	SEND_SOUND(person, sound(chase_music, volume = chase_volume, channel = chase_channel))
	chase_timer = addtimer(CALLBACK(src, PROC_REF(BeginChase)), chase_windup, TIMER_STOPPABLE)

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/BeginChase()
	chasing = TRUE
	chase_timer = addtimer(CALLBACK(src, PROC_REF(ForgetHunted)), chase_duration, TIMER_STOPPABLE)
	if(AIStatus == AI_IDLE)
		toggle_ai(AI_ON)
	MatchSpeed()
	GiveTarget(hunted)

// We check what the speed is of the hunted human, and then update our speed to match theirs, with a slight change, based on chase_speed_ratio
/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/MatchSpeed()
	ChangeMoveToDelayBy(hunted.cached_multiplicative_slowdown * chase_speed_ratio - cached_multiplicative_slowdown)

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/EndHunt()
	OnHuntedDeleted(hunted)
	LoseTarget()

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/OnHuntedDeleted(datum/source)
	SIGNAL_HANDLER
	UnregisterSignal(source, list(COMSIG_PARENT_QDELETING, COMSIG_MOVABLE_PRE_MOVE, COMSIG_LIVING_DEATH))
	SEND_SOUND(source, sound(null, channel = chase_channel))
	deltimer(chase_timer)
	chase_timer = null
	chasing = FALSE
	hunted = null
	ChangeMoveToDelay(initial(move_to_delay))

// The hunt is over for good, either they outlasted it or they died
/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/ForgetHunted()
	SIGNAL_HANDLER
	awareness[hunted.real_name] = 0
	EndHunt()

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/OnHuntedMove(datum/source, atom/newloc)
	SIGNAL_HANDLER
	for(var/obj/effect/lantern_fog/fog in newloc)
		if(!fog.smother)
			INVOKE_ASYNC(src, PROC_REF(FogEscape), source, newloc)
			return COMPONENT_MOVABLE_BLOCK_PRE_MOVE

// I don't want to make running away THAT easy during the hunt, so I made fog tiles act a walls to hunted humans.
// however, to prevent dead ends, if you run into a fog tile, it will start a do_after before teleporting you to another fog tile
/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/FogEscape(mob/living/carbon/human/person, turf/entry)
	if(!do_after(person, fog_escape_time, interaction_key = "lantern_fog_escape"))
		return
	if(person != hunted)
		return
	var/turf/landing = FogEscapeTurf(entry)
	if(!landing)
		return
	person.forceMove(landing)
	FollowEscape(person, landing, "The fog lets you through, but a light is already burning where you stand. He is coming!")

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/FollowEscape(mob/living/carbon/human/person, turf/landing, warning)
	deltimer(follow_timer)
	QDEL_NULL(follow_warning)
	follow_warning = new(landing)
	to_chat(person, span_userdanger(warning))
	can_act = FALSE
	walk(src, 0)
	follow_timer = addtimer(CALLBACK(src, PROC_REF(ArriveEscape), landing), follow_time, TIMER_STOPPABLE)

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/ArriveEscape(turf/landing)
	follow_timer = null
	follow_warning = null
	can_act = TRUE
	if(stat == DEAD || !hunted)
		return
	forceMove(landing)

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/FogEscapeTurf(turf/entry)
	for(var/turf/exit in shuffle(territory.frontier.Copy()))
		if(exit == entry || !(locate(/obj/effect/lantern_fog) in exit))
			continue
		var/list/landings = list()
		for(var/turf/open/near in range(1, exit))
			if(territory.Contains(near) && !near.is_blocked_turf(TRUE))
				landings += near
		if(length(landings))
			return pick(landings)

/obj/effect/temp_visual/lantern_follow
	name = "growing light"
	desc = "Something is about to step out of this light."
	icon = 'icons/effects/effects.dmi'
	icon_state = "zorowarning"
	randomdir = FALSE
	duration = 3 SECONDS
	layer = POINT_LAYER
	light_range = 3
	light_power = 2
	light_color = "#ffb84a"
	var/start_scale = 0.25
	var/spin_steps = 6
	var/spin_per_step = 120

/obj/effect/temp_visual/lantern_follow/Initialize(mapload)
	. = ..()
	transform = matrix() * start_scale
	for(var/i in 1 to spin_steps)
		var/matrix/grown = matrix()
		grown.Scale(start_scale + (1 - start_scale) * i / spin_steps)
		grown.Turn(spin_per_step * i)
		if(i == 1)
			animate(src, transform = grown, time = duration / spin_steps)
		else
			animate(transform = grown, time = duration / spin_steps)

/atom/movable/screen/fullscreen/lantern_eye
	icon = 'ModularLobotomy/_Lobotomyicons/lantern_eye.dmi'
	icon_state = "lantern_eye"
	screen_loc = "CENTER:-16,TOP"
	alpha = 0

/atom/movable/screen/fullscreen/lantern_atmosphere
	icon = 'ModularLobotomy/_Lobotomyicons/lantern_atmosphere.dmi'
	icon_state = "lantern_territory"
	alpha = 0

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/UpdateScreens()
	for(var/mob/living/carbon/human/person in people_in_territory)
		if(person.stat == DEAD)
			ClearScreens(person)
			continue
		var/atom/movable/screen/fullscreen/lantern_atmosphere/atmosphere = person.overlay_fullscreen("lantern_atmosphere", /atom/movable/screen/fullscreen/lantern_atmosphere)
		animate(atmosphere, alpha = 255, time = pulse_interval)
		if(hidden)
			continue
		var/level = awareness[person.real_name]
		var/stage = level >= awareness_max ? eye_stages + 1 : 1 + round(level / awareness_max * eye_stages)
		var/atom/movable/screen/fullscreen/lantern_eye/eye = person.overlay_fullscreen("lantern_eye", /atom/movable/screen/fullscreen/lantern_eye, stage)
		animate(eye, alpha = 255, time = pulse_interval)

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/ClearScreens(mob/living/carbon/human/person)
	person.clear_fullscreen("lantern_eye")
	person.clear_fullscreen("lantern_atmosphere")

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/ClearAllScreens()
	for(var/mob/living/carbon/human/person in GLOB.human_list)
		ClearScreens(person)
