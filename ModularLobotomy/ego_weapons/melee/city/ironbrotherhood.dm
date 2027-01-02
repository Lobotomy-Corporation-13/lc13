/obj/item/ego_weapon/city/ironbrotherhood
	name = "Brotherhood chainsword"
	desc = "A cheap chainsword used by the Brotherhood of Iron. Can paralyze the user, increasing their damage."
	special = "Use in hand to apply max paralyze to yourself at the cost of sanity."
	icon = 'ModularLobotomy/_Lobotomyicons/lc13_weapons/zwei.dmi'
	icon_state = "zwei"
	force = 30
	attack_speed = 0.8
	var/cost = 50
	damtype = RED_DAMAGE
	swingstyle = WEAPONSWING_LARGESWEEP

	hitsound = 'sound/weapons/bladeslice.ogg'
	attack_verb_continuous = list("attacks", "slashes", "stabs", "slices", "tears", "lacerates", "rips", "dices", "cuts")
	attack_verb_simple = list("attack", "slash", "stab", "slice", "tear", "lacerate", "rip", "dice", "cut")

/obj/item/ego_weapon/city/ironbrotherhood/attack_self(mob/living/carbon/human/user)
	..()
	if(user.sanityhealth > cost+10)
		user.apply_lc_paralyze(10)
		user.adjustSanityLoss(cost)
		to_chat(user, span_notice("You caress an exposed wire on the blade's hilt, shocking yourself!"))

/obj/item/ego_weapon/city/ironbrotherhood/attack(mob/living/target, mob/living/user)
	if(prob(45))
		user.apply_lc_paralyze(1)
		to_chat(user, span_notice("Your hand brushes an exposed wire as you strike!."))
	IronAttack()
	..()
	force = initial(force)

/obj/item/ego_weapon/city/ironbrotherhood/proc/IronAttack(mob/living/target, mob/living/carbon/human/user)
	var/datum/status_effect/stacking/paralyze/P = user.has_status_effect(/datum/status_effect/stacking/paralyze)
	force = (force)*P.stacks/2
	return

/*
/obj/item/ego_weapon/city/ironbrotherhood/2h
	name = "Brotherhood chaingreatsword"
*/


