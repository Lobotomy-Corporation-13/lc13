/*
A quick summary on how the advanced lantern distortion works.

First, as it's territory grows it will create a wall of effects that will prevent light from getting in, and most
things that emmit light inside the territory are turned off or blocked out, such as obj/effect/light_emitter or
/obj/structure/city_prop/lamppost.

Next, once they reach territory stage 1, they will become visible and will have an aura of light around them, dealing
high WHITE/FIRE damage to nearby humans.

Also, while within the territory, every life tick it will check in how much light the human is in. If they are past a
threshold, they will be added to a list, with a awareness value (0-100). It will keep growing as they stay in the light.
Once it reaches 100%, and they are in the territory, a hunt will trigger. Awareness will decay while outside the territory

While a hunt is active, music will play for that human, they will be unable to leave the territory as the fog tiles will
block their movement. The distortion will also know their location 24/7 and chase after them. The chase will end after a set time

Next, when they kill a person, or hit a dead body with their light, they will transform them into a husk, that is unable to leave
the territory, and drops the orginal carbon body on death. Pure flavor

Also, it will spawn NPC husks, that while they are standing in light, they will start burning up. Once they fully burn up, they will
drop a fragment of a faction logo. For now, each logo is split into 7 parts. Once all 7 parts are collected, you can combine them to
form a full logo.

Dropping a full logo near the distortion makes him take it in. Each one makes people gain awareness faster, and makes him take more damage.
Once he holds one from all 3 factions, he will undistort.
*/

/mob/living/simple_animal/hostile/distortion/advanced/lantern
	name = "???"
	desc = "A figure holding a lantern, his light is blinding."
	icon = 'ModularLobotomy/_Lobotomyicons/32x32.dmi'
	icon_state = "lantern"
	maxHealth = 4000
	health = 4000
	fear_level = WAW_LEVEL
	damage_coeff = list(RED_DAMAGE = 0.3, WHITE_DAMAGE = 0.4, BLACK_DAMAGE = 0.2, PALE_DAMAGE = 0.8)
	melee_damage_lower = 0
	melee_damage_upper = 0
	ego_list = list(
		/obj/item/ego_weapon/lamp,
		/obj/item/clothing/suit/armor/ego_gear/waw/lamp,
	)
	gender = MALE
	sin_reward = /obj/item/solidified_sin/wrath
	monolith_abnormality = /mob/living/simple_animal/hostile/abnormality/big_bird
	territory_growth_interval = 10 SECONDS
	territory_growth_rate = 700
	territory_stages = list(500, 1000, 1500)
	leashed = FALSE
	light_range = 7
	light_power = 2
	light_color = "#ffb84a"
	gimmick_stage = 1
	move_to_delay = 4
	var/hidden = FALSE
	// We save their base_resistances here, so we can return to these ones once he is no longer hidden.
	var/datum/dam_coeff/base_resistances
	// all of the machine light sources within our territory
	var/list/fixtures = list()
	var/flicker_interval = 10 SECONDS
	var/next_flicker = 0
	// how many lights flicker
	var/flicker_count = 3
	var/flicker_time_min = 0.5 SECONDS
	var/flicker_time_max = 1.5 SECONDS
	// all of the streetlights within our territory
	var/list/lamps = list()
	// the max amount of tiles that can be claimed at one time...
	var/growth_max = 25
	// ... but it grows pretty quickly
	var/pulse_interval = 2 SECONDS
	// the range in which people nearby the distortion take damage
	var/burn_range = 5
	// The amount if damage each pulse deals
	var/burn_white = 40
	// how much it gets reduced per tile away from the distortion
	var/burn_white_falloff = 4.5
	var/burn_fire = 4
	var/burn_fire_falloff = 0.45
	// how much less damage it deals, if you are not facing the distortion directly
	var/burn_look_away = 0.5
	// who is currently in the territory, gets cleaned and reset every life tick
	var/list/people_in_territory = list()
	// humans with awareness, and how much they have it. Looks like this in game:
	// awareness = list(
	//	"Alice Moreau" = 100,
	//	"Ben Okafor" = 46.5,
	//	"Carla Vance" = 0,
	// )
	var/list/awareness = list()
	var/awareness_max = 100
	var/awareness_dark = 0.1
	// how much awareness is gained per tick, if in a brigh enough tile
	var/awareness_gain = 10
	// how much is lost while outside the territory per tick
	var/awareness_decay = 10
	var/eye_stages = 6
	// the current human we are chasing
	var/mob/living/carbon/human/hunted
	var/chasing = FALSE
	var/chase_windup = 3.7 SECONDS
	var/chase_duration = 68.5 SECONDS
	var/chase_timer
	var/chase_music = 'sound/distortions/lantern_chase.ogg'
	var/chase_volume = 50
	var/chase_channel
	// how long is the do_after, after walking into a fog tile while chased to teleport to another fog tile
	var/fog_escape_time = 6 SECONDS
	// the delay before the distortion teleports on top of you, after teleporting with the fog tile
	var/follow_time = 3 SECONDS
	var/chase_speed_ratio = 1.1
	// if the hunted target is futher then this amount of tiles, teleport on top of them
	var/follow_distance = 15
	var/follow_timer
	var/obj/effect/temp_visual/lantern_follow/follow_warning
	// what are the factions we can add to factions list, I need to do it this way, to have a place to store in round created lists.
	var/list/faction_types = list(
		/datum/lantern_faction/office,
		/datum/lantern_faction/rats,
		/datum/lantern_faction/workshop,
	)
	var/list/factions = list()
	var/npc_husk_max = 12
	var/husk_spawn_cooldown = 0
	// the delay before a new husk can spawn
	var/husk_spawn_cooldown_time = 6 SECONDS
	// world.time at which each person can be turned into a husk again, by real_name
	var/list/revive_cooldowns = list()
	// how long after their husk dies before we can bring them back again
	var/revive_cooldown_time = 30 SECONDS
	// current logos we are holding
	var/list/logos = list()
	// how far away we check, to see is a logo is near us to pick up
	var/take_range = 3
	// how much faster people gain awareness per logo we hold
	var/logo_awareness_gain = 10
	// added to each of our damage coefficients per logo we hold
	var/resistance_step = 1
	// shown to everyone in the territory for the first, second and third logo we take
	var/list/logo_messages = list(
		"You dig up what should stay buried.",
		"More traitors. I see you all.",
		"I lost the way in favor of my own light...",
	)
	var/logo_message_time = 5 SECONDS
	var/undistorting = FALSE
	var/undistort_time = 10 SECONDS

/mob/living/simple_animal/hostile/distortion/advanced/lantern/Initialize(mapload)
	. = ..()
	if(!territory)
		return
	base_resistances = unmodified_damage_coeff_datum
	Hide()
	UpdateFog()
	LimitGrowth()
	for(var/faction_type in faction_types)
		factions += new faction_type
	next_flicker = world.time + flicker_interval

/mob/living/simple_animal/hostile/distortion/advanced/lantern/Life()
	. = ..()
	if(!. || !territory)
		return
	GatherPeople() // does a GLOB.human_list check, and adds people in the territory to a people_in_territory list.
	FlickerFixtures() // checks a cooldown, and then flickers lights
	if(!hidden && !undistorting) // while hidden, we do none of this
		Pulse() // deals a decent amount of damage to nearby humans
		GainAwareness() // give humans in people_in_territory awareness, based on their light.
		UpdateHunt() // if we are in a hunt, updated our movement speed to match the target
		SpawnHusks() // spawn husks if they are off cooldown
		TakeLogos() // if they have a logo near them, pick it up
	UpdateScreens() // gives people in territory a spooky overlay, and the eye to show their awareness
	people_in_territory.Cut()

/mob/living/simple_animal/hostile/distortion/advanced/lantern/Teardown()
	RelightLamps()
	RelightFixtures()
	ClearAllScreens()
	return ..()

// I don't really want him to start hunting while the territory is too small, so we are going to hide him until it is large enough
/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/Hide()
	hidden = TRUE
	invisibility = INVISIBILITY_OBSERVER
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	density = FALSE
	fear_level = 0
	obj_damage = 0
	set_light_on(FALSE)
	update_light()
	faction += "neutral"
	ChangeResistances(list(RED_DAMAGE = 0, WHITE_DAMAGE = 0, BLACK_DAMAGE = 0, PALE_DAMAGE = 0, BRUTE = 0, FIRE = 0))

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/Reveal()
	hidden = FALSE
	alpha = 0
	invisibility = initial(invisibility)
	mouse_opacity = initial(mouse_opacity)
	density = initial(density)
	fear_level = initial(fear_level)
	obj_damage = initial(obj_damage)
	set_light_on(TRUE)
	update_light()
	faction -= "neutral"
	ChangeResistances(base_resistances.getList())
	animate(src, alpha = 255, time = 3 SECONDS)

/mob/living/simple_animal/hostile/distortion/advanced/lantern/OnStageChange(old_stage, new_stage)
	if(hidden && new_stage >= gimmick_stage)
		Reveal()

/mob/living/simple_animal/hostile/distortion/advanced/lantern/proc/LimitGrowth()
	territory.growth_rate = min(territory_growth_rate, growth_max * sqrt(max(1, territory.Size())))

/mob/living/simple_animal/hostile/distortion/advanced/lantern/Move(atom/newloc)
	if(undistorting)
		return FALSE
	if(territory && !territory.Contains(newloc))
		return FALSE
	return ..()

// Used for picking if lantern is able to chase someone or not.
/mob/living/simple_animal/hostile/distortion/advanced/lantern/CanAttack(atom/the_target)
	if(hidden)
		return FALSE
	if(hunted && (the_target != hunted || !chasing))
		return FALSE
	if(territory && !territory.Contains(get_turf(the_target)))
		return FALSE
	return ..()

// If they are currently cashing someone, they will only be able to pick the hunted person no matter how far away they are.
/mob/living/simple_animal/hostile/distortion/advanced/lantern/ListTargets(max_range = vision_range)
	. = ..()
	if(chasing && hunted)
		. |= hunted

/mob/living/simple_animal/hostile/distortion/advanced/lantern/AttackingTarget(atom/attacked_target)
	return FALSE

// Making sure that he doesn't take damage from random stray AoE attacks while hidden.
/mob/living/simple_animal/hostile/distortion/advanced/lantern/adjustHealth(amount, updating_health = TRUE, forced = FALSE)
	if(hidden && amount > 0)
		amount = 0
	return ..()
