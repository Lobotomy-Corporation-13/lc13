/**
 * Advanced Distortion: Gwyliwr Nos (Night Watcher)
 * Now that I made Papa Bongy as a showcase of advanced distortions's basic functionality,
 * I wanted to make a simple one, that follows my core rules of how to create a well designed distortion.
 * Where it contains 4 core parts:

 * 1. Growing Presence: They should not start out too inconvenient, make them a little bit passive
	so the players can start learning what they are dealing with, before they start getting inconvenienced
	or threatend by it.

 * 2. A Taboo: Some sort of rule that that prevents the players from just bombrushing the distortion and
	killing it right away. However, by dealing with it's puzzle you can weaken this Taboo, making it realistic
	to just kill it. And speaking of which...

 * 3. Investigation: The core part of the advanced distortion that players can interact with.
	Here are some things to keep in mind when designing this part, or at least the core rules I follow:
	a. A single clue should not give out the full solution, but instead you need to combine all of the clues to get the full solution.
	That way, the players can feel like detectives who are sorting out the clues, and coming to some sort of conclusion.
	b. Account for the fact that players will eventually learn how the distortion works, and will bolt directly for clues in future rounds.
	That way make it so gathering the clues has a bit of gameplay or challenge to it. So it doesn't become generic fetch quest. Make sure to tie
	the gameplay or challenge into the distortion's theme!
	c. Ideally, try to make some sort GOT IT moment with the clues. Where after testing out what to do with these clue, you then realize
	that this is what you are supposed to be looking for and start feeling smart for realizing how the system works.

* 4 Exposure and Catharsis: Once the players have solved the puzzle, it should weaken the distortion's Taboo, and make them act more or less
	like a normal foe that can be easily killed. However, this should also open up an opening for the players to complete a second puzzle,
	or just continue the first puzzle in order to allow them to undistort it.

	- Endermage
 */
/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos
	name = "???"
	desc = "A great dark bird, far larger than any bird should be. It watches the street below as if it still owns it."
	icon = 'ModularLobotomy/_Lobotomyicons/gwyliwr_nos.dmi'
	icon_state = "gwyliwr_nos"
	icon_living = "gwyliwr_nos"
	icon_dead = "gwyliwr_nos"
	del_on_death = FALSE
	maxHealth = 4000
	health = 4000
	pixel_x = -32
	base_pixel_x = -32
	gender = MALE
	damage_coeff = list(RED_DAMAGE = 1.2, WHITE_DAMAGE = 0.8, BLACK_DAMAGE = 0.6, PALE_DAMAGE = 1)
	melee_damage_lower = 0
	melee_damage_upper = 0
	faction = list("neutral", "gwyliwr_nos")
	pass_flags = PASSSTRUCTURE
	fear_level = HE_LEVEL
	egoist_names = list("Finist Kuznetsov")
	sin_reward = /obj/item/solidified_sin/pride
	territory_start_size = 40
	territory_stages = list(50, 250, 500)
	territory_cap = 750
	territory_growth_interval = 60 SECONDS
	oddities = list()
	// What kind of state they are in, aloft or visiting
	var/aloft = TRUE
	var/boiler_count = 3
	var/takeoff_timer
	var/gust_radius = 4
	var/gust_stacks = 3
	var/smoke_timer
	var/smoke_rise_time = 10 SECONDS
	var/smoke_rise_per_stage = 5 SECONDS
	var/smoke_duration = 10 SECONDS
	var/crash_time = 0.3 SECONDS
	var/crash_shake_range = 7
	var/letters_to_undistort = 3
	var/undistort_time = 20 SECONDS
	var/undistorting = FALSE
	var/list/frost_suffixes = list("", "_snow1", "_snow2")
	var/list/snowfall_states = list("", "snowfall_calm", "snowfall_blizzard", "snowfall_blizzard", "snow_storm")
	var/list/cold_interval = list(0, 10 SECONDS, 6 SECONDS, 4 SECONDS, 2 SECONDS)
	var/next_cold = 0
	var/reaper_cold_damage = 50
	var/list/fuel_drain = list(0, 1, 2, 3, 4)
	var/list/reaper_interval = list(0, 40 SECONDS, 20 SECONDS, 13 SECONDS, 10 SECONDS)
	var/list/reaper_cap = list(0, 2, 4, 6, 8)
	var/list/crow_cap = list(0, 1, 2, 3, 4)
	var/next_reaper = 0
	var/reaper_range = 3
	var/reaper_spread = 4
	var/reaper_followers = 8
	var/list/issue_pool = list("furnace", "radiator", "generator", "stove", "pump", "heater")
	var/list/location_pool = list("bathhouse", "bakery", "laundry", "workshop", "clinic", "chapel")
	var/current_person
	var/current_issue
	var/current_location
	var/correct_letters = 0
	var/list/letter_texts = list(
		"Dear night watcher, we hope the Nest is treating you well. The %ISSUE% at the %LOCATION% has broken down, and %PERSON% cannot keep warm without it. Could you come by and look at it when you have a moment? We saved you some soup.",
		"Night watcher, we wrote to you before. The %ISSUE% at the %LOCATION% is still broken, and %PERSON% has been sick since it stopped holding the heat in. Nobody here knows how to fix it. Please, just come and look at it.",
		"PLEASE. The %ISSUE% at the %LOCATION% is dead, and %PERSON% is getting worse in the cold. We are burning the chairs. We know you are reading these. COME AND FIX IT. COME HOME.",
	)
	var/list/clipping_editions = list("Morning edition", "Evening edition", "Late edition")
	var/list/clipping_texts = list(
		"neighbors" = "<b>NEIGHBORS</b><br>%PERSON% has not been seen at the bread queue for three days, not since the machine that heated their building gave out. \"Someone used to come round at night with a toolbox and fix whatever broke,\" one neighbor told the Courier. \"The one with the workshop light. Now nobody knows how.\"",
		"relief" = "<b>Y CORP WINTER RELIEF - REPAIR REQUESTS, DISTRICT 25 BACKSTREETS</b><br>Applications received: 41<br>Applications approved: 0<br>Flagged URGENT by neighborhood petition: %PERSON% (heating machine failed, resident now ill)<br>Status: pending review",
		"health" = "<b>DISTRICT 25 HEALTH NOTICE</b><br>Fever and chills are spreading in the northern backstreets, worst wherever a broken %ISSUE% has stopped holding the heat in. The %ISSUE% must be repaired, for any hope of being able to be in %LOCATION%.",
		"classified" = "<b>WANTED</b><br>Anyone who can repair a %ISSUE%. Not a doctor, a MECHANIC. Will pay in noodles or firewood. Ask in the backstreets.<br>\"We used to have someone for this.\"",
		"photo" = "<b>PHOTO</b><br>Snowdrifts at the %LOCATION% reached the windows this week, after the machine that kept it warm went quiet. It used to heat the whole street. \"The only visitors this month were the Middle, leaning on a few folks.\"",
		"postal" = "<b>POSTAL DEAD-LETTER NOTICE</b><br>Letters addressed to \"the night watcher\" from the %LOCATION% are undeliverable. Nearly all of them ask for a repair. Recipient has moved to the Nest. 23 items held.",
	)
	var/next_beg = 0
	var/beg_interval = 30 SECONDS
	var/list/beg_lines = list(
		"Night watcher, please come home...",
		"We saved you some soup... Night watcher...",
		"The boiler on our street went cold... Come and look at it.",
		"You used to knock... Why don't you knock anymore?",
		"We wrote to you... Did you read the letters?",
		"Come down... Just once... Please... Night watcher...",
	)
	var/list/sorry_lines = list(
		"I'm sorry... I'm so sorry... The boilers need fuel...",
		"Forgive me... We can't keep warm without it...",
		"It's so cold... You understand, don't you...?",
		"I don't want to... But the fire is going out...",
		"Please hold still... Just enough to keep the boiler lit...",
	)

/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/Initialize(mapload)
	. = ..()
	if(. == INITIALIZE_HINT_QDEL)
		return
	GoAloft()
	BuildBoilers()
	RollIssue()
	AddComponent(/datum/component/ai_leadership, list(/mob/living/simple_animal/hostile/gwyliwr_reaper/crow), reaper_followers)

// Handling the healing of the distortion's boilers here, just to avoid adding processing to the boilers themselves.
/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/Life()
	. = ..()
	if(!.)
		return
	if(undistorting)
		return
	var/drain = fuel_drain[territory.stage + 1]
	for(var/obj/structure/gwyliwr_boiler/B in owned)
		if(!B.fuel)
			continue
		B.HealAround()
		if(drain)
			B.Burn(drain)
	var/cold_wait = cold_interval[territory.stage + 1]
	if(cold_wait && world.time >= next_cold)
		next_cold = world.time + cold_wait
		ColdTick()
	// We update the turfs that are covered in snow, so as the boilers are move around
	// the areas affected by the snow are updated as soon as possible.
	if(snowfall_states[territory.stage + 1])
		for(var/obj/effect/gwyliwr_snowfall/F in owned)
			ShowSnowfall(F)
	if(world.time >= next_reaper)
		next_reaper = world.time + reaper_interval[territory.stage + 1]
		SpawnReapers()
	if(world.time >= next_beg)
		next_beg = world.time + beg_interval
		Beg()

/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/proc/Beg()
	var/list/reapers = list()
	for(var/mob/living/simple_animal/hostile/gwyliwr_reaper/R in owned)
		if(R.stat != DEAD)
			reapers += R
	if(!length(reapers))
		return
	var/mob/living/simple_animal/hostile/gwyliwr_reaper/speaker = pick(reapers)
	if(speaker.target)
		speaker.say(pick(sorry_lines))
	else
		speaker.say(pick(beg_lines))

// Returns the total number of Reapers, for a specific subtype.
/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/proc/CountAlive(kind)
	var/count = 0
	for(var/mob/living/simple_animal/hostile/gwyliwr_reaper/R in owned)
		if(R.type != kind)
			continue
		if(R.stat == DEAD)
			continue
		count++
	return count

/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/proc/SpawnReapers()
	if(PlayerNearby())
		return
	if(CountAlive(/mob/living/simple_animal/hostile/gwyliwr_reaper) < reaper_cap[territory.stage + 1])
		SpawnReaper(/mob/living/simple_animal/hostile/gwyliwr_reaper)
	if(CountAlive(/mob/living/simple_animal/hostile/gwyliwr_reaper/crow) < crow_cap[territory.stage + 1])
		SpawnReaper(/mob/living/simple_animal/hostile/gwyliwr_reaper/crow)

/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/proc/SpawnReaper(kind)
	var/turf/T = PickReaperSite()
	if(!T)
		return
	var/mob/living/simple_animal/hostile/gwyliwr_reaper/R = new kind(T)
	R.owner = src
	Own(R)

/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/proc/PlayerNearby()
	for(var/mob/living/P in range(reaper_range, src))
		if(P.client)
			return TRUE
	return FALSE

/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/proc/PickReaperSite()
	var/list/sites = list()
	for(var/turf/T in range(reaper_spread, src))
		if(!territory.Contains(T))
			continue
		if(T.is_blocked_turf(TRUE))
			continue
		if(IsWarm(T))
			continue
		sites += T
	if(!length(sites))
		return null
	return pick(sites)

/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/OnStageChange(old_stage, new_stage)
	. = ..()
	var/was_spawning = reaper_interval[old_stage + 1]
	var/now_spawning = reaper_interval[new_stage + 1]
	if(now_spawning && !was_spawning)
		PostClippings()
	if(!snowfall_states[new_stage + 1])
		return
	for(var/turf/T in territory.claimed)
		Snow(T)

/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/OnTurfClaimed(turf/T)
	. = ..()
	if(snowfall_states[territory.stage + 1])
		Snow(T)

/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/proc/Snow(turf/T)
	var/obj/effect/gwyliwr_snowfall/F = locate() in T
	if(!F)
		F = new(T)
		Own(F)
	F.icon_state = snowfall_states[territory.stage + 1]
	ShowSnowfall(F)

/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/proc/ShowSnowfall(obj/effect/gwyliwr_snowfall/F)
	if(IsWarm(get_turf(F)))
		F.alpha = 0
	else
		F.alpha = 255

/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/proc/IsWarm(turf/T)
	for(var/obj/structure/gwyliwr_boiler/B in owned)
		if(!B.fuel)
			continue
		if(get_dist(B, T) <= B.radius)
			return TRUE
	return FALSE

/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/proc/InTheCold(mob/living/L)
	if(L.stat == DEAD)
		return FALSE
	var/turf/T = get_turf(L)
	if(!territory.Contains(T))
		return FALSE
	if(IsWarm(T))
		return FALSE
	return TRUE

/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/proc/DressedForCold(mob/living/carbon/human/H)
	var/obj/item/suit = H.get_item_by_slot(ITEM_SLOT_OCLOTHING)
	if(!suit)
		return FALSE
	if(!suit.cold_protection)
		return FALSE
	var/obj/item/hat = H.get_item_by_slot(ITEM_SLOT_HEAD)
	if(!hat)
		return FALSE
	if(!hat.cold_protection)
		return FALSE
	return TRUE

/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/proc/ColdTick()
	for(var/mob/living/carbon/human/H in GLOB.player_list)
		if(!InTheCold(H))
			continue
		if(H.has_status_effect(/datum/status_effect/warmth))
			continue
		if(DressedForCold(H) && prob(50))
			continue
		GiveCold(H, 1)
	for(var/mob/living/simple_animal/hostile/gwyliwr_reaper/R in owned)
		if(!InTheCold(R))
			continue
		R.deal_damage(reaper_cold_damage, BRUTE, src, attack_type = ATTACK_TYPE_ENVIRONMENT)

/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/proc/GiveCold(mob/living/carbon/human/H, stacks)
	var/datum/status_effect/stacking/cold_exposure/cold = H.has_status_effect(/datum/status_effect/stacking/cold_exposure)
	if(cold)
		cold.add_stacks(stacks)
	else
		H.apply_status_effect(/datum/status_effect/stacking/cold_exposure, stacks - 1)

/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/proc/BuildBoilers()
	for(var/i in 1 to boiler_count)
		var/turf/T = PickBuildSite()
		if(!T)
			return
		var/obj/structure/gwyliwr_boiler/B = new(T)
		B.owner = src
		Own(B)

/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/proc/PickBuildSite()
	var/list/sites = list()
	for(var/turf/T in territory.claimed)
		if(!T.is_blocked_turf(TRUE))
			sites += T
	if(!length(sites))
		return null
	return pick(sites)

// Set them into their flying state, where they should be untargetable to both mouse_opacity = MOUSE_OPACITY_TRANSPARENT, and aloft preventing
// projectiles from hitting them.
/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/proc/GoAloft()
	aloft = TRUE
	icon_state = "gwyliwr_nos_shadow"
	layer = ABOVE_NORMAL_TURF_LAYER
	density = FALSE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	can_act = TRUE
	LoseTarget()

// We move move him to a turf, set their icon to a visible one, with growing snow to show how many correct letters
// have been smoked. Then we set a timer for smoke_duration until they fly back up.
/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/proc/Land(turf/T)
	aloft = FALSE
	can_act = FALSE
	patrol_reset()
	forceMove(T)
	icon_state = "gwyliwr_nos_fly[FrostSuffix()]"
	layer = initial(layer)
	mouse_opacity = initial(mouse_opacity)
	pixel_y = base_pixel_y + 64
	alpha = 0
	animate(src, pixel_y = base_pixel_y, alpha = 255, time = crash_time, easing = QUAD_EASING | EASE_IN)
	SLEEP_CHECK_DEATH(crash_time)
	icon_state = "gwyliwr_nos[FrostSuffix()]"
	density = TRUE
	visible_message(span_userdanger("[src] crashes into the ground!"))
	playsound(src, 'sound/effects/meteorimpact.ogg', 100, TRUE)
	for(var/mob/living/L in range(crash_shake_range, src))
		shake_camera(L, 1 SECONDS, 3)
	for(var/turf/S in range(1, src))
		new /obj/effect/temp_visual/small_smoke/halfsecond(S)
	animate(src, pixel_y = base_pixel_y - 6, time = 1)
	animate(pixel_y = base_pixel_y, time = 3)
	takeoff_timer = addtimer(CALLBACK(src, PROC_REF(TakeOff)), smoke_duration, TIMER_STOPPABLE)

// We are deleting the takeoff_timer here, since if this gets triggered due to taking damage,
// we need to prevent it from triggering again after the duration has passed.
/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/proc/TakeOff()
	deltimer(takeoff_timer)
	RemoveModifier(/datum/dc_change/gwyliwr_smoked)
	QDEL_NULL(particles)
	icon_state = "gwyliwr_nos_fly[FrostSuffix()]"
	density = FALSE
	animate(src, pixel_y = base_pixel_y + 64, alpha = 0, time = 1 SECONDS)
	SLEEP_CHECK_DEATH(1 SECONDS)
	pixel_y = base_pixel_y
	alpha = 255
	GoAloft()

// While they are flying they are immune to bullets, just like /mob/living/simple_animal/hostile/rcorp_abno/easy/better_memories_minion
/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/bullet_act(obj/projectile/P)
	if(aloft)
		return BULLET_ACT_FORCE_PIERCE
	return ..()

// Swipes grab mobs by their turf, ignoring mouse_opacity, so we turn them into a miss while he is flying.
/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/attackby(obj/item/I, mob/living/user, params)
	if(aloft)
		I.SweepMiss(get_turf(src), user)
		return TRUE
	return ..()

/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/proc/ColdGust(atom/center)
	center.visible_message(span_danger("A freezing gust tears through the street!"))
	for(var/mob/living/carbon/human/H in view(gust_radius, center))
		if(!IsWarm(get_turf(H)))
			GiveCold(H, gust_stacks)

// We check if the letter has the correct 3 keywords. If at least one of them is not correct, we empty out the boiler as a punishment.
// However, if it is correct, we start creating smoke, roll a new person/issue/location and then start the timer before he lands.
/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/proc/BurnLetter(obj/item/gwyliwr_letter/L, obj/structure/gwyliwr_boiler/B)
	var/correct = TRUE
	if(!SameWord(L.person, current_person))
		correct = FALSE
	if(!SameWord(L.issue, current_issue))
		correct = FALSE
	if(!SameWord(L.location, current_location))
		correct = FALSE
	qdel(L)
	if(!correct)
		B.visible_message(span_danger("The smoke from [B] turns cold and black, and its window goes dark!"))
		B.fuel = 0
		B.update_icon()
		ColdGust(B)
		return
	B.visible_message(span_notice("The letter catches, and thick smoke pours out of [B], rising straight up into the sky."))
	B.particles = new /particles/smoke/gwyliwr_boiler
	correct_letters++
	if(correct_letters < letters_to_undistort)
		RollIssue()
		PostClippings()
	var/rise_time = smoke_rise_time + smoke_rise_per_stage * territory.stage
	smoke_timer = addtimer(CALLBACK(src, PROC_REF(SmokeDown), B), rise_time, TIMER_STOPPABLE)

// We stop the particles on the boiler, add a armor reduction on the distortion, add the smoke particles to the distortion
// destroy the boiler to start limiting the resources they have and then make it land for a long time. (crash_time)
/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/proc/SmokeDown(obj/structure/gwyliwr_boiler/B)
	smoke_timer = null
	var/turf/T = get_turf(B)
	var/list/spots = list()
	for(var/turf/S in orange(1, B))
		if(!S.is_blocked_turf(TRUE))
			spots += S
	if(length(spots))
		T = pick(spots)
	QDEL_NULL(B.particles)
	qdel(B)
	AddModifier(/datum/dc_change/gwyliwr_smoked)
	particles = new /particles/smoke/gwyliwr_face
	visible_message(span_danger("[src] is dragged down out of the sky by the smoke!"))
	Land(T)
	if(stat == DEAD)
		return
	if(correct_letters >= letters_to_undistort)
		Undistort()

// We flip a toggle on undistorting which will stop all of the normal Life() checks, such as spawning reapers and snow ticks.
/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/proc/Undistort()
	undistorting = TRUE
	deltimer(takeoff_timer)
	territory.paused = TRUE
	QDEL_NULL(particles)
	visible_message(span_notice("The smoke clears from [src]'s face. For the first time in a long while, it looks down at the street, and reads."))
	for(var/mob/living/simple_animal/hostile/gwyliwr_reaper/R in owned)
		qdel(R)
	for(var/obj/effect/gwyliwr_snowfall/F in owned)
		animate(F, alpha = 0, time = undistort_time)
	for(var/obj/structure/gwyliwr_boiler/B in owned)
		animate(B, alpha = 0, time = undistort_time)
	add_filter("gwyliwr_rays", 1, rays_filter(size = 4, color = "#a5d9ff", offset = 0, density = 10, threshold = 0.15))
	transition_filter("gwyliwr_rays", undistort_time, list("size" = 120, "offset" = 90), SINE_EASING | EASE_IN)
	addtimer(CALLBACK(src, PROC_REF(Unmanifest)), undistort_time)

// We check the total number of correct_letters that have been smoked, and based on that we return a string ending to use for the icon_state.
/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/proc/FrostSuffix()
	var/index = min(correct_letters + 1, length(frost_suffixes))
	return frost_suffixes[index]

/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/death(gibbed)
	. = ..()
	animate(src, alpha = 0, time = 5 SECONDS)
	QDEL_IN(src, 5 SECONDS)

/obj/structure/gwyliwr_boiler
	name = "hand-built boiler"
	desc = "A squat boiler of dark blue metal, riveted together by hand and plated in overlapping scales like feathers. Its window glows the pale blue of a watching eye, and the air around it is warm."
	icon = 'ModularLobotomy/_Lobotomyicons/gwyliwr_nos_32.dmi'
	icon_state = "boiler_100"
	anchored = FALSE
	density = TRUE
	resistance_flags = INDESTRUCTIBLE
	drag_slowdown = 2
	light_range = 3
	light_power = 2
	light_color = LIGHT_COLOR_ORANGE
	can_buckle = TRUE
	var/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/owner
	var/fuel = 300
	var/max_fuel = 300
	var/radius = 3
	var/heal_amount = 2
	var/low_fuel = 60
	var/corpse_fuel = 125
	var/feed_time = 2 SECONDS

/obj/structure/gwyliwr_boiler/Destroy()
	owner = null
	return ..()

/obj/structure/gwyliwr_boiler/Move(atom/newloc, direct, glide_size_override)
	if(!owner)
		return ..()
	if(!owner.territory.Contains(newloc))
		return FALSE
	return ..()

/obj/structure/gwyliwr_boiler/examine(mob/user)
	. = ..()
	. += span_notice("It appears to have an opening, just large enough for a Mirage Reaper.")
	if(!fuel)
		. += span_warning("It has gone out, and the metal is cold to the touch.")
	else if(fuel <= low_fuel)
		. += span_warning("Only embers are left, and it knocks as it burns down.")
	else
		var/percent = round(fuel / max_fuel * 100)
		. += span_notice("Its window is [percent]% full.")

/obj/structure/gwyliwr_boiler/attackby(obj/item/I, mob/user, params)
	if(!istype(I, /obj/item/gwyliwr_letter))
		return ..()
	if(!owner)
		return ..()
	var/obj/item/gwyliwr_letter/L = I
	if(!fuel)
		to_chat(user, span_warning("[src] is cold. Nothing would burn in there."))
		return
	if(!L.IsWritten())
		to_chat(user, span_warning("The letter is not finished yet."))
		return
	if(owner.smoke_timer)
		to_chat(user, span_warning("Smoke is already rising to him. Wait for it to clear."))
		return
	if(!owner.aloft)
		to_chat(user, span_warning("Smoke is already rising to him. Wait for it to clear."))
		return
	owner.BurnLetter(L, src)

/obj/structure/gwyliwr_boiler/proc/Burn(amount)
	fuel -= amount
	if(fuel < 0)
		fuel = 0
	update_icon()
	if(!fuel)
		visible_message(span_warning("[src]'s window goes dark."))
		playsound(src, 'sound/machines/crate_close.ogg', 50, TRUE)
	else if(fuel <= low_fuel)
		playsound(src, 'sound/effects/burn.ogg', 30, TRUE)

// If you drag a dead body of a Mirage Reaper on to the boiler, it will qdel them and grant fuel.
// Also, it will create a letter scrap, which can be used to make a letter.
/obj/structure/gwyliwr_boiler/user_buckle_mob(mob/living/M, mob/user, check_loc)
	if(!Adjacent(user))
		return FALSE
	if(!istype(M, /mob/living/simple_animal/hostile/gwyliwr_reaper))
		to_chat(user, span_warning("[src] will only burn the body of a Mirage Reaper."))
		return FALSE
	if(M.stat != DEAD)
		to_chat(user, span_warning("[src] will only burn the body of a Mirage Reaper."))
		return FALSE
	if(!do_after(user, feed_time, target = M))
		return FALSE
	visible_message(span_notice("[user] feeds [M] into [src], and its window flares up."))
	qdel(M)
	playsound(src, 'sound/machines/grill/grillsizzle.ogg', 30, TRUE)
	var/obj/item/stack/gwyliwr_scrap/S = new(get_turf(src))
	S.owner_ref = WEAKREF(owner)
	fuel += corpse_fuel
	if(fuel > max_fuel)
		fuel = max_fuel
	update_icon()
	return FALSE

/obj/structure/gwyliwr_boiler/proc/HealAround()
	for(var/mob/living/carbon/human/H in view(radius, src))
		if(H.stat == DEAD)
			continue
		H.adjustBruteLoss(-heal_amount)
		H.adjustSanityLoss(-heal_amount)
		new /obj/effect/temp_visual/heal(get_turf(H), "#E2ED4A")

/obj/structure/gwyliwr_boiler/update_icon_state()
	var/tenths = CEILING(fuel / max_fuel * 10, 1)
	icon_state = "boiler_[tenths * 10]"
	if(fuel)
		set_light_on(TRUE)
	else
		set_light_on(FALSE)
	return ..()

/mob/living/simple_animal/hostile/gwyliwr_reaper
	name = "Mirage Reaper"
	desc = "A tall figure with the head of a bird, walking out of the snow. Torn paper hangs from its hands."
	icon = 'ModularLobotomy/_Lobotomyicons/teaser_mobs.dmi'
	icon_state = "mirage_reaper"
	icon_living = "mirage_reaper"
	icon_dead = "mirage_reaper_dead"
	maxHealth = 750
	health = 750
	attack_sound = 'sound/creatures/lc13/lovetown/slam.ogg'
	melee_damage_lower = 12
	melee_damage_upper = 18
	melee_damage_type = BLACK_DAMAGE
	move_to_delay = 4
	del_on_death = FALSE
	faction = list("gwyliwr_nos")
	var/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/owner
	var/melt_time = 1 MINUTES

/mob/living/simple_animal/hostile/gwyliwr_reaper/crow
	icon_state = "mirage_reaper_v2"
	icon_living = "mirage_reaper_v2"
	icon_dead = "mirage_reaper_v2_dead"
	move_to_delay = 2.5
	melee_damage_lower = 10
	melee_damage_upper = 14

/mob/living/simple_animal/hostile/gwyliwr_reaper/Destroy()
	owner = null
	return ..()

/mob/living/simple_animal/hostile/gwyliwr_reaper/death(gibbed)
	. = ..()
	addtimer(CALLBACK(src, PROC_REF(Fade)), melt_time)

/mob/living/simple_animal/hostile/gwyliwr_reaper/proc/Fade()
	animate(src, alpha = 0, time = 1 SECONDS)
	QDEL_IN(src, 1 SECONDS)

// Particles are a fun system that I found while looking for a way of making the smoke effects.
// Basically, they are a new path of objects that are are constently spawning and fade out after *lifespan* amount of time.
// White Night uses this system as well, for reference.
/particles/smoke/gwyliwr_boiler
	icon = 'icons/effects/effects.dmi'
	icon_state = "smoke"
	// How many are spawned per tick.
	spawning = 2
	// How many deciseconds does a single particle live for.
	lifespan = 30
	// How many deciseconds does it spend to fade away (aka it would start fading away after 10 deciseconds)
	fade = 20
	color = "#9a9a9a"
	// Where a new particles appear, in pixels from the atom's corner.
	position = generator("box", list(-4, 8), list(4, 12))

/particles/smoke/gwyliwr_face
	icon = 'icons/effects/effects.dmi'
	icon_state = "smoke"
	spawning = 3
	lifespan = 15
	fade = 10
	color = "#111111"
	position = generator("box", list(-24, 14), list(24, 30))
	// how many pixels it moves per tick, as list(x, y). A positive y is up.
	velocity = generator("box", list(-0.5, 0.2), list(0.5, 0.6))
	// added to the velocity every tick. In this case list(0, 0.1) makes it rises slowly and hangs around a spot
	gravity = list(0, 0.1)

/datum/dc_change/gwyliwr_smoked
	additive = TRUE
	potency = 0.5
	damage_type = list(RED_DAMAGE, WHITE_DAMAGE, BLACK_DAMAGE, PALE_DAMAGE)

/obj/effect/gwyliwr_snowfall
	name = "falling snow"
	icon = 'icons/effects/weather_effects.dmi'
	icon_state = "snowfall_calm"
	layer = ABOVE_ALL_MOB_LAYER
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	anchored = TRUE
