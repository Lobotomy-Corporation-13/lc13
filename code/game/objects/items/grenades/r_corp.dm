/obj/item/grenade/r_corp
	name = "r-corp red grenade"
	desc = "An anti-abnormality grenade, this weapon excels at damaging abnormalities using the tech from L-Corp. It deals 90% less damage to humans."
	icon_state = "r_corp"
	var/explosion_damage_type = RED_DAMAGE
	var/explosion_damage = 200
	var/explosion_range = 2
	var/carbon_damagemod = 0.1

/obj/item/grenade/r_corp/attack_self(mob/user)
	if(user.mind)
		if(user.mind.has_antag_datum(/datum/antagonist/wizard/arbiter/rcorp))
			to_chat(user, span_notice("You wouldn't stoop so low as to use the weapons of those below you.")) //You are an arbiter not a demoman
			return FALSE
	// Track grenade priming for RCE leaderboard
	if(SSgamedirector.rce_leaderboard)
		SSgamedirector.rce_leaderboard.RecordGrenadePrimed()
	..()

/obj/item/grenade/r_corp/detonate(mob/living/lanced_by)
	var/aThrower = thrower
	. = ..()
	update_mob()
	new /obj/effect/temp_visual/explosion(get_turf(src))
	playsound(loc, 'sound/effects/ordeals/steel/gcorp_boom.ogg', 75, TRUE)
	for(var/mob/living/simple_animal/H in view(explosion_range, src))
		H.deal_damage(explosion_damage, explosion_damage_type, aThrower, attack_type = (ATTACK_TYPE_SPECIAL))
	for(var/mob/living/carbon/C in view(explosion_range, src))
		C.deal_damage(C == aThrower ? explosion_damage * 0.5 : explosion_damage * carbon_damagemod, explosion_damage_type, aThrower, attack_type = (ATTACK_TYPE_SPECIAL))
	qdel(src)

/obj/item/grenade/r_corp/white
	name = "r-corp white grenade"
	icon_state = "r_corp_white"
	explosion_damage_type = WHITE_DAMAGE

/obj/item/grenade/r_corp/black
	name = "r-corp black grenade"
	icon_state = "r_corp_black"
	explosion_damage_type = BLACK_DAMAGE

/obj/item/grenade/r_corp/pale
	name = "r-corp pale grenade"
	icon_state = "r_corp_pale"
	explosion_damage_type = PALE_DAMAGE
	explosion_damage = 150

/obj/item/grenade/r_corp/thumb
	name = "frag grenade"
	desc = "An anti-personnel fragmentation grenade, this weapon is used by the Thumb."
	icon_state = "frag"
	explosion_damage = 200	//Dude if you get hit by this you dumb as fuck
	carbon_damagemod = 1
	det_time = 20


/obj/item/grenade/r_corp/pyro
	name = "r-corp pyro grenade"
	desc = "An incendiary grenade that sets everything ablaze. Highly effective against biological targets."
	icon_state = "r_corp_pyro"
	explosion_damage = 100 // Half the normal damage
	carbon_damagemod = 0.2 // Still reduced damage to humans

/obj/item/grenade/r_corp/pyro/detonate(mob/living/lanced_by)
	var/aThrower = thrower
	. = ..()
	update_mob()
	new /obj/effect/temp_visual/explosion(get_turf(src))
	playsound(loc, 'sound/effects/ordeals/steel/gcorp_boom.ogg', 75, TRUE)

	// Deal RED damage like normal
	for(var/mob/living/simple_animal/H in view(explosion_range, src))
		H.deal_damage(explosion_damage, explosion_damage_type, source = aThrower, attack_type = (ATTACK_TYPE_SPECIAL))
	for(var/mob/living/carbon/C in view(explosion_range, src))
		C.deal_damage(C == aThrower ? explosion_damage * 0.5 : explosion_damage * carbon_damagemod, explosion_damage_type, source = aThrower, attack_type = (ATTACK_TYPE_SPECIAL))

	// Apply burn and create fire
	for(var/turf/T in view(explosion_range, src))
		if(!locate(/obj/effect/turf_fire) in T)
			new /obj/effect/turf_fire(T)
		for(var/mob/living/L in T)
			L.apply_lc_burn(30)

	qdel(src)

/obj/effect/spawner/lootdrop/grenade
	name = "rcorp grenade spawner"
	lootdoubles = FALSE

	loot = list(
			/obj/item/grenade/r_corp = 3,
			/obj/item/grenade/r_corp/white = 3,
			/obj/item/grenade/r_corp/black = 3,
			/obj/item/grenade/r_corp/pale = 1,
		)

/obj/item/grenade/lobotomy
	name = "anti-abnormality red grenade"
	desc = "A modified version of the grenades used by R-Corp's packs, it features a qliphoth deterrance after effect as well as making the abnormalities fragile against their respect damage types."
	var/explosion_damage_type = RED_DAMAGE
	var/explosion_damage = 50
	var/explosion_range = 2
	icon_state = "r_corp"

/obj/item/grenade/lobotomy/detonate(mob/living/lanced_by) //does not do dmg to humans, there's a lot of weird gimmick stuff that relates to taking dmg in facility
	var/aThrower = thrower
	. = ..()
	update_mob()
	new /obj/effect/temp_visual/explosion(get_turf(src))
	playsound(loc, 'sound/effects/ordeals/steel/gcorp_boom.ogg', 75, TRUE)
	for(var/mob/living/simple_animal/H in view(explosion_range, src))
		H.deal_damage(explosion_damage, explosion_damage_type, aThrower, attack_type = (ATTACK_TYPE_SPECIAL))
		switch(explosion_damage_type)
			if(RED_DAMAGE)
				H.apply_lc_red_fragile(5)
			if(WHITE_DAMAGE)
				H.apply_lc_white_fragile(5)
			if(BLACK_DAMAGE)
				H.apply_lc_black_fragile(5)
			if(PALE_DAMAGE)
				H.apply_lc_pale_fragile(5)
		H.apply_status_effect(/datum/status_effect/qliphothoverload)
	qdel(src)

/obj/item/grenade/lobotomy/white
	name = "anti-abnormality white grenade"
	icon_state = "r_corp_white"
	explosion_damage_type = WHITE_DAMAGE

/obj/item/grenade/lobotomy/black
	name = "anti-abnormality black grenade"
	icon_state = "r_corp_black"
	explosion_damage_type = BLACK_DAMAGE

/obj/item/grenade/lobotomy/pale
	name = "anti-abnormality pale grenade"
	icon_state = "r_corp_pale"
	explosion_damage_type = PALE_DAMAGE


/obj/item/grenade/lobotomy/all
	name = "anti-abnormality stun grenade"
	desc = "Grenades that apply both fragile and stun to everything in range."
	icon_state = "r_corp"

/obj/item/grenade/lobotomy/all/detonate(mob/living/lanced_by)
	. = ..()
	update_mob()
	new /obj/effect/temp_visual/explosion(get_turf(src))
	playsound(loc, 'sound/effects/ordeals/steel/gcorp_boom.ogg', 75, TRUE)
	for(var/mob/living/simple_animal/H in view(explosion_range, src))
		H.apply_lc_fragile(5)
		H.apply_status_effect(/datum/status_effect/qliphothoverload)
	qdel(src)


/obj/item/storage/box/lobotomygrenades
	name = "box of grenades"
	desc = "A box, it has a small lobotomy corporation logo on the back."

/obj/item/storage/box/lobotomygrenades/PopulateContents()
	var/static/items_inside = list(
		/obj/item/grenade/lobotomy = 3,
		/obj/item/grenade/lobotomy/white = 3,
		/obj/item/grenade/lobotomy/black = 3,
		/obj/item/grenade/lobotomy/pale = 2)
	generate_items_inside(items_inside,src)


//rcorp impact grenades, need to hit something to detonate and cannot be detonated by hand "normally"
/obj/item/grenade/r_corp/impact
	name = "r-corp red impact grenade"
	desc = "R-Corp's 'improved' heavy version of the standard L-Corp design, cutting down on multiple safety features for instant detonation in the heat of combat."
	icon_state = "impactred"
	throw_range = 2 //You can throw it manually
	carbon_damagemod = 1 //But youll take full damage

/obj/item/grenade/r_corp/impact/attack_self(mob/user)
	return FALSE

/obj/item/grenade/r_corp/impact/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	..()
	// Track grenade priming for RCE leaderboard
	if(SSgamedirector.rce_leaderboard)
		SSgamedirector.rce_leaderboard.RecordGrenadePrimed()
	detonate()

/obj/item/grenade/r_corp/impact/white
	name = "r-corp white impact grenade"
	icon_state = "impactwhite"
	explosion_damage_type = WHITE_DAMAGE

/obj/item/grenade/r_corp/impact/black
	name = "r-corp black impact grenade"
	icon_state = "impactblack"
	explosion_damage_type = BLACK_DAMAGE

/obj/item/grenade/r_corp/impact/pale
	name = "r-corp pale impact grenade"
	desc = "R-Corp's 'improved' heavy version of the standard L-Corp design, cutting down on multiple safety features for instant detonation in the heat of combat. \
	While rare pale impact grenades are considered highly dangerous in the field and responsible for multiple friendly fire catastrophes."
	icon_state = "timeg"
	explosion_damage = 150
	explosion_damage_type = PALE_DAMAGE

/obj/item/storage/box/impactgrenades
	name = "box of impact grenades"
	desc = "A box, it has a small logo on the back which combines the halves of the Lobotomy corporation and R corporation logos."

/obj/item/storage/box/impactgrenades/PopulateContents()
	var/static/items_inside = list(
		/obj/item/grenade/r_corp/impact = 3,
		/obj/item/grenade/r_corp/impact/white = 3,
		/obj/item/grenade/r_corp/impact/black = 3,
		/obj/item/grenade/r_corp/impact/pale = 1)
	generate_items_inside(items_inside,src)

//rcorp smokes, not a subtype of the smoke grenade because of initialize code
/obj/item/grenade/qliphothsmoke
	name = "anti-Abnormality gas grenade"
	desc = "Gas grenades designed by L-Corp and often lended to R-Corp, the near invisible gas released by this grenade gradually weakens abnormalities."
	icon = 'icons/obj/grenade.dmi'
	icon_state = "smokeyellow"
	inhand_icon_state = "smoke"
	slot_flags = ITEM_SLOT_BELT

/obj/item/grenade/qliphothsmoke/detonate(mob/living/lanced_by)
	. = ..()
	update_mob()
	playsound(src, 'sound/effects/smoke.ogg', 50, TRUE, -3)
	var/datum/effect_system/smoke_spread/rca/antiabno/smoke = new
	smoke.set_up(4, src)
	smoke.start()
	qdel(smoke) //And deleted again. Sad really.
	//Since this is a gas grenade you get a strong punishment for being in the immediate 1 tile radius
	for(var/mob/living/M in view(1,src))
		if(iscarbon(M))
			var/mob/living/carbon/C = M
			C.adjustOxyLoss(30)
			C.apply_lc_bleed(25)
			to_chat(C, span_danger("The pressurized gas grenade releases a burst of air next to you, the highly concentrated gas quickly disperses but you can already feel the immediate aftermath."))
		else
			//Due to its absurdly long detonation timer of 10 seconds Im punishing you for being right next to it
			M.apply_status_effect(/datum/status_effect/qliphothoverload)
			M.apply_lc_offense_level_down(50)
			M.apply_lc_defense_level_down(50)
			to_chat(M, span_bolddanger("You feel a sudden burst of air from the grenade as your movement slows down and your body weakens."))
	qdel(src)

