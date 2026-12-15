/obj/item/ego_weapon/city/rabbit_blade
	name = "high-frequency combat blade"
	desc = "A high-frequency combat blade made for use against abnormalities and other threats in Lobotomy Corporation and the outskirts."
	icon_state = "rabbitblade"
	inhand_icon_state = "rabbit_katana"
	lefthand_file = 'icons/mob/inhands/weapons/swords_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/swords_righthand.dmi'
	force = 35
	throwforce = 24
	hitsound = 'sound/weapons/bladeslice.ogg'
	attack_verb_continuous = list("stabs", "slices")
	attack_verb_simple = list("stab", "slice")
	attribute_requirements = list(
		FORTITUDE_ATTRIBUTE = 55,
		PRUDENCE_ATTRIBUTE = 55,
		TEMPERANCE_ATTRIBUTE = 55,
		JUSTICE_ATTRIBUTE = 55,
	)
	var/rcorp_buff = 0

/obj/item/ego_weapon/city/rabbit_blade/Initialize()
	if(SSmaptype.maptype == "rcorp")
		rcorp_buff = 20
		force += rcorp_buff
	return ..()

/obj/item/ego_weapon/city/rabbit_blade/attack(mob/living/target, mob/living/user)
	if(user.mind)
		if(user.mind.has_antag_datum(/datum/antagonist/wizard/arbiter/rcorp))
			to_chat(user, span_notice("You wouldn't stoop so low as to use the weapons of those below you.")) //You are a arbiter not a homeless man with a knife
			return FALSE
	..()

/obj/item/ego_weapon/city/rabbit_blade/attack_obj(obj/target, mob/living/user)
	if(user.mind)
		if(user.mind.has_antag_datum(/datum/antagonist/wizard/arbiter/rcorp))
			to_chat(user, span_notice("You wouldn't stoop so low as to use the weapons of those below you.")) //You are a arbiter not a homeless man with a knife
			return FALSE
	..()

/obj/item/ego_weapon/city/rabbit_blade/attack_self(mob/living/user)
	switch(damtype)
		if(RED_DAMAGE)
			damtype = WHITE_DAMAGE
		if(WHITE_DAMAGE)
			damtype = BLACK_DAMAGE
			force = rcorp_buff + 30
		if(BLACK_DAMAGE)
			damtype = PALE_DAMAGE
			force = rcorp_buff + 25
		if(PALE_DAMAGE)
			damtype = RED_DAMAGE
			force = rcorp_buff + 35
	to_chat(user, span_notice("\The [src] will now deal [damtype] damage."))
	playsound(src, 'sound/items/screwdriver2.ogg', 50, TRUE)

//Command Sabre
/obj/item/ego_weapon/city/rabbit_blade/command
	name = "R-corp command sabre"
	desc = "A stronger rcorp blade made for the ground commander."
	icon_state = "rcorp_sabre"
	inhand_icon_state = "multiverse"
	lefthand_file = 'icons/mob/inhands/weapons/swords_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/swords_righthand.dmi'
	force = 50
	attribute_requirements = list(
							FORTITUDE_ATTRIBUTE = 100,
							PRUDENCE_ATTRIBUTE = 100,
							TEMPERANCE_ATTRIBUTE = 0,
							JUSTICE_ATTRIBUTE = 100
							)

/obj/item/ego_weapon/city/rabbit_blade/command/attack_self(mob/living/user)
	switch(damtype)
		if(RED_DAMAGE)
			damtype = WHITE_DAMAGE
		if(WHITE_DAMAGE)
			damtype = BLACK_DAMAGE
		if(BLACK_DAMAGE)
			damtype = PALE_DAMAGE
		if(PALE_DAMAGE)
			damtype = RED_DAMAGE
	to_chat(user, span_notice("\The [src] will now deal [damtype] damage."))
	playsound(src, 'sound/items/screwdriver2.ogg', 50, TRUE)


//Reindeer staves
/obj/item/ego_weapon/city/reindeer
	name = "R-corp reindeer staff"
	desc = "A staff used by the reindeer team. The ranged attack does black damage."
	icon_state = "rcorp_staff"
	inhand_icon_state = "staffofstorms"
	lefthand_file = 'icons/mob/inhands/weapons/staves_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/staves_righthand.dmi'
	force = 40
	damtype = WHITE_DAMAGE

	attribute_requirements = list(
							FORTITUDE_ATTRIBUTE = 60,
							PRUDENCE_ATTRIBUTE = 60,
							TEMPERANCE_ATTRIBUTE = 60,
							JUSTICE_ATTRIBUTE = 60
							)
	var/ranged_cooldown
	var/ranged_cooldown_time = 1.3 SECONDS

/obj/item/ego_weapon/city/reindeer/attack(mob/living/target, mob/living/user)
	if(user.mind)
		if(user.mind.has_antag_datum(/datum/antagonist/wizard/arbiter/rcorp)) //You are a arbiter not a mentally unstable supersoldier
			return FALSE
	..()

/obj/item/ego_weapon/city/reindeer/attack_obj(obj/target, mob/living/user)
	if(user.mind)
		if(user.mind.has_antag_datum(/datum/antagonist/wizard/arbiter/rcorp)) //You are a arbiter not a mentally unstable supersoldier
			return FALSE
	..()

/obj/item/ego_weapon/city/reindeer/afterattack(atom/A, mob/living/user, proximity_flag, params)
	if(ranged_cooldown > world.time)
		return
	if(!CanUseEgo(user))
		return
	if(user.mind)
		if(user.mind.has_antag_datum(/datum/antagonist/wizard/arbiter/rcorp))
			to_chat(user, span_notice("You wouldn't stoop so low as to use the weapons of those below you.")) //You are a arbiter not a mentally unstable supersoldier
			return FALSE
	var/turf/target_turf = get_turf(A)
	if(!istype(target_turf))
		return
	if((get_dist(user, target_turf) < 2) || (get_dist(user, target_turf) > 5))
		return
	..()
	ranged_cooldown = world.time + ranged_cooldown_time
	playsound(target_turf, 'sound/weapons/pulse.ogg', 50, TRUE)
	for(var/turf/open/T in range(target_turf, 0))
		new /obj/effect/temp_visual/smash1(T)
		user.HurtInTurf(T, list(), force, BLACK_DAMAGE, attack_type = (ATTACK_TYPE_SPECIAL))

/obj/item/ego_weapon/city/reindeer/captain
	name = "R-corp reindeer captain staff"
	icon_state = "rcorp_captainstaff"
	force = 60
	attribute_requirements = list(
							FORTITUDE_ATTRIBUTE = 80,
							PRUDENCE_ATTRIBUTE = 80,
							TEMPERANCE_ATTRIBUTE = 80,
							JUSTICE_ATTRIBUTE = 80
							)


//Shitty Raven Dagger
/obj/item/ego_weapon/city/rabbit_blade/raven
	name = "R-corp raven dagger"
	attribute_requirements = list(
							FORTITUDE_ATTRIBUTE = 40,
							PRUDENCE_ATTRIBUTE = 40,
							TEMPERANCE_ATTRIBUTE = 40,
							JUSTICE_ATTRIBUTE = 40
							)


//Rcorp Guns

/obj/item/gun/energy/e_gun/rabbit
	name = "R-Corporation R-3000 'Mark 2'"
	desc = "An energy gun produced specifically to suppress threats within Lobotomy Corporation, it has four firing modes to switch between."
	icon = 'ModularLobotomy/_Lobotomyicons/lc13_weapons.dmi'
	icon_state = "rabbit"
	inhand_icon_state = "rabbit4"
	cell_type = /obj/item/stock_parts/cell/infinite
	ammo_type = list(
		/obj/item/ammo_casing/energy/laser/red,
		/obj/item/ammo_casing/energy/laser/white,
		/obj/item/ammo_casing/energy/laser/black,
		/obj/item/ammo_casing/energy/laser/pale
		)
	can_charge = FALSE
	weapon_weight = WEAPON_HEAVY // No dual wielding
	pin = /obj/item/firing_pin/implant/mindshield
	//None of these fucking guys can use Rcorp guns
	var/list/banned_roles = list("Raven Squad Captain", "Reindeer Squad Captain","Rhino Squad Captain",
		"R-Corp Berserker Reindeer","R-Corp Medical Reindeer","R-Corp Gunner Rhino","R-Corp Hammer Rhino","R-Corp Scout Raven","R-Corp Support Raven",
		"R-Corp Roadrunner", "Roadrunner Squad Leader")

/obj/item/gun/energy/e_gun/rabbit/Initialize()
	. = ..()
	AddComponent(/datum/component/automatic_fire, 0.16 SECONDS)


/obj/item/gun/energy/e_gun/rabbit/process_fire(atom/target, mob/living/user, message, params, zone_override, bonus_spread)
	if(user.mind)
		if(user.mind.assigned_role in banned_roles)
			to_chat(user, span_notice("You are not trained to use Rcorp firearms!"))
			return FALSE
		if(user.mind.has_antag_datum(/datum/antagonist/wizard/arbiter/rcorp))
			to_chat(user, span_notice("You wouldn't stoop so low as to use the weapons of those below you.")) //You are a arbiter not a crazed gunman
			return FALSE
	..()

/obj/item/gun/energy/e_gun/rabbit/captain
	name = "R-Corporation R-4000 'Mark 3'"
	desc = "An energy gun produced especially for the rabbit captain. This weapon can be fired with one hand."
	icon = 'ModularLobotomy/_Lobotomyicons/rcorp_weapons.dmi'
	icon_state = "rabbitcaptain"
	inhand_icon_state = "rabbith1"
	weapon_weight = WEAPON_LIGHT
	pin = /obj/item/firing_pin

//you really shouldn't be having this as a spawned in rabbit
/obj/item/gun/energy/e_gun/rabbit/nopin
	name = "R-Corporation R-2800 'Mark 1'"
	desc = "An energy gun produced specifically to suppress threats with a variety of damage types. This one is an older model, and only has 3 modes."
	ammo_type = list(
		/obj/item/ammo_casing/energy/laser/red,
		/obj/item/ammo_casing/energy/laser/white,
		/obj/item/ammo_casing/energy/laser/black
		)
	pin = /obj/item/firing_pin

/obj/item/gun/energy/e_gun/rabbit/minigun
	name = "R-Corporation X-15 Minigun"
	desc = "An energy machinegun that is extremely heavy, and fires bullets extremely quickly."
	icon = 'ModularLobotomy/_Lobotomyicons/rcorp_weapons.dmi'
	icon_state = "rabbitmachinegun"
	ammo_type = list(
		/obj/item/ammo_casing/energy/laser/red,
		)
	pin = /obj/item/firing_pin
	projectile_damage_multiplier = 0.4
	item_flags = SLOWS_WHILE_IN_HAND
	fire_delay = 0
	drag_slowdown = 3
	slowdown = 2

/obj/item/gun/energy/e_gun/rabbit/minigun/Initialize()
	. = ..()
	AddComponent(/datum/component/automatic_fire, 0.05 SECONDS)

/obj/item/gun/energy/e_gun/rabbit/minigun/tricolor
	name = "R-Corporation R-3500 Minigun"
	desc = "An energy machinegun that is extremely heavy, and fires bullets extremely quickly."
	icon = 'ModularLobotomy/_Lobotomyicons/rcorp_weapons.dmi'
	icon_state = "trimachinegun"
	projectile_damage_multiplier = 0.7
	ammo_type = list(
		/obj/item/ammo_casing/energy/laser/red/iff,
		/obj/item/ammo_casing/energy/laser/white/iff,
		/obj/item/ammo_casing/energy/laser/black/iff
		)

/obj/item/ego_weapon/city/rabbit_rush
	name = "rush dagger"
	desc = "A high-frequency combat blade made for use against abnormalities and other threats in Lobotomy Corporation and the outskirts. This only has one mode"
	special = "Use in hand to activate teleport mode. Click on a target in teleport mode to do a teleport attack."
	icon = 'ModularLobotomy/_Lobotomyicons/rcorp_weapons.dmi'
	icon_state = "rabbitdash"
	inhand_icon_state = "rabbit_katana"
	lefthand_file = 'icons/mob/inhands/weapons/swords_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/swords_righthand.dmi'
	force = 20
	throwforce = 24
	damtype = PALE_DAMAGE

	hitsound = 'sound/weapons/bladeslice.ogg'
	attack_verb_continuous = list("stabs", "slices")
	attack_verb_simple = list("stab", "slice")
	attribute_requirements = list(
							FORTITUDE_ATTRIBUTE = 55,
							PRUDENCE_ATTRIBUTE = 55,
							TEMPERANCE_ATTRIBUTE = 55,
							JUSTICE_ATTRIBUTE = 55
							)
	var/teleporting
	var/rcorp_buff = 0

/obj/item/ego_weapon/city/rabbit_rush/Initialize()
	if(SSmaptype.maptype == "rcorp")
		rcorp_buff = 20
		force += rcorp_buff
	return ..()

/obj/item/ego_weapon/city/rabbit_rush/attack(mob/living/target, mob/living/user)
	if(user.mind)
		if(user.mind.has_antag_datum(/datum/antagonist/wizard/arbiter/rcorp)) //You are a arbiter not a homeless man with a knife
			return FALSE
	..()

/obj/item/ego_weapon/city/rabbit_rush/attack_obj(obj/target, mob/living/user)
	if(user.mind)
		if(user.mind.has_antag_datum(/datum/antagonist/wizard/arbiter/rcorp)) //You are a arbiter not a homeless man with a knife
			return FALSE
	..()

/obj/item/ego_weapon/city/rabbit_rush/attack_self(mob/user)
	if(!CanUseEgo(user))
		return
	if(!do_after(user, 10, src))
		return
	if(teleporting)
		teleporting = FALSE
		to_chat(user,span_warning("You disable teleport."))
	else
		teleporting = TRUE
		to_chat(user,span_warning("You prepare to teleport."))

/obj/item/ego_weapon/city/rabbit_rush/afterattack(atom/A, mob/living/user, proximity_flag, params)
	var/turf/target_turf = get_turf(A)
	if(user.mind)
		if(user.mind.has_antag_datum(/datum/antagonist/wizard/arbiter/rcorp))
			to_chat(user, span_notice("You wouldn't stoop so low as to use the weapons of those below you.")) //You are a arbiter not a methed up knife freak
			return FALSE
	if(!istype(target_turf))
		return
	if(get_dist(user, target_turf) < 2)
		return
	..()

	//Are you currently trying to teleport?
	if(!teleporting)
		return

	var/targetfound
	playsound(target_turf, 'sound/weapons/rapierhit.ogg', 100, TRUE)
	if(LAZYLEN(user.HurtInTurf(target_turf, list(), force*2, PALE_DAMAGE, attack_type = (ATTACK_TYPE_MELEE | ATTACK_TYPE_SPECIAL))))
		targetfound = TRUE
	//So you can't fucking teleport into a place where you are immune to all damage
	if(!targetfound)
		to_chat(user,span_warning("No target found!"))
		return

	new /obj/effect/temp_visual/kinetic_blast(target_turf)

	//actually teleport
	var/list/teleport_targets = list()
	for(var/turf/open/Y in orange(1, target_turf))
		teleport_targets+=Y
	if(!LAZYLEN(teleport_targets))
		to_chat(user,span_warning("Failed to Teleport!"))
		return

	new /obj/effect/temp_visual/guardian/phase (get_turf(user))
	user.forceMove(pick(teleport_targets))

	//set all to 0
	teleporting = FALSE

/obj/item/ego_weapon/city/ratcrop //TF2 disciplinary action but for a rcorp medic
	name = "R-Corp Hunting Crop"
	desc = "Often laughed off as a relic of the smoke war the swagger stick practice was quickly abandoned by many packs, \
	however it may still be found rarely used by more 'exotic' packs which will swear by the effectiveness of a carrot and stick to motivate a animal."
	special = "Attack a ally to heal 20% of their sanity and buff their speed and resists, the buff has a cooldown of 5 seconds"
	//placeholder icon
	icon = 'icons/obj/items_and_weapons.dmi'
	icon_state = "classic_baton"
	inhand_icon_state = "classic_baton"
	attack_verb_continuous = list("motivates", "encourages", "urges", "disciplines")
	attack_verb_simple = list("motivate", "encourage", "urge", "discipline")
	hitsound = 'sound/weapons/whip.ogg'
	force = 30 //Low damage since you hit allies and some dont have armor, to compensate it gets attack speed
	attack_speed = 0.5
	var/defense_buff = 0.8
	var/sanityhealmult = 0.2 //20% of target SP
	var/timer = 5 SECONDS
	var/timerleft = 0
	var/list/banned_roles = list("R-Corp Overwatch Rooster", "R-Corp Breaching Rooster","Rooster Squad Leader",
		"R-Corp Raccoon Spy", "R-Corp Raccoon Sniper", "Raccoon Squad Leader",
		"R-Corp Roadrunner", "Roadrunner Squad Leader",
		"R-Corp Forlorn Rat", )

/obj/item/ego_weapon/city/ratcrop/attack(mob/living/target, mob/living/user)
	if(ishuman(target) && !isrcabnormalitymob(target)) //abnormality check due to pino
		if(user.mind)
			if(user.mind.assigned_role in banned_roles)
				to_chat(user, span_notice("You lack authority within your pack to motivate others!"))
				. = ..()
				return
		Motivate(target)
		. = ..()

/obj/item/ego_weapon/city/ratcrop/proc/Motivate(mob/living/carbon/human/H, mob/living/user)
	if(H == user)
		to_chat(user, span_notice("You cannot motivate yourself..."))
		return FALSE
	if(user.mind)
		if(user.mind.assigned_role in banned_roles)
			to_chat(user, span_notice("You lack authority within your pack to motivate others!"))
			return FALSE
	var/healamount = H.maxSanity * sanityhealmult
	H.adjustSanityLoss(-healamount)
	if(world.time >= timerleft)
		timerleft = world.time + timer
		H.physiology.red_mod *= defense_buff
		H.physiology.white_mod *= defense_buff
		H.physiology.black_mod *= defense_buff
		H.physiology.pale_mod *= defense_buff
		H.add_movespeed_modifier(/datum/movespeed_modifier/rcorp_crop)
		addtimer(CALLBACK(src, PROC_REF(Return), H), 5 SECONDS)
		to_chat(H, span_userdanger("CHARGE FOR THE 5TH!"))
		//wanted to use a list var but apparently that isnt that simple when its a item referencing someone else
		user.say(pick(
			"GET UP AND MOVE!!",
			"THE COMMANDER WILL KNOW NO FAILURE!!",
			"RAVENS BEHIND US, ENEMIES AHEAD, ONE CHOICE!!",
			"THIS IS NOTHING TO A TRUE PACK!!",
			"IF YOU DONT DIE TODAY ILL KILL YOU TOMORROW!!",
			"COWARDS SHOULD BE LEFT IN THE HATCHERIES!!",
			"THE 5TH WILL NOT BE THE LAST!!",
		))
		playsound(src, 'sound/misc/whistle.ogg', 50, TRUE)

/obj/item/ego_weapon/city/ratcrop/proc/Return(mob/living/carbon/human/H)
	H.physiology.red_mod /= defense_buff
	H.physiology.white_mod /= defense_buff
	H.physiology.black_mod /= defense_buff
	H.physiology.pale_mod /= defense_buff
	H.remove_movespeed_modifier(/datum/movespeed_modifier/rcorp_crop)

/datum/movespeed_modifier/rcorp_crop
	variable = TRUE
	multiplicative_slowdown = -0.2

/obj/item/ego_weapon/city/rookpick //Warpick made for when Rooks spawn in RCE so they don't use fucking base SS13 ones
	name = "R-4P R-Corp Warpick"
	desc = "A small excavation tool used by R-corp which doubles as a melee weapon in a pinch. \
	Discontinued quickly in the 4th Pack, but favored by other, more self-reliant packs due to its easy production."
	icon_state = "rookpick"
	icon = 'ModularLobotomy/_Lobotomyicons/rcorp_weapons.dmi'
	force = 25
	attack_speed = 1
	damtype = RED_DAMAGE
	swingstyle = WEAPONSWING_LARGESWEEP
	tool_behaviour = TOOL_MINING

	attack_verb_continuous = list("bashes", "smacks")
	attack_verb_simple = list("bash", "smack")

	hitsound = 'sound/weapons/genhit1.ogg'

// ========================================
// IFF (No Friendly Fire) Gun Variants
// These are the versions crafted by RCE factories
// ========================================

/obj/item/gun/energy/e_gun/rabbit/nopin/iff
	name = "R-Corporation R-2800 'Mark 1' (IFF)"
	desc = "An energy gun produced specifically to suppress threats with a variety of damage types. This model has IFF targeting to prevent friendly fire."
	ammo_type = list(
		/obj/item/ammo_casing/energy/laser/red/iff,
		/obj/item/ammo_casing/energy/laser/white/iff,
		/obj/item/ammo_casing/energy/laser/black/iff
		)

/obj/item/gun/energy/e_gun/rabbit/minigun/iff
	name = "R-Corporation X-15 Minigun (IFF)"
	desc = "An energy machinegun that is extremely heavy, and fires bullets extremely quickly. This model has IFF targeting to prevent friendly fire."
	ammo_type = list(/obj/item/ammo_casing/energy/laser/red/iff)
