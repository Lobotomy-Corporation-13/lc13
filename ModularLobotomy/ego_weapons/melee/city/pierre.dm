//Bottom tier of the syndicate workshop, still very good.

/obj/item/ego_weapon/city/district23
	name = "district 23 butcher knife"
	desc = "A cleaver found in the backstreets of district 23. This one is rusted, but still performs it's functions."
	special = "This weapon heals you on hit."
	icon = 'ModularLobotomy/_Lobotomyicons/lc13_weapons/backstreet_butcher.dmi'
	icon_state = "jack"
	force = 55
	attack_speed = 2
	swingstyle = WEAPONSWING_LARGESWEEP
	damtype = RED_DAMAGE


	attack_verb_continuous = list("cleavess", "cuts")
	attack_verb_simple = list("slash", "slice", "rip", "cut")
	hitsound = 'sound/weapons/guillotine.ogg'

/obj/item/ego_weapon/city/district23/attack(mob/living/target, mob/living/carbon/human/user)
	if(!CanUseEgo(user))
		return
	if(!(target.status_flags & GODMODE) && target.stat != DEAD)
		var/heal_amt = force*0.2
		if(isanimal(target))
			var/mob/living/simple_animal/S = target
			if(S.damage_coeff.getCoeff(damtype) > 0)
				heal_amt *= S.damage_coeff.getCoeff(damtype)
			else
				heal_amt = 0
		user.adjustBruteLoss(-heal_amt)
	..()
/obj/item/ego_weapon/city/district23/attack(mob/living/target, mob/living/carbon/human/user)
	if(!CanUseEgo(user))
		return
	..()
	target.apply_status_effect(/datum/status_effect/qliphothoverload)

/obj/item/ego_weapon/city/district23/pierre
	name = "district 23 carving knife"
	desc = "A carving knife found in the backstreets of district 23. This one is rusted, and seems to require a bit of skill to wield.."
	special = "This weapon heals you on hit."
	icon = 'ModularLobotomy/_Lobotomyicons/lc13_weapons/backstreet_butcher.dmi'
	icon_state = "pierre"
	force = 50
	attack_speed = 0.9
	attack_verb_continuous = list("slashes", "slices", "rips", "cuts")
	attack_verb_simple = list("slash", "slice", "rip", "cut")
	hitsound = 'sound/weapons/bladeslice.ogg'
	attribute_requirements = list(
							FORTITUDE_ATTRIBUTE = 60,
							PRUDENCE_ATTRIBUTE = 40,
							TEMPERANCE_ATTRIBUTE = 40,
							JUSTICE_ATTRIBUTE = 40
							)

/obj/item/ego_weapon/city/district23/attack(mob/living/target, mob/living/carbon/human/user)//I DON'T know if this overwrites the old heal
	if(!CanUseEgo(user))
		return
	if(!(target.status_flags & GODMODE) && target.stat != DEAD)
		var/heal_amt = force*0.3
		if(isanimal(target))
			var/mob/living/simple_animal/S = target
			if(S.damage_coeff.getCoeff(damtype) > 0)
				heal_amt *= S.damage_coeff.getCoeff(damtype)
			else
				heal_amt = 0
		user.adjustBruteLoss(-heal_amt)
	..()

/obj/item/ego_weapon/city/district23/prep_cook//random 3rd guy
	name = "district 23 meat tenderiser"
	desc = "A meat tenderiser found in the backstreets of district 23. Looks brand new..."
	special = "This weapon heals you on hit."
	icon = 'ModularLobotomy/_Lobotomyicons/lc13_weapons/backstreet_butcher.dmi'
	icon_state = "meat tenderiser"
	force = 60
	attack_speed = 3


	attack_verb_continuous = list("smacks", "beats", "tenderizes")
	attack_verb_simple = list("smack", "beat", "tenderize")