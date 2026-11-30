// The tied people of Another Day at Work: the boss (red), coworker (blue) and friend (yellow), wrapped in their ties.
// They wander its territory during the gimmick stage, and come out in a group when one of their names is said.
// They hurt sanity instead of health, and when they die they are hanged and pulled up out of sight.

/mob/living/simple_animal/hostile/another_day_tied
	name = "tied figure"
	desc = "Someone wrapped head to toe in ties. You can't tell whose face is underneath."
	icon = 'ModularLobotomy/_Lobotomyicons/another_day_rats.dmi'
	icon_state = "rat_tied_red"
	icon_living = "rat_tied_red"
	icon_dead = "rat_tied_red"
	maxHealth = 250
	health = 250
	damage_coeff = list(RED_DAMAGE = 1, WHITE_DAMAGE = 1, BLACK_DAMAGE = 1, PALE_DAMAGE = 1)
	melee_damage_lower = 0
	melee_damage_upper = 0
	obj_damage = 0
	environment_smash = ENVIRONMENT_SMASH_NONE
	ranged = TRUE
	ranged_cooldown_time = 5 SECONDS
	minimum_distance = 2
	move_to_delay = 4
	del_on_death = FALSE
	speak_emote = list("mutters")
	var/tie_color = "red"
	var/mob/living/simple_animal/hostile/distortion/advanced/another_day/owner
	var/list/base_sprites = list("rat", "rat_knife", "rat_hammer")
	var/fade_in_time = 1 SECONDS
	var/roaming = FALSE
	var/list/lines = list()
	var/list/dismiss_lines = list()
	var/chat_span = "warning"
	var/sp_damage = 10
	var/sanity_floor = 0.1
	var/voice_range = 7
	var/obj/effect/another_day_noose/noose
	var/lift_time = 1 SECONDS
	var/lift_height = 24
	var/hang_pause = 2 SECONDS
	var/pull_time = 2 SECONDS
	var/pull_height = 480

/mob/living/simple_animal/hostile/another_day_tied/Initialize(mapload, mob/living/simple_animal/hostile/distortion/advanced/another_day/new_owner)
	. = ..()
	if(istype(new_owner))
		owner = new_owner
	icon_living = "[pick(base_sprites)]_tied_[tie_color]"
	icon_state = icon_living
	icon_dead = icon_living
	alpha = 0
	animate(src, alpha = 255, time = fade_in_time)

/mob/living/simple_animal/hostile/another_day_tied/Destroy()
	owner = null
	QDEL_NULL(noose)
	return ..()

/mob/living/simple_animal/hostile/another_day_tied/CanAttack(atom/the_target)
	if(!ishuman(the_target))
		return FALSE
	return ..()

/mob/living/simple_animal/hostile/another_day_tied/OpenFire(atom/A)
	if(stat == DEAD || !ishuman(target))
		return
	ranged_cooldown = world.time + ranged_cooldown_time
	face_atom(target)
	Speak(target)

/mob/living/simple_animal/hostile/another_day_tied/AttackingTarget(atom/attacked_target)
	if(!ranged)
		return ..()
	if(ranged_cooldown <= world.time)
		OpenFire(attacked_target)

/mob/living/simple_animal/hostile/another_day_tied/proc/Speak(mob/living/carbon/human/H)
	if(!H.can_hear())
		return
	Address(list(H), replacetext(pick(lines), "%NAME%", H.real_name))
	Hurt(H, sp_damage)

// Fun flavor lines
/mob/living/simple_animal/hostile/another_day_tied/proc/Address(list/listeners, line)
	for(var/mob/living/carbon/human/H in listeners)
		to_chat(H, "<span class='[chat_span]'><b>[src]</b> [pick(speak_emote)], \"<i>[line]</i>\"</span>")

/mob/living/simple_animal/hostile/another_day_tied/proc/Dismiss(mob/living/carbon/human/speaker)
	face_atom(speaker)
	say(replacetext(pick(dismiss_lines), "%NAME%", owner.people["self"]))

// We deal direct SP damage to the target, which making it reduceable or increaseable by WHITE armor/physiology
/mob/living/simple_animal/hostile/another_day_tied/proc/Hurt(mob/living/carbon/human/H, amount)
	new /obj/effect/temp_visual/damage_effect/white(get_turf(H))
	var/drain = max(0, amount * (1 - H.getarmor(null, WHITE_DAMAGE) / 100) * H.physiology.white_mod)
	if(owner)
		// We use the Another Day's WearDown, the rest is a back up if they don't have a owner.
		owner.WearDown(H, drain)
		return
	var/floor_sanity = H.maxSanity * sanity_floor
	if(H.sanityhealth <= floor_sanity)
		return
	H.adjustSanityLoss(min(drain, H.sanityhealth - floor_sanity))

// We have a small death animation for these mobs, which resues the noose from the main distortion.
/mob/living/simple_animal/hostile/another_day_tied/death(gibbed)
	. = ..()
	if(gibbed)
		return
	noose = new(get_turf(src), tie_color)
	visible_message(span_warning("A tie drops out of the air and loops around [src]'s neck."))
	addtimer(CALLBACK(src, PROC_REF(Lift)), noose.fall_time)

/mob/living/simple_animal/hostile/another_day_tied/proc/Lift()
	noose.Tighten()
	animate(src, pixel_z = lift_height, time = lift_time, easing = SINE_EASING | EASE_OUT)
	animate(noose, pixel_y = lift_height, time = lift_time, easing = SINE_EASING | EASE_OUT)
	addtimer(CALLBACK(src, PROC_REF(PullUp)), lift_time + hang_pause)

/mob/living/simple_animal/hostile/another_day_tied/proc/PullUp()
	animate(src, pixel_z = pull_height, alpha = 0, time = pull_time, easing = QUAD_EASING | EASE_IN)
	animate(noose, pixel_y = pull_height, alpha = 0, time = pull_time, easing = QUAD_EASING | EASE_IN)
	QDEL_IN(src, pull_time)

/mob/living/simple_animal/hostile/another_day_tied/red
	name = "tied superior"
	tie_color = "red"
	ranged = FALSE
	minimum_distance = 1
	attack_sound = 'sound/weapons/punch4.ogg'
	melee_damage_lower = 5
	melee_damage_upper = 5
	melee_damage_type = RED_DAMAGE
	lines = list(
		"You're late, %NAME%.",
		"%NAME%. Do better.",
		"Pathetic, %NAME%.",
		"%NAME%, my office.",
		"Disappointing work, %NAME%.",
	)
	dismiss_lines = list(
		"Stop chattering, %NAME%. Focus on your work.",
		"Names won't finish that report, %NAME%. Get back to work.",
		"Did I say you could stop working, %NAME%?",
	)
	var/counter_damage = 5
	var/counter_cooldown = 0
	var/counter_cooldown_time = 1 SECONDS
	var/line_cooldown = 0
	var/line_cooldown_time = 5 SECONDS
	var/list/counter_lines = list(
		"How dare you, %NAME%.",
		"Insubordination, %NAME%.",
		"Back to work, %NAME%.",
	)

/mob/living/simple_animal/hostile/another_day_tied/red/AttackingTarget(atom/attacked_target)
	. = ..()
	if(!. || !ishuman(attacked_target))
		return
	var/mob/living/carbon/human/H = attacked_target
	Scold(H, lines, sp_damage)

/mob/living/simple_animal/hostile/another_day_tied/red/PostDamageReaction(damage_amount, damage_type, source, attack_type)
	. = ..()
	if(!ishuman(source))
		return
	if(stat == DEAD || counter_cooldown > world.time)
		return
	counter_cooldown = world.time + counter_cooldown_time
	Scold(source, counter_lines, counter_damage)

/mob/living/simple_animal/hostile/another_day_tied/red/proc/Scold(mob/living/carbon/human/H, list/from_lines, amount)
	Hurt(H, amount)
	if(line_cooldown > world.time)
		return
	line_cooldown = world.time + line_cooldown_time
	Address(list(H), replacetext(pick(from_lines), "%NAME%", H.real_name))

/mob/living/simple_animal/hostile/another_day_tied/blue
	name = "tied coworker"
	tie_color = "blue"
	sp_damage = 5
	lines = list(
		"Go away, %NAME%.",
		"Not you again, %NAME%.",
		"I'm so tired, %NAME%.",
		"Leave me alone, %NAME%.",
		"All of you, %NAME%.",
	)
	dismiss_lines = list(
		"Forget that, %NAME%. Can you help me with this assignment?",
		"Hey, %NAME%, before that, could you help me finish this assignment?",
		"Don't bother with that, %NAME%. I need help with an assignment.",
	)

/mob/living/simple_animal/hostile/another_day_tied/blue/Speak(mob/living/carbon/human/H)
	new /obj/effect/temp_visual/screech(get_turf(src))
	var/line = replacetext(pick(lines), "%NAME%", H.real_name)
	for(var/mob/living/carbon/human/listener in hearers(voice_range, src))
		if(listener.stat == DEAD || !listener.can_hear())
			continue
		Address(list(listener), line)
		Hurt(listener, sp_damage)

/mob/living/simple_animal/hostile/another_day_tied/yellow
	name = "tied friend"
	tie_color = "yellow"
	chat_span = "nicegreen"
	lines = list(
		"Take a break, %NAME%.",
		"You did well, %NAME%.",
		"Rest now, %NAME%.",
		"I missed you, %NAME%.",
		"Call me, %NAME%.",
	)
	dismiss_lines = list(
		"Shh, %NAME%. Just relax, don't worry about any of that.",
		"It's fine, %NAME%. You don't have to worry about it.",
		"Let it go for tonight, %NAME%. Just relax.",
	)
	var/heal_amount = 2
	var/fragile_stacks = 5

/mob/living/simple_animal/hostile/another_day_tied/yellow/Speak(mob/living/carbon/human/H)
	new /obj/effect/temp_visual/screech(get_turf(src))
	var/line = replacetext(pick(lines), "%NAME%", H.real_name)
	for(var/mob/living/carbon/human/listener in hearers(voice_range, src))
		if(listener.stat == DEAD || !listener.can_hear())
			continue
		Address(list(listener), line)
		listener.adjustSanityLoss(-heal_amount)
		listener.apply_lc_white_fragile(fragile_stacks)
		new /obj/effect/temp_visual/heal(get_turf(listener), "#FFF1B8")

/obj/effect/another_day_noose
	name = "long tie"
	desc = "A tie that reaches up past where the ceiling should be."
	icon = 'ModularLobotomy/_Lobotomyicons/48x96.dmi'
	icon_state = "work_rope_red"
	pixel_x = -8
	base_pixel_x = -8
	pixel_y = 96
	alpha = 0
	layer = BELOW_MOB_LAYER
	anchored = TRUE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	var/tie_color = "red"
	var/mutable_appearance/tie_part
	var/fall_time = 1 SECONDS

/obj/effect/another_day_noose/Initialize(mapload, new_tie_color)
	. = ..()
	if(new_tie_color)
		tie_color = new_tie_color
	icon_state = "work_rope_[tie_color]"
	SetTieLayer(BELOW_MOB_LAYER)
	animate(src, pixel_y = 0, alpha = 255, time = fall_time, easing = QUAD_EASING | EASE_IN)

/obj/effect/another_day_noose/proc/Tighten()
	playsound(src, 'sound/abnormalities/judgementbird/hang.ogg', 50, TRUE)
	SetTieLayer(ABOVE_MOB_LAYER)

/obj/effect/another_day_noose/proc/SetTieLayer(new_layer)
	if(tie_part)
		cut_overlay(tie_part)
	tie_part = mutable_appearance(icon, "work_tie_[tie_color]", new_layer)
	add_overlay(tie_part)

/mob/living/simple_animal/hostile/distortion/advanced/another_day/proc/TiedTick()
	if(territory.stage < gimmick_stage || !PresenceActive() || world.time < next_tied_spawn)
		return
	next_tied_spawn = world.time + tied_spawn_interval
	if(TiedCount() >= tied_cap)
		return
	for(var/i in 1 to 5)
		var/turf/T = territory.RandomTurf()
		if(T.is_blocked_turf(TRUE) || !territory.PlayerNear(T))
			continue
		var/mob/living/simple_animal/hostile/another_day_tied/M = SpawnTied(pick(color_roles), T)
		M.roaming = TRUE
		return

/mob/living/simple_animal/hostile/distortion/advanced/another_day/proc/SpawnTiedGroup(tie_color)
	var/free = MakeTiedRoom(tied_group_size)
	var/list/spots = list()
	for(var/turf/open/T in range(2, src))
		if(T != get_turf(src) && !T.is_blocked_turf(TRUE))
			spots += T
	for(var/i in 1 to min(tied_group_size, free))
		if(!spots.len)
			return
		SpawnTied(tie_color, pick_n_take(spots))

/mob/living/simple_animal/hostile/distortion/advanced/another_day/proc/MakeTiedRoom(needed)
	var/free = tied_cap - TiedCount()
	for(var/mob/living/simple_animal/hostile/another_day_tied/M in owned)
		if(free >= needed)
			break
		if(M.stat == DEAD || !M.roaming)
			continue
		M.death()
		free++
	return free

/mob/living/simple_animal/hostile/distortion/advanced/another_day/proc/SpawnTied(tie_color, turf/T)
	var/path = tied_types[tie_color]
	var/mob/living/simple_animal/hostile/another_day_tied/M = new path(T, src)
	Own(M)
	return M

/mob/living/simple_animal/hostile/distortion/advanced/another_day/proc/WatchingTied()
	for(var/mob/living/simple_animal/hostile/another_day_tied/M in view(tied_watch_range, src))
		if(M.stat == DEAD || M.owner != src)
			continue
		return M

/mob/living/simple_animal/hostile/distortion/advanced/another_day/proc/TiedCount()
	var/count = 0
	for(var/mob/living/simple_animal/hostile/another_day_tied/M in owned)
		if(M.stat != DEAD)
			count++
	return count
