//Sinner weapons - TETH
/obj/item/ego_weapon/mini/hayong
	name = "ha yong"
	desc = "Have you heard of the taxidermied genius?"
	special = "Use this weapon in hand to dodgeroll."
	icon_state = "hayong"
	icon = 'icons/obj/limbus_weapons.dmi'
	lefthand_file = 'icons/mob/inhands/weapons/limbus_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/limbus_righthand.dmi'
	force = 15
	attack_speed = 0.7
	damtype = WHITE_DAMAGE
	hitsound = 'sound/weapons/bladeslice.ogg'
	var/dodgelanding

/obj/item/ego_weapon/mini/hayong/attack_self(mob/living/carbon/user)
	if(user.dir == 1)
		dodgelanding = locate(user.x, user.y + 5, user.z)
	if(user.dir == 2)
		dodgelanding = locate(user.x, user.y - 5, user.z)
	if(user.dir == 4)
		dodgelanding = locate(user.x + 5, user.y, user.z)
	if(user.dir == 8)
		dodgelanding = locate(user.x - 5, user.y, user.z)
	user.adjustStaminaLoss(20, TRUE, TRUE)
	user.throw_at(dodgelanding, 3, 2, spin = TRUE)

/obj/item/ego_weapon/mini/hayong/hit_reaction(mob/living/carbon/human/owner, atom/movable/hitby, attack_text = "the attack", final_block_chance = 0, damage = 0, attack_type = MELEE_ATTACK)
	if(attack_type == MELEE_ATTACK)
		//You need like, a spare hand
		var/obj/item/bodypart/other_hand = owner.has_hand_for_held_index(owner.get_inactive_hand_index()) //returns non-disabled inactive hands
		if(owner.get_inactive_held_item() || !other_hand)
			return ..()
		if(!isliving(hitby))
			return ..()
		var/mob/living/L = hitby
		attack(L, owner)
		sleep(2)

	return ..()

/obj/item/ego_weapon/shield/parry/walpurgisnacht
	name = "walpurgisnacht"
	desc = "Man errs so long as he strives."
	special = "Parrying with this weapon applies slow."
	icon_state = "walpurgisnacht"
	icon = 'icons/obj/limbus_weapons.dmi'
	lefthand_file = 'icons/mob/inhands/weapons/limbus_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/limbus_righthand.dmi'
	force = 33
	attack_speed = 1.6
	damtype = WHITE_DAMAGE
	swingstyle = WEAPONSWING_LARGESWEEP

	attack_verb_continuous = list("cuts", "smacks", "bashes")
	attack_verb_simple = list("cuts", "smacks", "bashes")
	hitsound = 'sound/weapons/bladeslice.ogg'
	reductions = list(20, 30, 10, 0) // 60
	projectile_block_duration = 1 SECONDS
	block_duration = 1 SECONDS
	block_cooldown = 3 SECONDS
	block_sound = 'sound/weapons/ego/clash1.ogg'
	projectile_block_message = "You swat the projectile out of the air!"
	block_message = "You attempt to parry the attack!"
	hit_message = "parries the attack!"
	block_cooldown_message = "You rearm your blade."

/obj/item/ego_weapon/shield/parry/walpurgisnacht/ParryEffect(mob/living/carbon/human/owner, mob/living/carbon/human/target)
	target.apply_status_effect(/datum/status_effect/qliphothoverload)

/obj/item/ego_weapon/lance/suenoimpossible
	name = "sueno impossible"
	desc = "To reach the unreachable star!"
	icon_state = "sueno_impossible"
	icon = 'icons/obj/limbus_weapons.dmi'
	lefthand_file = 'icons/mob/inhands/96x96_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/96x96_righthand.dmi'
	inhand_x_dimension = 96
	inhand_y_dimension = 96
	force = 38
	reach = 2		//Has 2 Square Reach.
	stuntime = 5
	attack_speed = 1.6// really slow
	damtype = RED_DAMAGE

	attack_verb_continuous = list("bludgeons", "whacks")
	attack_verb_simple = list("bludgeon", "whack")
	hitsound = 'sound/weapons/fixer/generic/spear2.ogg'


/obj/item/ego_weapon/shield/parry/sangria
	name = "S.A.N.G.R.I.A"
	desc = "Succinct abbreviation naturally germinates rather immaculate art."
	special = "Parrying with this weapon makes you deal and take more damage, and reduces Stuntime to 0 temporarily."
	icon_state = "sangria"
	icon = 'icons/obj/limbus_weapons.dmi'
	lefthand_file = 'icons/mob/inhands/weapons/limbus_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/limbus_righthand.dmi'
	hitsound = 'sound/weapons/bladeslice.ogg'
	force = 32
	stuntime = 5
	damtype = BLACK_DAMAGE
	swingstyle = WEAPONSWING_LARGESWEEP

	attack_verb_continuous = list("pokes", "jabs", "tears", "lacerates", "gores")
	attack_verb_simple = list("poke", "jab", "tear", "lacerate", "gore")
	reductions = list(0, 0, 0, 0) // You're countering all attacks
	projectile_block_duration = 0 SECONDS //No ranged parry
	block_duration = 0.5 SECONDS
	block_cooldown = 3 SECONDS
	block_sound = 'sound/weapons/parry.ogg'
	block_message = "You prepare to strike those around you..."
	hit_message = "prepares to strike!"
	block_cooldown_message = "You rearm your blade."
	/// Map of finger key -> broken bool. Set TRUE as each Finger role breaks their seal.
	var/list/seals_broken = list("pinky" = FALSE, "ring" = FALSE, "middle" = FALSE, "thumb" = FALSE, "index" = FALSE)
	/// Latches TRUE when all five seals are broken; unlocks the dash + examine buttons.
	var/awakened = FALSE
	/// Wielder toggle for the awakened-form dash afterattack.
	var/dash_enabled = TRUE
	/// The total amount of lines you need within your chat to do the dash attack.
	var/lines_needed = 25

// Five-Seal system: each Finger role can break their corresponding seal. Once all 5 are broken,
// the blade awakens - gains a chat-consuming ranged dash-afterattack and two examine buttons
// (toggle the dash, fully unsheathe into Arayashiki).
GLOBAL_LIST_INIT(sangria_finger_roles, list(
	"pinky" = list("Dihui Star"),
	"ring" = list("Corporist Maestro"),
	"middle" = list("Ex Great Brother"),
	"thumb" = list("Ex Thumb Sottocapo"),
	"index" = list("Oracle Proxy"),
))

/obj/item/ego_weapon/shield/parry/sangria/examine(mob/user)
	. = ..()
	. += span_notice("The blade bears five seals:")
	for(var/finger in seals_broken)
		var/state = seals_broken[finger] ? span_nicegreen("broken") : span_warning("sealed")
		var/line = "- [capitalize(finger)]: [state]"
		if(!seals_broken[finger] && user.mind && (user.mind.assigned_role in GLOB.sangria_finger_roles[finger]))
			line += " <a href='byond://?src=[REF(src)];sangria_break_seal=[finger]'>\[Break the [capitalize(finger)] seal\]</a>"
		. += line
	if(awakened && (user == loc || (ismob(loc) && (src in user.held_items))))
		. += span_warning("The blade hungers. The seals are gone.")
		. += "<a href='byond://?src=[REF(src)];sangria_toggle_dash=1'>\[Toggle dash afterattack: [dash_enabled ? "ON" : "OFF"]\]</a>"
		. += "<a href='byond://?src=[REF(src)];sangria_unsheathe=1'>\[Fully unsheathe the blade\]</a>"

/obj/item/ego_weapon/shield/parry/sangria/Topic(href, list/href_list)
	. = ..()
	if(href_list["sangria_break_seal"])
		var/finger = href_list["sangria_break_seal"]
		if(!(finger in seals_broken) || seals_broken[finger])
			return
		var/list/eligible = GLOB.sangria_finger_roles[finger]
		if(!length(eligible) || !usr.mind || !(usr.mind.assigned_role in eligible))
			return
		seals_broken[finger] = TRUE
		visible_message(span_userdanger("[usr] presses their authority into the Sangria - the [finger] seal cracks."), \
			span_userdanger("You break the [finger] seal. The blade trembles in your hand."))
		playsound(src, 'sound/weapons/parry.ogg', 60, TRUE)
		CheckAwaken()
		return
	if(href_list["sangria_toggle_dash"])
		if(!awakened || usr.get_active_held_item() != src)
			return
		dash_enabled = !dash_enabled
		to_chat(usr, span_notice("Sangria's dash afterattack is now [dash_enabled ? "ENABLED" : "DISABLED"]."))
		return
	if(href_list["sangria_unsheathe"])
		if(!awakened || usr.get_active_held_item() != src)
			return
		UnsheatheToArayashiki(usr)
		return

/obj/item/ego_weapon/shield/parry/sangria/proc/CheckAwaken()
	if(awakened)
		return
	for(var/seal in seals_broken)
		if(!seals_broken[seal])
			return
	awakened = TRUE
	name = "S.A.N.G.R.I.A. (Awakened)"
	desc += " All five seals are broken; the blade hungers."
	visible_message(span_userdanger("Sangria's seals are all broken. The blade hums with newfound hunger."))

/obj/item/ego_weapon/shield/parry/sangria/proc/UnsheatheToArayashiki(mob/user)
	if(!user || !ismob(user))
		return
	var/turf/T = get_turf(user)
	if(!T)
		return
	var/obj/item/ego_weapon/city/arayashiki/A = new(T)
	user.visible_message(span_userdanger("Sangria slips from its sheath. Arayashiki \u963F\u983C\u8036\u8B58 stands revealed."), \
		span_userdanger("You draw the true blade."))
	user.dropItemToGround(src, force = TRUE, silent = TRUE)
	user.put_in_active_hand(A)
	qdel(src)

/obj/item/ego_weapon/shield/parry/sangria/afterattack(atom/A, mob/living/user, proximity_flag, params)
	. = ..()
	if(!awakened || !dash_enabled)
		return
	if(!CanUseEgo(user))
		return
	if(!isliving(A))
		return
	if(proximity_flag)
		return
	if(!can_see(user, A, 7))
		to_chat(user, span_warning("You cannot see your target."))
		return
	if(get_dist(user, A) < 2)
		return

	// Chat threshold: server-side counter of dispatched chat lines. 50% must be >= 100, so total >= 200.
	var/lines = user.client?.chat_message_count
	if(!lines || lines < lines_needed)
		to_chat(user, span_warning("Sangria stirs but finds no memory worth devouring."))
		return

	arayashiki_prune_chat(user.client, 50)

	for(var/i in 2 to get_dist(user, A))
		step_towards(user, A)
	playsound(get_turf(src), 'sound/weapons/fwoosh.ogg', 300, FALSE, 9)
	to_chat(user, span_warning("Sangria devours your memory and pulls you to [A]!"))

	if(get_dist(user, A) >= 2)
		return
	var/mob/living/L = A
	var/justmod = ishuman(user) ? (1 + get_modified_attribute_level(user, JUSTICE_ATTRIBUTE) / 100) : 1
	var/dmg = 55 * justmod
	if(istype(L, /mob/living/simple_animal))
		dmg *= 5
	L.deal_damage(dmg, PALE_DAMAGE, source = user, attack_type = ATTACK_TYPE_MELEE)

	if(iscarbon(L))
		var/datum/status_effect/stacking/sever_the_thread/S = L.has_status_effect(/datum/status_effect/stacking/sever_the_thread)
		if(!S)
			L.apply_status_effect(/datum/status_effect/stacking/sever_the_thread, 10)
		else
			S.add_stacks(10)
		if(!L.GetComponent(/datum/component/tiansha_bladewound))
			L.AddComponent(/datum/component/tiansha_bladewound)


/obj/item/ego_weapon/shield/parry/sangria/ParryEffect(mob/living/carbon/human/owner, mob/living/carbon/human/target)
	owner.apply_lc_black_strength(2)
	owner.apply_lc_fragile(2)
	stuntime = 0
	addtimer(CALLBACK(src, PROC_REF(Return)), 3 SECONDS)

/obj/item/ego_weapon/shield/parry/sangria/proc/Return()
	stuntime = initial(stuntime)


/obj/item/ego_weapon/mini/soleil
	name = "soleil"
	desc = "Today I killed my mother, or maybe it was yesterday?"
	icon_state = "soleil"
	icon = 'icons/obj/limbus_weapons.dmi'
	lefthand_file = 'icons/mob/inhands/weapons/limbus_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/limbus_righthand.dmi'
	force = 16
	attack_speed = 0.7
	damtype = RED_DAMAGE

	//We should REALLY make this less ass.
	var/chain = 0
	var/activated
	var/combo_time
	var/combo_wait = 10
	var/sheavy //Did we use Heavy as our last combo?

/obj/item/ego_weapon/mini/soleil/examine(mob/user)
	. = ..()
	. += span_notice("H - Knockback attack. Use again to deal insanely high damage.")
	. += span_notice("LH - Stun the user and knockback all enemies.")
	. += span_notice("LLH - Deal great amounts of damage and stun the user.")
	//I wanted to do 3 attacks only, but he did shoot that arab 4 times.
	. += span_notice("LLLH - Slow the user and apply Protection.")
	. += span_notice("LLLL - Deal bonus damage on the last hit.")

/obj/item/ego_weapon/mini/soleil/attack_self(mob/living/carbon/user)
	if(activated)
		activated = FALSE
		to_chat(user, span_danger("You revoke your preparation of a heavy attack."))
	else
		activated = TRUE
		to_chat(user, span_danger("You prep a heavy attack!"))

//The Combo Blob
/obj/item/ego_weapon/mini/soleil/attack(mob/living/target, mob/living/user)
	if(!CanUseEgo(user))
		return
	if(world.time > combo_time)
		chain = 0
	combo_time = world.time + combo_wait

	//Setting chain and attack speed to 0
	chain+=1
	attack_speed = initial(attack_speed)

	//The Chain of attacks. See the examine for what each chain does.
	switch(chain)
		if(1)
			if(activated && !sheavy) //H1 - big Knockback
				to_chat(user, span_danger("You knock them back with a big punch."))

				var/atom/throw_target = get_edge_target_turf(target, user.dir)
				if(!target.anchored)
					var/whack_speed = (prob(60) ? 1 : 4)
					target.throw_at(throw_target, rand(1, 2), whack_speed, user)

			if(activated && sheavy) //H2 - Big damage
				to_chat(user, span_danger("You follow up with a big punch."))
				force *= 2

		if(2)
			if(activated) //LH - AOE knockback
				to_chat(user, span_danger("You release a wave."))

				goonchem_vortex(get_turf(user), 1, 4)
				user.Immobilize(1 SECONDS)
				new /obj/effect/temp_visual/weapon_stun(get_turf(user))

		if(3)
			if(activated) //LLH - High Damage attack with stun
				to_chat(user, span_danger("You follow up with a big punch."))
				force *= 3
				user.Immobilize(1 SECONDS)
				new /obj/effect/temp_visual/weapon_stun(get_turf(user))

		if(4)
			if(!activated)	//LLLH - Apply protection and slowdown to the user
				to_chat(user, span_danger("You put up your guard!"))
				user.apply_lc_red_protection(3)
				user.add_movespeed_modifier(/datum/movespeed_modifier/soliel)
				addtimer(CALLBACK(user, TYPE_PROC_REF(/mob, remove_movespeed_modifier), /datum/movespeed_modifier/soliel), 5 SECONDS, TIMER_UNIQUE | TIMER_OVERRIDE)

			else	//LLLL - Just bonus damage.
				force*=1.5
				to_chat(user, span_danger("You finish with a big attack! "))

			chain = 0

	//Special attacks are slower.
	if(attack_speed == initial(attack_speed) && activated)
		attack_speed = 2
	. = ..()

	//Reset Everything
	if(activated)
		chain=0
		to_chat(user, span_danger("Your chain is reset."))
		activated = FALSE
	force = initial(force)

/datum/movespeed_modifier/soliel
	multiplicative_slowdown = 0.4


/obj/item/ego_weapon/taixuhuanjing
	name = "tai xuhuan jing"
	desc = "Jade has its flaws, and life its vicissitudes."
	icon_state = "tai_xuhuan_jing"
	icon = 'icons/obj/limbus_weapons.dmi'
	lefthand_file = 'icons/mob/inhands/weapons/limbus_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/limbus_righthand.dmi'
	force = 22
	reach = 2		//Has 2 Square Reach.
	attack_speed = 1.2
	damtype = WHITE_DAMAGE

	attack_verb_continuous = list("pokes", "jabs", "tears", "lacerates", "gores")
	attack_verb_simple = list("poke", "jab", "tear", "lacerate", "gore")
	hitsound = 'sound/weapons/ego/sword1.ogg'


/obj/item/ego_weapon/revenge
	name = "revenge"
	desc = "I have not broken your heart - YOU have; and in breaking it, you have broken mine."
	special = "Gains Revenge every time the user is attacked by a different opponent. \
					As Revenge increases, so does damage. \
					At above 10 Count, deals white damage to the user. \
					Use in hand to clear all revenge and recover sanity."
	icon_state = "revenge"
	icon = 'icons/obj/limbus_weapons.dmi'
	lefthand_file = 'icons/mob/inhands/weapons/limbus_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/limbus_righthand.dmi'
	force = 35
	attack_speed = 1.6
	knockback = KNOCKBACK_LIGHT
	damtype = BLACK_DAMAGE

	attack_verb_continuous = list("beats", "smacks")
	attack_verb_simple = list("beat", "smack")
	var/revenge = 0
	var/list/revenge_list = list()

/obj/item/ego_weapon/revenge/examine(mob/user)
	. = ..()
	. += span_notice("Revenge: [revenge]/30.")

/obj/item/ego_weapon/revenge/attack(mob/living/target, mob/living/user)
	//Gains 1.3 Damage per Revenge
	var/revenge_bonus = revenge * 1.2

		//And a bigger bonus
	if(revenge>=10)
		revenge_bonus *= 1.4
		user.deal_damage(revenge_bonus, WHITE_DAMAGE, flags = (DAMAGE_FORCED), attack_type = (ATTACK_TYPE_STATUS))
	force = initial(force) + revenge_bonus
	. = ..()

/obj/item/ego_weapon/revenge/hit_reaction(mob/living/carbon/human/owner, atom/movable/hitby, attack_text = "the attack", final_block_chance = 0, damage = 0, attack_type = MELEE_ATTACK)
	if(attack_type == MELEE_ATTACK)
		//So players don't fucking just hit each other a bunch of times.
		revenge_list |= hitby
		revenge = min(length(revenge_list), 30)

/obj/item/ego_weapon/revenge/attack_self(mob/living/carbon/human/user)
	..()
	if(!revenge)
		return

	to_chat(user, span_notice("You begin to clear revenge."))
	if(!do_after(user, 30, src))	//use in hand to cast
		return

	user.adjustSanityLoss(-revenge * 2)	//Heal the sanity
	new /obj/effect/temp_visual/heal(get_turf(user), "#6E6EFF")

/obj/item/ego_weapon/mini/hearse
	name = "hearse"
	desc = "That bastard's still alive out there..."
	special = "Use in hand to swap between heavy and mobile stances. Heavy Stance increases damage, stuntime, knockback and decreases attack speed."
	icon_state = "hearse"
	icon = 'icons/obj/limbus_weapons.dmi'
	lefthand_file = 'icons/mob/inhands/weapons/limbus_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/limbus_righthand.dmi'
	force = 22				//Can buff itself
	damtype = WHITE_DAMAGE

	attack_speed = 1.2 // Kinda Slow
	attack_verb_continuous = list("smashes", "bludgeons", "crushes")
	attack_verb_simple = list("smash", "bludgeon", "crush")

	var/heavy

/obj/item/ego_weapon/mini/hearse/attack_self(mob/living/carbon/user)
	..()
	if(heavy)
		heavy = FALSE
		to_chat(user, span_danger("You swap to a mobile stance."))
		force = 22
		stuntime = 0
		knockback = null
		attack_speed = 1.2
	else
		heavy = TRUE
		to_chat(user, span_danger("You swap to a heavy stance."))
		force = 35
		stuntime = 5
		knockback = KNOCKBACK_HEAVY
		attack_speed = 2


/obj/item/ego_weapon/shield/hearse
	name = "hearse"
	desc = "Call me Ishmael."
	special = "Hit the Hearse Mace on the shield to apply fragile to non-humans around the user."
	icon_state = "hearse_shield"
	icon = 'icons/obj/limbus_weapons.dmi'
	lefthand_file = 'icons/mob/inhands/weapons/limbus_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/limbus_righthand.dmi'
	force = 40
	damtype = WHITE_DAMAGE

	attack_verb_continuous = list("shoves", "bashes")
	attack_verb_simple = list("shove", "bash")
	hitsound = 'sound/weapons/genhit2.ogg'
	reductions = list(40, 20, 30, 0) // 90
	projectile_block_duration = 3 SECONDS
	block_duration = 3 SECONDS
	block_cooldown = 3 SECONDS
	block_sound_volume = 30

	var/active

/obj/item/ego_weapon/shield/hearse/attackby(obj/item/I, mob/living/user, params)
	. = ..()
	if(I.type != /obj/item/ego_weapon/mini/hearse)
		attack_hand(user)
		return

	//The first thing players will do is spam it.
	if(active)
		return

	active = TRUE

	if(!do_after(user, 20, src))	//use in hand to cast
		active = FALSE
		return

	active = FALSE
	playsound(user.loc, 'sound/effects/shieldbash.ogg', 50, TRUE)
	for(var/mob/living/L in range(6, get_turf(user)))
		if(ishuman(L))
			return
		L.apply_lc_fragile(3)




/obj/item/ego_weapon/raskolot //horn but a boomerang
	name = "raskolot"
	desc = "If only she could forget everything and begin afresh."
	icon_state = "raskolot"
	icon = 'icons/obj/limbus_weapons.dmi'
	lefthand_file = 'icons/mob/inhands/weapons/limbus_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/limbus_righthand.dmi'
	force = 22
	throwforce = 30
	throw_speed = 1
	throw_range = 7
	damtype = RED_DAMAGE

	hitsound = 'sound/weapons/ego/axe2.ogg'

/obj/item/ego_weapon/raskolot/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	var/caught = hit_atom.hitby(src, FALSE, FALSE, throwingdatum=throwingdatum)
	if(thrownby && !caught)
		addtimer(CALLBACK(src, TYPE_PROC_REF(/atom/movable, throw_at), thrownby, throw_range+2, throw_speed, null, TRUE), 1)
	if(caught)
		return
	else
		return ..()


/obj/item/ego_weapon/vogel
	name = "vogel"
	desc = "The world of evil had begun there, right in the middle of our house."
	icon_state = "vogel"
	icon = 'icons/obj/limbus_weapons.dmi'
	lefthand_file = 'icons/mob/inhands/weapons/limbus_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/limbus_righthand.dmi'
	force = 22
	reach = 2		//Has 2 Square Reach.
	attack_speed = 1.2
	damtype = RED_DAMAGE

	attack_verb_continuous = list("pokes", "jabs", "tears", "lacerates", "gores")
	attack_verb_simple = list("poke", "jab", "tear", "lacerate", "gore")
	hitsound = 'sound/weapons/ego/axe2.ogg'


//Nobody
/obj/item/ego_weapon/nobody
	name = "nobody"
	desc = "I am nothing at all."
	special = "This E.G.O. functions as both a gun and a melee weapon. \
		When melee attacking an enemy with more than 50% health, this weapon scales additionally with Prudence. \
		Use in hand to reload."
	icon_state = "nobody"
	icon = 'icons/obj/limbus_weapons.dmi'
	lefthand_file = 'icons/mob/inhands/weapons/limbus_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/limbus_righthand.dmi'
	force = 19
	damtype = RED_DAMAGE
	swingstyle = WEAPONSWING_LARGESWEEP

	attack_speed = 0.8
	attack_verb_continuous = list("cuts", "slices")
	attack_verb_simple = list("cuts", "slices")
	hitsound = 'sound/weapons/ego/sword2.ogg'

	var/loaded

/obj/item/ego_weapon/nobody/examine(mob/user)
	. = ..()
	if(loaded)
		. += span_nicegreen("This weapon is loaded.")
	else
		. += span_danger("This weapon is unloaded.")

//Damage bonus
/obj/item/ego_weapon/nobody/attack(mob/living/target, mob/living/user)
	if(target.health > target.maxHealth*0.5)
		var/userprud = (get_modified_attribute_level(user, PRUDENCE_ATTRIBUTE))
		var/prudencemod = 1 + userprud /100
		force*= prudencemod
	..()
	force = initial(force)

//Gun Stuff
/obj/item/ego_weapon/nobody/Initialize()
	RegisterSignal(src, COMSIG_PROJECTILE_ON_HIT, PROC_REF(projectile_hit))
	return ..()

/obj/item/ego_weapon/nobody/attack_self(mob/user)
	if(!CanUseEgo(user))
		return
	if(loaded)
		to_chat(user,span_warning("Your weapon is loaded."))
		balloon_alert(user, "Your weapon is loaded.")
		return
	if(do_after(user, 12, src))
		loaded = TRUE
		to_chat(user,span_notice("You load [name]."))
		balloon_alert(user, "You load [name].")


/obj/item/ego_weapon/nobody/afterattack(atom/target, mob/living/user, proximity_flag, clickparams)
	if(!CanUseEgo(user))
		return
	if(!loaded)
		return
	if(!proximity_flag)
		var/turf/proj_turf = user.loc
		if(!isturf(proj_turf))
			return
		var/obj/projectile/ego_bullet/nobody/G = new /obj/projectile/ego_bullet/nobody(proj_turf)
		G.fired_from = src //for signal check
		playsound(user, 'sound/weapons/gun/shotgun/shot_alt.ogg', 100, TRUE)
		G.firer = user
		G.preparePixelProjectile(target, user, clickparams)
		G.fire()
		return

/obj/item/ego_weapon/nobody/proc/projectile_hit(atom/fired_from, atom/movable/firer, atom/target, Angle)
	SIGNAL_HANDLER
	return TRUE

/obj/projectile/ego_bullet/nobody
	name = "gunblade bullet"
	damage = 50
	damage_type = RED_DAMAGE




//Ungezeifer
/obj/item/ego_weapon/ungezifer
	name = "ungezeifer"
	desc = "As I awoke one morning from uneasy dreams I found myself transformed in my bed into a gigantic insect."
	icon_state = "ungezifer"
	icon = 'icons/obj/limbus_weapons.dmi'
	lefthand_file = 'icons/mob/inhands/weapons/limbus_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/limbus_righthand.dmi'
	force = 38				//Lots of damage, way less DPS
	damtype = BLACK_DAMAGE

	attack_speed = 2 // Really Slow
	attack_verb_continuous = list("smashes", "bludgeons", "crushes")
	attack_verb_simple = list("smash", "bludgeon", "crush")
	hitsound = 'sound/weapons/ego/justitia2.ogg'
