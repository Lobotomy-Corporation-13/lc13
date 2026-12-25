/mob/living/simple_animal/hostile/lantern_husk
	name = "husk"
	desc = "A burnt-out shape crawling away from the light. Something human is still inside it."
	icon = 'ModularLobotomy/_Lobotomyicons/lantern_distortion.dmi'
	icon_state = "lantern_husk"
	icon_living = "lantern_husk"
	icon_dead = "lantern_husk_dead"
	maxHealth = 400
	health = 400
	damage_coeff = list(RED_DAMAGE = 1, WHITE_DAMAGE = 1.2, BLACK_DAMAGE = 0.8, PALE_DAMAGE = 1.5)
	melee_damage_lower = 10
	melee_damage_upper = 15
	melee_damage_type = BLACK_DAMAGE
	attack_verb_continuous = "claws"
	attack_verb_simple = "claw"
	attack_sound = 'sound/weapons/slash.ogg'
	stat_attack = HARD_CRIT
	del_on_death = TRUE
	see_in_dark = 7
	var/mob/living/simple_animal/hostile/distortion/advanced/lantern/owner
	var/mob/living/carbon/body
	var/light_threshold = 0.3
	var/light_damage = 40
	var/list/burn_states = list("lantern_husk", "lantern_husk_burn_2", "lantern_husk_burn_5", "lantern_husk_burn_7")

/mob/living/simple_animal/hostile/lantern_husk/Initialize(mapload, mob/living/simple_animal/hostile/distortion/advanced/lantern/lantern, mob/living/carbon/dead)
	. = ..()
	owner = lantern
	body = dead
	if(!body)
		return
	body.forceMove(src)
	if(body.mind)
		body.mind.transfer_to(src, TRUE)
		AddSpell(new /obj/effect/proc_holder/spell/targeted/night_vision)

/mob/living/simple_animal/hostile/lantern_husk/Move(atom/newloc)
	if(owner && !owner.territory.Contains(newloc))
		return FALSE
	return ..()

/mob/living/simple_animal/hostile/lantern_husk/Life()
	. = ..()
	if(!.)
		return
	var/turf/T = get_turf(src)
	if(T.get_lumcount() >= light_threshold)
		InLight(T)

/mob/living/simple_animal/hostile/lantern_husk/proc/InLight(turf/T)
	deal_damage(light_damage, FIRE, src, attack_type = ATTACK_TYPE_SPECIAL)

/mob/living/simple_animal/hostile/lantern_husk/updatehealth()
	. = ..()
	UpdateBurn()

/mob/living/simple_animal/hostile/lantern_husk/proc/UpdateBurn()
	SetBurnStage(1 - health / maxHealth)

// fraction is how burnt away the husk looks, from 0 to 1
/mob/living/simple_animal/hostile/lantern_husk/proc/SetBurnStage(fraction)
	var/stage = clamp(round(fraction * length(burn_states)) + 1, 1, length(burn_states))
	icon_living = burn_states[stage]
	if(stat != DEAD)
		icon_state = icon_living

/mob/living/simple_animal/hostile/lantern_husk/proc/ReleaseBody()
	if(QDELETED(body))
		body = null
		return
	body.forceMove(get_turf(src))
	if(mind)
		mind.transfer_to(body, TRUE)
	body = null

/mob/living/simple_animal/hostile/lantern_husk/death(gibbed)
	ReleaseBody()
	return ..()

/mob/living/simple_animal/hostile/lantern_husk/Destroy()
	ReleaseBody()
	owner = null
	return ..()

/mob/living/simple_animal/hostile/lantern_husk/npc
	desc = "A burnt-out shape hiding from the light. It clutches a scrap of something to its chest."
	damage_coeff = list(RED_DAMAGE = 0, WHITE_DAMAGE = 0, BLACK_DAMAGE = 0, PALE_DAMAGE = 0, BRUTE = 0, FIRE = 0)
	melee_damage_lower = 0
	melee_damage_upper = 0
	var/decay = 0
	var/decay_max = 100
	var/decay_rate = 25
	var/parts_min = 1
	var/parts_max = 2

/mob/living/simple_animal/hostile/lantern_husk/npc/CanAttack(atom/the_target)
	return FALSE

/mob/living/simple_animal/hostile/lantern_husk/npc/InLight(turf/T)
	decay += decay_rate
	playsound(src, 'sound/effects/burn.ogg', 50, TRUE)
	UpdateBurn()
	if(decay >= decay_max)
		Burst()
		return
	var/turf/darkest = T
	for(var/dir in GLOB.cardinals)
		var/turf/near = get_step(T, dir)
		if(near && near.get_lumcount() < darkest.get_lumcount())
			darkest = near
	if(darkest != T)
		Move(darkest, get_dir(T, darkest))

/mob/living/simple_animal/hostile/lantern_husk/npc/UpdateBurn()
	SetBurnStage(decay / decay_max)

// Drops parts still in a faction's queue. Once every part has been made, it drops duplicates of random parts instead.
/mob/living/simple_animal/hostile/lantern_husk/npc/proc/Burst()
	if(!owner)
		qdel(src)
		return
	var/list/waiting = list()
	for(var/datum/lantern_faction/story in owner.factions)
		if(length(story.queue))
			waiting += story
	if(length(waiting))
		var/datum/lantern_faction/chosen = pick(waiting)
		say(pick(chosen.lines))
		for(var/i in 1 to min(rand(parts_min, parts_max), length(chosen.queue)))
			var/part = pick(chosen.queue)
			chosen.queue -= part
			owner.Own(new /obj/item/lantern_fragment(get_turf(src), chosen, part))
	else if(length(owner.factions))
		var/datum/lantern_faction/duplicated = pick(owner.factions)
		say(pick(duplicated.lines))
		for(var/i in 1 to rand(parts_min, parts_max))
			var/part = rand(1, length(duplicated.parts))
			owner.Own(new /obj/item/lantern_fragment(get_turf(src), duplicated, part))
	qdel(src)

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/SpawnHusks()
	if(husk_spawn_cooldown > world.time)
		return
	var/count = 0
	for(var/mob/living/simple_animal/hostile/lantern_husk/npc/husk in owned)
		count++
	if(count >= npc_husk_max)
		return
	var/turf/T = territory.RandomTurf()
	if(T.is_blocked_turf(TRUE) || T.get_lumcount() >= awareness_dark)
		return
	Own(new /mob/living/simple_animal/hostile/lantern_husk/npc(T, src))
	husk_spawn_cooldown = world.time + husk_spawn_cooldown_time
