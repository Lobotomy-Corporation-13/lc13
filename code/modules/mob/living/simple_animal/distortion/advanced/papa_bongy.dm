/**
 * Advanced Distortion: Papa Bongy
 * This guy is supposed to be really simple, just showcasing how to make a
 * distortion that has a territory that they can patrol, and can chase people down.
 * Mainly I saw how forsaken_murderer.dm looked pretty readable with these comments, so I am trying them out here.
	- Endermage
 */
/mob/living/simple_animal/hostile/distortion/advanced/papa_bongy
	name = "Papa Bongy"
	desc = "A human with the head of a chicken and deformed arms. It appears to be carrying a sack of raw chickens."
	icon = 'ModularLobotomy/_Lobotomyicons/64x64.dmi'
	icon_state = "papa_bongy"
	icon_living = "papa_bongy"
	icon_dead = "papa_bongy"
	del_on_death = FALSE
	maxHealth = 2500
	health = 2500
	pixel_x = -16
	base_pixel_x = -16
	gender = MALE
	fear_level = HE_LEVEL
	move_to_delay = 5
	damage_coeff = list(RED_DAMAGE = 0.8, WHITE_DAMAGE = 2, BLACK_DAMAGE = 1.2, PALE_DAMAGE = 1.5)
	melee_damage_lower = 15
	melee_damage_upper = 20
	melee_damage_type = WHITE_DAMAGE
	attack_sound = 'sound/distortions/papa_bongy/PapaBongy_Coin1.ogg'
	attack_verb_continuous = "smacks"
	attack_verb_simple = "smack"
	faction = list("neutral")
	egoist_names = list("Hong Gil-Dong")
	// All of the vars above this one, are standard for distortions.

	// Now patrol_cooldown_time is how much time the distortion waits at its destination before trying to patrol again.
	patrol_cooldown_time = 5 SECONDS
	/**
	 * The territory spreads out from the origin one turf at a time, always taking the closest unclaimed turf next.
	 * Every step out costs 1 and a door costs 6, so it fills the streets before it moves into buildings.
	 * It only claims open floor on its own z-level (no walls, water or space).
	 */
	// territory_start_size is how many open turfs they claim when spawning in.
	territory_start_size = 40
	// The max number of turfs they can claim
	territory_cap = 300
	/**
	 * At what breakpoints does the distortion's territory stage increase.
	 * For example, it will start out at stage 0, and when it reaches 80 turfs, it will go to stage 1, and etc...
	 * Also, when it reaches the cap, it will raise the stage by 1. So in this case it would go to stage 3 when it reaches 300 turfs.
	 */
	territory_stages = list(80, 150)
	/**
	 * The delay between each growth.
	 * Each growth claims 10 turfs, or 15% of the current size if that is bigger, so it starts slow and speeds up.
	 * With these values it reaches 80 turfs (stage 1) after about 2 minutes, 150 (stage 2) after about 4.5, and 300 (stage 3) after about 7.
	 * Setting territory_growth_rate instead claims growth_rate / sqrt(size) turfs each time (at least 5): fast at first, then slower.
	 */
	territory_growth_interval = 30 SECONDS
	/**
	 * How many tiles it can travel away from its territory before stopping the chase and returning home.
	 * To be a bit more specific, how far it can travel from its leash_exit, which is the last turf it was on its territory.
	 */
	leash_slack = 5
	// For how long the distortion will stand still before starting to walk back home.
	return_pause = 2 SECONDS
	/**
	 * A list of random effects that will spawn within the distortion's territory.
	 * Could be used to spawn clues, or just random visual effects to make the territory more clear to the players.
	 * The number next to the effect is it's weight, where higher numbers have a higher chance of being picked.
	 * Also, they will start spawning more often as the distortion's territory stage increases.
	 */
	oddities = list(/obj/effect/temp_visual/distortion_oddity/shade = 1, /obj/effect/temp_visual/distortion_oddity/bongy = 2)
	/**
	 * Since in neocity we don't want to offer more roles, advanced distortions have offer_egoist set to FALSE by default
	 * Instead, we will give them this item, which can be sold at the distortion radio for money
	 */
	sin_reward = /obj/item/solidified_sin/gluttony
	var/stage_damage_bonus = 5
	var/list/stage_colors = list("#FFA040", "#FF6020", "#FF2020")

/**
 * You do need if(. == INITIALIZE_HINT_QDEL) on Initialize, since the distortion will qdel itself it it can't find a valid origin turf on spawn.
 * Also, Own() will add anything to the owned list, and will qdel it when the distortion is qdelled, which as when it is killed or undistorted.
 */
/mob/living/simple_animal/hostile/distortion/advanced/papa_bongy/Initialize(mapload)
	. = ..()
	if(. == INITIALIZE_HINT_QDEL)
		return
	Own(new /obj/item/paper/bongy_clue(territory.RandomTurf()))

/**
 * This makes it so whenever he is attacked by something, it will add them to the provoked_by list
 * Allowing him to target them, even if he shares a faction with them. (Useful if you want to make a distortion passive until you break it's rules, and then it will attack you.)
 */
/mob/living/simple_animal/hostile/distortion/advanced/papa_bongy/PostDamageReaction(damage_amount, damage_type, source, attack_type)
	. = ..()
	Provoke(source)

/**
 * This is called whenever the distortion's territory stage changes.
 * This just uses the new stage to increase the damage of the distortion, and change it's color.
 */
/mob/living/simple_animal/hostile/distortion/advanced/papa_bongy/OnStageChange(old_stage, new_stage)
	..()
	melee_damage_lower = initial(melee_damage_lower) + (new_stage * stage_damage_bonus)
	melee_damage_upper = initial(melee_damage_upper) + (new_stage * stage_damage_bonus)
	color = stage_colors[new_stage]
	say("BAWK BAWK!")
/**
 * Inside of this death proc, it calls the Teardown(), which will qdel all of the distortion's owned items.
 * If you also want to register any signals for this distortion to track, you should update Teardown() to Unregister from them as well.
 */
/mob/living/simple_animal/hostile/distortion/advanced/papa_bongy/death(gibbed)
	. = ..()
	animate(src, alpha = 0, time = 5 SECONDS)
	QDEL_IN(src, 5 SECONDS)

/**
 * Distortions normally would have a more complex and interactive way of undistorting, but the core logic is really simple
 * Just call Unmanifest() and it will handle the rest for you.
 */
/mob/living/simple_animal/hostile/distortion/advanced/papa_bongy/attacked_by(obj/item/I, mob/living/user)
	if(!istype(I, /obj/item/food/pizzaslice))
		return ..()
	qdel(I)
	say("Bawk...")
	Unmanifest()

/obj/effect/temp_visual/distortion_oddity/bongy
	name = "bongy"
	desc = "Watch out for randomly appearing chickens! (No worries, they are harmless)"
	icon = 'ModularLobotomy/_Lobotomyicons/tegumobs.dmi'
	icon_state = "bongy"
	duration = 5 SECONDS
	alpha = 0

/obj/effect/temp_visual/distortion_oddity/bongy/Initialize(mapload)
	. = ..()
	icon_state = pick("bongy", "bongy_2", "bongy_3")
	playsound(src, 'sound/distortions/papa_bongy/Bongy_Coin2.ogg', 30, FALSE)
	animate(src, alpha = 255, time = duration * 0.4)
	animate(alpha = 0, time = duration * 0.6)

/obj/item/paper/bongy_clue
	name = "greasy note"
	info = "Son, your momma... She liked... pizza better..."
