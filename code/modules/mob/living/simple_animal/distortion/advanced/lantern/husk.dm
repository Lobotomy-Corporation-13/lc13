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
	var/backlash_damage = 50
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
		var/datum/action/innate/view_role_rules/lantern_husk/rules = new
		rules.Grant(src)

/mob/living/simple_animal/hostile/lantern_husk/Move(atom/newloc)
	if(owner && !owner.territory.Contains(newloc))
		return FALSE
	return ..()

/mob/living/simple_animal/hostile/lantern_husk/AttackingTarget(atom/attacked_target)
	if(istype(attacked_target, /mob/living/simple_animal/hostile/distortion/advanced/lantern))
		to_chat(src, span_userdanger("The light sears you as you reach for it!"))
		deal_damage(backlash_damage, RED_DAMAGE, attacked_target, attack_type = ATTACK_TYPE_SPECIAL)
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
	if(owner)
		owner.revive_cooldowns[body.real_name] = world.time + owner.revive_cooldown_time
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

/mob/living/simple_animal/hostile/lantern_husk/npc/proc/Burst()
	var/list/wanted = list()
	if(owner)
		for(var/datum/lantern_faction/story in owner.factions)
			if(!owner.HoldsFaction(story))
				wanted += story
	if(length(wanted))
		var/datum/lantern_faction/chosen = pick(wanted)
		say(pick(chosen.lines))
		for(var/i in 1 to rand(parts_min, parts_max))
			owner.Own(new /obj/item/lantern_fragment(get_turf(src), chosen))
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

/datum/action/innate/view_role_rules/lantern_husk
	name = "View Husk Rules"
	desc = "What happened to you, and how to play as a husk."
	rules_title = "You are a Husk!"
	accent_color = "#4972a1"
	window_name = "lantern_husk_rules"
	window_size = "620x560"

// Styled after the antagonist info windows of /tg/station
/datum/action/innate/view_role_rules/lantern_husk/get_rules_content()
	return {"
		<style>
			body { background-color: #252525; color: #ffffff; font-family: Verdana, sans-serif; font-size: 12px; padding: 12px; }
			h1 { color: #db2828; font-size: 20px; border-bottom: none; margin: 0 0 8px 0; padding: 0; }
			h2 { color: #ffffff; font-size: 14px; border-bottom: 2px solid [accent_color]; padding-bottom: 4px; margin: 0 0 8px 0; }
			.section { background-color: #2a2a2a; border-left: none; padding: 8px 12px; }
		</style>
		<p>You are the <span class='good'>same human as before</span>, only weakened by the distortion.</p>
		<div class='section'>
			<h2>Your Mind</h2>
			<p><span class='highlight'>Your mind is unaltered.</span> You keep your memories, your loyalties and your goals.</p>
		</div>
		<div class='section'>
			<h2>Rules</h2>
			<ul>
				<li>You do not serve the Distortion.</li>
				<li>You have no reason to turn on the people you were working with.</li>
			</ul>
		</div>
		<div class='section'>
			<h2>Abilities and Weaknesses</h2>
			<ul>
				<li>You can claw at things, and you can see in the dark.</li>
				<li><span class='warning'>Light burns you.</span> Stay in the dark.</li>
				<li>You cannot leave the Distortion's territory.</li>
				<li><span class='warning'>You cannot attack the Distortion.</span> Trying to hurts you instead.</li>
			</ul>
		</div>
		<div class='section'>
			<h2>Your Body</h2>
			<p>Your body is held inside of you. If the husk dies, your body drops where it fell and you return to it,
			still dead until someone revives you.</p>
		</div>
	"}
