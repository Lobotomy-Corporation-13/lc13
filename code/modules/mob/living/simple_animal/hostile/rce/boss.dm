/mob/living/simple_animal/hostile/megafauna/xcorp_heart
	name = "Heart of Greed"
	desc = "The nexus of unchecked desire."
	icon = 'ModularLobotomy/_Lobotomyicons/rce96x96.dmi'
	icon_state = ""
	//stop_automated_movement = 1
	stop_automated_movement_when_pulled = 1
	wander = FALSE
	health = 5000
	maxHealth = 5000
	vision_range = 13
	pixel_x = -32
	base_pixel_x = -32
	pixel_y = -16
	base_pixel_y = -16
	ranged_cooldown_time = 5
	ranged = TRUE
	gps_name = "Thumping Signal"
	movement_type = GROUND
	faction = list("enemy", "hostile")
	melee_damage_type = PALE_DAMAGE
	melee_damage_lower = 5
	melee_damage_upper = 20
	can_act = FALSE
	//Used for offset of BloodBeam effect
	var/beam_radius = 9
	//If currently Channeling dont move dummy.
	var/channeling = 0

	var/attack_cycle = 0
	var/obj/projectile/proj_type = /obj/projectile/boneshards

	//A list for tracking the minions
	var/list/signal_tracker = list()

/mob/living/simple_animal/hostile/megafauna/xcorp_heart/Initialize()
	. = ..()
	addtimer(CALLBACK(src, PROC_REF(BecomeReal)), 5)
	return INITIALIZE_HINT_LATELOAD

/mob/living/simple_animal/hostile/megafauna/xcorp_heart/LateInitialize()
	. = ..()
	SSgamedirector.RegisterHeart(src)

/mob/living/simple_animal/hostile/megafauna/xcorp_heart/Move()
	return FALSE

/mob/living/simple_animal/hostile/megafauna/xcorp_heart/death()
	. = ..()
	DeathAnimation()

/mob/living/simple_animal/hostile/megafauna/xcorp_heart/Destroy()
	var/turf/blood_spot = get_turf(src)
	if(blood_spot)
		new /obj/effect/bloodspawner(blood_spot)
	for(var/mob/living/memory in signal_tracker)
		UnregisterSignal(memory,COMSIG_PARENT_QDELETING)
	signal_tracker.Cut()
	return ..()

/mob/living/simple_animal/hostile/megafauna/xcorp_heart/can_be_pulled(user, grab_state, force)
	return FALSE

/mob/living/simple_animal/hostile/megafauna/xcorp_heart/AttackingTarget(atom/attacked_target)
	if(!can_act && !client)
		return
	if(!target)
		GiveTarget(attacked_target)
	if(!isliving(attacked_target) && !ismecha(attacked_target))
		say("BASH")
		return ..()
	return OpenFire()

/mob/living/simple_animal/hostile/megafauna/xcorp_heart/OpenFire()
	if(!can_act)
		return FALSE
	if(ranged_cooldown > world.time)
		return
	ranged_cooldown = world.time + ranged_cooldown_time
	AbilityRoulette(target)
	return

/mob/living/simple_animal/hostile/megafauna/xcorp_heart/proc/AbilityRoulette(trg = target)
	if(!trg)
		return
	can_act = FALSE
	if(do_after(src, 2, target = src))
		switch(attack_cycle)
			//Attempt to spawn some pins
			if(-INFINITY to 3)
				RangedBasic(trg)
			if(4)
				SummonAndSleep()
				attack_cycle++
				return
			if(5)
				BloodBeam()
			else
				attack_cycle = 0

	can_act = TRUE
	attack_cycle++

/*-------\
|BEHAVIOR|
\-------*/
/mob/living/simple_animal/hostile/megafauna/xcorp_heart/proc/BecomeReal()
	new /obj/effect/temp_visual/rapid_splash(get_turf(src))
	playsound(src, 'sound/creatures/narsie_rises.ogg',  75, 1)
	flick("heart_intro",src)
	icon_state = "heart"
	SLEEP_CHECK_DEATH(13)
	BeatingAnimation()
	SLEEP_CHECK_DEATH(5)
	can_act = TRUE
	icon_state = "heart"

/*-----\
|VISUAL|
\-----*/
/mob/living/simple_animal/hostile/megafauna/xcorp_heart/proc/BeatingAnimation()
	var/turf/our_turf = get_turf(src)
	if(!our_turf)
		return
	var/obj/effect/temp_visual/decoy/D = new(get_turf(src), src)
	animate(D, alpha = 0, transform = matrix()*1.4, time = 5)
	playsound(src, 'sound/abnormalities/armyinblack/black_heartbeat.ogg',  75, 1)

/mob/living/simple_animal/hostile/megafauna/xcorp_heart/proc/DeathAnimation()
	can_act = FALSE
	playsound(src, 'sound/machines/clockcult/ark_deathrattle.ogg',  75, 1)
	do_shaky_animation(2)
	QDEL_IN(src, 10)

/*--------\
|ABILITIES|
\--------*/
/mob/living/simple_animal/hostile/megafauna/xcorp_heart/proc/RangedBasic(mob/living/trg)
	if(!trg)
		return
	BeatingAnimation()
	var/attack_charges = 5
	var/attack_angle = Get_Angle(src, trg)
	for(var/cycle = 1 to attack_charges)
		if(!do_after(src, 5, target = src))
			break
		if(!trg)
			trg = FindTarget()
			if(!trg)
				break
			attack_angle = Get_Angle(src, trg)
			continue
		playsound(src, 'sound/abnormalities/armyinblack/black_heartbeat.ogg',  75, 1)
		for(var/iteration = 1 to 4)
			var/obj/projectile/new_pin = DeferProjectile(proj_type, trg, get_turf(src), 8 + iteration)
			new_pin.set_angle(WRAP(attack_angle + rand(-30,30), 0 ,360))

	do_after(src, 8, target = src)

/mob/living/simple_animal/hostile/megafauna/xcorp_heart/proc/BloodBeam()
	new /obj/effect/moving_point/xcorp_bloodbeam(locate(x + beam_radius,y - round(beam_radius/2) ,z), TRUE, src)

/*
* Summon enemies and become immortal until they are slain
*/
/mob/living/simple_animal/hostile/megafauna/xcorp_heart/proc/SummonAndSleep()
	var/list/places = list()
	places += SurroundTarget(src, 2)
	var/amt = length(places)
	if(amt < 5)
		return FALSE
	color = "grey"
	can_act = FALSE
	playsound(src, 'sound/magic/exit_blood.ogg',  75, 1)
	ChangeResistances(list(RED_DAMAGE = 0, WHITE_DAMAGE = 0, BLACK_DAMAGE = 0, PALE_DAMAGE = 0))
	for(var/I = 1 to 5)
		var/spawn_location = pick_n_take(places)
		SpawnMinion(spawn_location)

	//Spawning and summoning
/mob/living/simple_animal/hostile/megafauna/xcorp_heart/proc/SpawnMinion(turf/spawn_turf)
	var/mob/living/simple_animal/hostile/greed/spawningmonster = new(spawn_turf)
	RegisterSignal(spawningmonster, COMSIG_PARENT_QDELETING, PROC_REF(MinionSlain))
	signal_tracker += spawningmonster
	return spawningmonster

/mob/living/simple_animal/hostile/megafauna/xcorp_heart/proc/MinionSlain(mob/living/L)
	SIGNAL_HANDLER
	signal_tracker -= L
	UnregisterSignal(L,COMSIG_PARENT_QDELETING)
	playsound(src, 'sound/effects/curse5.ogg',  50, 1)
	if(!length(signal_tracker))
		Awaken()

/mob/living/simple_animal/hostile/megafauna/xcorp_heart/proc/Awaken()
	BeatingAnimation()
	color = null
	ChangeResistances(list(RED_DAMAGE = 1, WHITE_DAMAGE = 1, BLACK_DAMAGE = 1, PALE_DAMAGE = 1))
	playsound(src, 'sound/effects/wounds/pierce2.ogg',  75, 1)
	can_act = TRUE

/*------\
|EFFECTS|
\-------/
* This bloodbeam being specialized to the boss
* makes it able to access RVP without having
* to use static variable. -IP
*/
/obj/effect/moving_point/xcorp_bloodbeam
	name = "blood beam end"
	icon = 'icons/obj/projectiles.dmi'
	icon_state = "smoke"
	color = "RED"
	movement_type = FLYING|PHASING
	speed = 3
	max_steps = 75
	steps_till_turn = 9
	var/obj/effect/ebeam/current_beam
	//Currently not modified to use with structures.
	var/mob/living/beam_source

/obj/effect/moving_point/xcorp_bloodbeam/Initialize(mapload, move_on_init = TRUE, atom/new_beam_source)
	. = ..()
	if(!new_beam_source)
		return INITIALIZE_HINT_QDEL
	beam_source = new_beam_source

/obj/effect/moving_point/xcorp_bloodbeam/Destroy()
	QDEL_NULL(current_beam)
	beam_source = null
	return ..()

/obj/effect/moving_point/xcorp_bloodbeam/MovementEffect()
	say("[steps]")
	if(QDELETED(src))
		return
	if(QDELETED(beam_source))
		return
	var/beam_dir = get_dir(beam_source,src)

	var/turf/user_turf = get_turf(src)
	var/turf/master_turf = get_turf(beam_source)
	if(!user_turf || !master_turf)
		return
	var/turf/last_turf = master_turf
	for(var/turf/T in getline(master_turf,user_turf))
		last_turf = T
		if(T.density)
			break
		//TODO replace this with reusable visuals
		new /obj/effect/turf_fire/blood(T)
		var/check_amt = 10
		var/break_early = FALSE
		for(var/obj/O in T)
			if(check_amt <= 0)
				break
			check_amt--
			if(O.density)
				O.take_damage(40, BLACK_DAMAGE, TRUE, beam_dir)
				break_early = TRUE
		if(break_early)
			break

	RestartBeam(last_turf)
	return ..()

/obj/effect/moving_point/xcorp_bloodbeam/proc/RestartBeam(turf/end_turf)
	QDEL_NULL(current_beam)
	if(!end_turf)
		return
	current_beam = beam_source.Beam(end_turf, icon_state="blood_beam", time = speed + 1, maxdistance = 20, beam_type = /obj/effect/ebeam/blood)

//Cheap but using fire makes sense
/obj/effect/turf_fire/blood
	icon = 'icons/obj/projectiles.dmi'
	icon_state = "smoke"
	color = "RED"
	alpha = 40
	//We want it to be put out as soon as possible
	burn_time = 4
	fire_damage = 40
	var/damage_type =  BLACK_DAMAGE

/obj/effect/turf_fire/blood/DoDamage(mob/living/fuel)
	if(istype(fuel,/mob/living/simple_animal/hostile/megafauna/xcorp_heart))
		return
	fuel.deal_damage(fire_damage, damage_type, src, attack_type = (ATTACK_TYPE_ENVIRONMENT))
	return TRUE
