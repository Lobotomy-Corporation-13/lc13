/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/Pulse()
	for(var/mob/living/carbon/victim in view(burn_range, src))
		if(victim.stat == DEAD)
			Ignite(victim)
		else if(ishuman(victim))
			Burn(victim)
	BurnFragments()

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/BurnFragments()
	for(var/obj/item/lantern_fragment/fragment in view(burn_range, src))
		fragment.fire_act()

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/Burn(mob/living/carbon/human/victim)
	var/distance = max(1, get_dist(src, victim))
	var/multiplier = 1
	if(victim.is_blind() || !is_A_facing_B(victim, src))
		multiplier = burn_look_away
	multiplier *= (1 - logo_damage_cut) ** length(logos)
	victim.deal_damage((burn_white - burn_white_falloff * (distance - 1)) * multiplier, WHITE_DAMAGE, src, attack_type = ATTACK_TYPE_SPECIAL)
	if(!length(logos))
		victim.deal_damage((burn_fire - burn_fire_falloff * (distance - 1)) * multiplier, FIRE, src, attack_type = ATTACK_TYPE_SPECIAL)
	if(victim.stat == DEAD)
		Ignite(victim)

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/Ignite(mob/living/carbon/victim)
	var/turf/T = get_turf(victim)
	new /obj/effect/temp_visual/explosion(T)
	playsound(T, 'sound/abnormalities/scorchedgirl/explosion.ogg', 100, FALSE, 10)
	Own(new /mob/living/simple_animal/hostile/lantern_husk(T, src, victim))
