
//Kurokumo - Grade 4 with unique mechanics
/obj/item/ego_weapon/city/kurokumo
	name = "kurokumo blade - skyclearing cut"
	desc = "A very sharp blade used by the Kurokumo clan. Get it bloody. Uses the Skyclearing Slash as a technique."
	special = "Skyclearing Cut - Use in hand to empower your next attack. The power increase and stuntime improve with more Dark Cloud Stacks."
	icon = 'ModularLobotomy/_Lobotomyicons/lc13_weapons/kurokumo.dmi'
	icon_state = "kurokumo_sheathed"
	inhand_icon_state = "kurokumo_sheathed"
	force = 52
	attack_speed = 1.2
	damtype = RED_DAMAGE
	swingstyle = WEAPONSWING_LARGESWEEP

	attack_verb_continuous = list("pokes", "jabs", "tears", "lacerates", "gores")
	attack_verb_simple = list("poke", "jab", "tear", "lacerate", "gore")
	hitsound = 'sound/weapons/bladeslice.ogg'
	attribute_requirements = list(
							FORTITUDE_ATTRIBUTE = 80,
							PRUDENCE_ATTRIBUTE = 100,
							TEMPERANCE_ATTRIBUTE = 60,
							JUSTICE_ATTRIBUTE = 80
							)
	var/cloud = 0
	var/active = FALSE
	var/skill_name = "Skyclearing Cut"
	var/ability_lock = FALSE

/obj/item/ego_weapon/city/kurokumo/examine(mob/user)
	. = ..()
	. += span_notice("This weapon gains 1 Dark Cloud when attacking.")
	. += span_notice("Current Dark Cloud: [cloud]/10.")

/obj/item/ego_weapon/city/kurokumo/attack(mob/living/target, mob/living/carbon/human/user)
	if(!CanUseEgo(user))
		return
	if((cloud == 10) || (target.stat != DEAD) || target.status_flags & GODMODE)
		cloud++

	if(active && !ability_lock)
		KuroAttack(target, user)
		cloud = 0
		active = FALSE
	..()
	force = initial(force)


/obj/item/ego_weapon/city/kurokumo/attack_self(mob/living/carbon/human/user)
	..()
	if(!CanUseEgo(user))
		return
	if(active)
		active = FALSE
		to_chat(user, span_danger("You unprepare [skill_name]"))
	else
		active = TRUE
		to_chat(user, span_danger("You prepare [skill_name]"))


/obj/item/ego_weapon/city/kurokumo/proc/KuroAttack(mob/living/target, mob/living/carbon/human/user)
	force += 10*cloud	//Give 'em some good damage

	user.Immobilize(15-cloud)	//Min half a second of stuntime, but you are doing crazy damage
	//Visual stuff to give you better feedback
	new /obj/effect/temp_visual/weapon_stun(get_turf(user))
	new /obj/effect/temp_visual/dir_setting/bloodsplatter(get_turf(user), pick(GLOB.alldirs))
	new /obj/effect/temp_visual/dir_setting/bloodsplatter(get_turf(user), pick(GLOB.alldirs))
	new /obj/effect/temp_visual/dir_setting/bloodsplatter(get_turf(user), pick(GLOB.alldirs))




/obj/item/ego_weapon/city/kurokumo/lenticular
	name = "kurokumo blade - lenticular slash"
	desc = "A very sharp blade used by the Kurokumo clan. Get it bloody. Uses the Lenticular Slash as a technique."
	special = "Lenticular Slash - Use in hand to apply Feeble on your next attack."
	icon_state = "kurokumo_lenticular"
	inhand_icon_state = "kurokumo_sheathed"
	skill_name = "Lenticular Slash"


/obj/item/ego_weapon/city/kurokumo/lenticular/KuroAttack(mob/living/target, mob/living/carbon/human/user)
	var/stacks = 1 + round(cloud/3)
	target.apply_lc_feeble(stacks)

	if(cloud != 10)
		user.Immobilize(10-cloud)	//You're immobilized too
		//Visual stuff to give you better feedback
		new /obj/effect/temp_visual/weapon_stun(get_turf(user))

	new /obj/effect/temp_visual/dir_setting/bloodsplatter(get_turf(user), pick(GLOB.alldirs))
	new /obj/effect/temp_visual/dir_setting/bloodsplatter(get_turf(user), pick(GLOB.alldirs))
	new /obj/effect/temp_visual/dir_setting/bloodsplatter(get_turf(user), pick(GLOB.alldirs))



/obj/item/ego_weapon/city/kurokumo/ink
	name = "kurokumo blade - ink over"
	desc = "A very sharp blade used by the Kurokumo clan. Get it bloody. Uses the ink over a technique."
	special = "Ink Over - Use in hand to apply Strength to the user on your next attack. During the stuntime, get a defense bonus increasing with Dark Cloud Stacks."
	icon_state = "kurokumo_ink"
	inhand_icon_state = "kurokumo_sheathed"
	skill_name = "Ink Over"

	var/armor_hold = 0


/obj/item/ego_weapon/city/kurokumo/ink/KuroAttack(mob/living/target, mob/living/carbon/human/user)
	var/stacks = 1 + round(cloud/5)
	user.apply_lc_strength(stacks)

	user.Immobilize(1 SECONDS)	//You're immobilized for one second,
	//Visual stuff to give you better feedback
	new /obj/effect/temp_visual/weapon_stun(get_turf(user))

	//We're using Ability lock here,
	ability_lock = TRUE
	armor_hold = 1 - cloud/20
	user.physiology.red_mod *= armor_hold
	user.physiology.white_mod *= armor_hold
	user.physiology.black_mod *= armor_hold
	user.physiology.pale_mod *= armor_hold

	new /obj/effect/temp_visual/dir_setting/bloodsplatter(get_turf(user), pick(GLOB.alldirs))
	new /obj/effect/temp_visual/dir_setting/bloodsplatter(get_turf(user), pick(GLOB.alldirs))
	new /obj/effect/temp_visual/dir_setting/bloodsplatter(get_turf(user), pick(GLOB.alldirs))

	addtimer(CALLBACK(src, PROC_REF(Return), user), 1 SECONDS)


/obj/item/ego_weapon/city/kurokumo/ink/proc/Return(mob/living/carbon/human/user)
	user.physiology.red_mod /= armor_hold
	user.physiology.white_mod /= armor_hold
	user.physiology.black_mod /= armor_hold
	user.physiology.pale_mod /= armor_hold
	to_chat(user, span_notice("Your defense buff has expired!"))
	ability_lock = FALSE



/obj/item/ego_weapon/city/kurokumo/gloom
	name = "kurokumo blade - gloomcloud"
	desc = "A very sharp blade used by the Kurokumo clan. Get it bloody. Uses gloomcloud a technique."
	special = "Gloomcloud - Applies a slowdown to the target and Fragile to the user. Slowdown Scales with Dark Cloud."
	icon_state = "kurokumo_gloom"
	inhand_icon_state = "kurokumo_sheathed"
	skill_name = "Gloomcloud"


/obj/item/ego_weapon/city/kurokumo/gloom/KuroAttack(mob/living/target, mob/living/carbon/human/user)
	user.apply_lc_fragile(2)

	var/gloom_time = cloud*5

	var/turf/user_turf = get_turf(user)
	for(var/i in 1 to 3)
		new /obj/effect/temp_visual/dir_setting/bloodsplatter(user_turf, pick(GLOB.alldirs))

	target.add_movespeed_modifier(/datum/movespeed_modifier/gloomcloud)
	addtimer(CALLBACK(target, TYPE_PROC_REF(/mob, remove_movespeed_modifier), /datum/movespeed_modifier/gloomcloud), gloom_time, TIMER_UNIQUE | TIMER_OVERRIDE)

/datum/movespeed_modifier/gloomcloud
	multiplicative_slowdown = 0.3

/obj/item/ego_weapon/city/kurokumo/batto
	name = "kurokumo blade - batto shisei"
	desc = "A very sharp blade used by the Kurokumo clan. Get it bloody. Uses gloomcloud a technique."
	special = "Batto Shisei - Immobilize, gain 50% defense while countering, and deal Fragile and Feeble to your attacker. Counter time increases with Dark Cloud."
	icon_state = "kurokumo_batto"
	inhand_icon_state = "kurokumo_sheathed"
	skill_name = "Batto Shisei"
	var/counter = FALSE

/obj/item/ego_weapon/city/kurokumo/batto/KuroAttack(mob/living/target, mob/living/carbon/human/user)
	if(cloud == 0 || counter)
		return
	var/counter_time = cloud * 3
	user.Immobilize(counter_time)	//You're immobilized for as long as you have counter..

	to_chat(user, span_notice("You prepare a counter."))
	playsound(get_turf(user), 'sound/weapons/ego/kurokumo_batto_stance.ogg', 65, TRUE)
	counter = TRUE
	user.physiology.red_mod /= 2
	user.physiology.white_mod  /= 2
	user.physiology.black_mod  /= 2
	user.physiology.pale_mod  /= 2
	addtimer(CALLBACK(src, PROC_REF(Return), user), counter_time)

/obj/item/ego_weapon/city/kurokumo/batto/proc/Return(mob/living/carbon/human/user)
	if(!counter)
		return
	counter = FALSE
	if(user)
		user.physiology.red_mod *= 2
		user.physiology.white_mod *= 2
		user.physiology.black_mod  *= 2
		user.physiology.pale_mod  *= 2
		to_chat(user, span_warning("You finish countering."))

/obj/item/ego_weapon/city/kurokumo/batto/hit_reaction(mob/living/carbon/human/owner, atom/movable/hitby, attack_text = "the attack", final_block_chance = 0, damage = 0, attack_type = MELEE_ATTACK)
	. = ..()
	if(attack_type == MELEE_ATTACK && counter)
		if(!isliving(hitby))
			return
		var/mob/living/L = hitby
		L.apply_lc_fragile(3)
		L.apply_lc_feeble(3)
		addtimer(CALLBACK(src, PROC_REF(Return), owner), 1)



/obj/item/ego_weapon/city/kurokumo/rend
	name = "kurokumo blade - rend space"
	desc = "A very sharp blade used by the Kurokumo clan. Get it bloody. Uses rend space a technique."
	special = "Rend Space - Stuns the user, Deals more damage and attacks more times as dark cloud rises."
	icon_state = "kurokumo_rend"
	inhand_icon_state = "kurokumo_sheathed"
	skill_name = "Rend Space"


/obj/item/ego_weapon/city/kurokumo/rend/KuroAttack(mob/living/target, mob/living/carbon/human/user)
	user.Immobilize(1 SECONDS)	//You're immobilized for one second,
	//Visual stuff to give you better feedback
	new /obj/effect/temp_visual/weapon_stun(get_turf(user))

	var/turf/user_turf = get_turf(user)
	for(var/i in 1 to 3)
		new /obj/effect/temp_visual/dir_setting/bloodsplatter(user_turf, pick(GLOB.alldirs))

	var/damage = force*0.2 + cloud * 2
	var/attack_no = 1 + floor(cloud * 0.2)

	sleep(0.2 SECONDS)
	for(var/i = 1 to attack_no)
		sleep(0.2 SECONDS)
		target.deal_damage(damage, BLACK_DAMAGE, user, flags = (DAMAGE_FORCED), attack_type = (ATTACK_TYPE_MELEE | ATTACK_TYPE_SPECIAL))
		playsound(src, 'sound/abnormalities/thunderbird/tbird_bolt.ogg', 50, TRUE)
		var/turf/T = get_turf(target)
		new /obj/effect/temp_visual/justitia_effect(T)



/obj/item/ego_weapon/city/kurokumo/backstreets
	name = "kurokumo blade - rules of the backstreets"
	desc = "A very sharp blade used by the Kurokumo clan. Get it bloody. Uses rules of the backstreets a technique."
	special = "Rules of the Backstreets - Immobilize and counter the next attack. Counter time increases with Dark Cloud."
	icon_state = "kurokumo_backstreets"
	inhand_icon_state = "kurokumo_sheathed"
	skill_name = "Rules of the Backstreets"
	var/counter = FALSE

/obj/item/ego_weapon/city/kurokumo/backstreets/KuroAttack(mob/living/target, mob/living/carbon/human/user)
	var/counter_time = cloud * 2
	user.Immobilize(counter_time)	//You're immobilized for as long as you have counter.

	to_chat(user, span_notice("You prepare a counter."))
	counter = TRUE
	addtimer(CALLBACK(src, PROC_REF(Return), user), counter_time)

/obj/item/ego_weapon/city/kurokumo/backstreets/proc/Return(mob/living/carbon/human/user)
	counter = FALSE
	to_chat(user, span_warning("You finish your Counter."))

/obj/item/ego_weapon/city/kurokumo/backstreets/hit_reaction(mob/living/carbon/human/owner, atom/movable/hitby, attack_text = "the attack", final_block_chance = 0, damage = 0, attack_type = MELEE_ATTACK)
	. = ..()
	if(attack_type == MELEE_ATTACK && counter)
		if(!isliving(hitby))
			return
		attack(hitby, owner)
