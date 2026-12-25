/datum/lantern_faction
	var/key
	var/name
	var/list/parts = list()
	var/list/lines = list()
	var/list/queue = list()

/datum/lantern_faction/New()
	. = ..()
	for(var/i in 1 to length(parts))
		queue += i

/datum/lantern_faction/office
	key = "office"
	name = "the Lantern Office"
	parts = list(
		"Met the capo's man again tonight. He did not ask where we sleep. He already knew.",
		"Do not tell the boss. If he finds out we are talking to the Thumb, it is over for all of us.",
		"Paid the first half. Every cent the office had left, and the lantern's oil money too.",
		"The capo wants the man with the lantern. Nobody else. That was always the deal.",
		"We offered him everything we own instead. The man laughed, then said he would take it to the capo.",
		"If the price is our lives instead of his, then that is the price. He would never let us pay it, so he will never know.",
		"Tell him we kept the light on for him. Tell him we were not hiding from him. We were hiding him.",
	)
	lines = list(
		"We kept it from you...",
		"It was for you, boss...",
		"Don't look at us like that.",
	)

/datum/lantern_faction/rats
	key = "rats"
	name = "the Rats"
	parts = list(
		"Took three crates off the lantern office's cart. Easy. They never lock anything.",
		"Thumb soldier paid good for what we told him. Said he'd be back for more.",
		"Everyone underground before midnight. Nobody goes up, no matter what you hear tonight.",
		"Crates were half empty anyway. Bandages and bread. Who steals bread from a Fixer office?",
		"Told the soldier the office moved east. They never moved. He paid for a lie.",
		"The Thumb is collecting what we owe tonight. All of it. In blood if we do not have cash.",
		"Left the bread and bandages by the office door before dawn. They needed it more than we did.",
	)
	lines = list(
		"Wasn't us, wasn't us...",
		"We just wanted to eat.",
		"Lights out, lights out!",
	)

/datum/lantern_faction/workshop
	key = "workshop"
	name = "the Workshop"
	parts = list(
		"Order filled: twelve mags of bullets, Thumb seal. The payment should be received soon...",
		"The capo's soldatos want more by the end of the month. Looks like they are planning a raid soon, they never ordered this much before.",
		"Close the shutters to the workshop. It's time to pay back a favor.",
		"Every bullet in the second order was tempered with...",
		"Most of them should evaporate after a few shots. This should be able to fool the capo's soldatos.",
		"If they find out, they will burn the shop with us inside.. So we hide, and we wait.",
		"We tried to protect the people under that lantern. They have saved our lives before... only fair to pay them back.",
	)
	lines = list(
		"The bullets were bad, I swear...",
		"Close the shutters!",
		"We never meant them to work.",
	)

/obj/item/lantern_fragment
	name = "burnt fragment"
	desc = "A scorched scrap torn from something bigger. Writing is still visible on it."
	icon = 'ModularLobotomy/_Lobotomyicons/lantern_distortion.dmi'
	icon_state = null
	w_class = WEIGHT_CLASS_TINY
	resistance_flags = FLAMMABLE
	max_integrity = 50
	custom_fire_overlay = "paper_onfire_overlay"
	var/datum/lantern_faction/faction
	var/list/held = list()
	var/complete = FALSE

/obj/item/lantern_fragment/Initialize(mapload, datum/lantern_faction/new_faction, part)
	. = ..()
	if(!new_faction)
		return INITIALIZE_HINT_QDEL
	faction = new_faction
	held += part
	update_icon()

/obj/item/lantern_fragment/update_overlays()
	. = ..()
	for(var/part in held)
		. += "lantern_logo_[faction.key]_[part]"

/obj/item/lantern_fragment/examine(mob/user)
	. = ..()
	if(!in_range(user, src) && !isobserver(user))
		. += span_warning("You're too far away to read it!")
		return
	. += span_notice("It appears to have inscription on it's back...")
	for(var/i in 1 to length(faction.parts))
		if(i in held)
			. += span_notice("\"[faction.parts[i]]\"")

/obj/item/lantern_fragment/attackby(obj/item/I, mob/living/user, params)
	if(!istype(I, /obj/item/lantern_fragment))
		return ..()
	var/obj/item/lantern_fragment/other = I
	if(other.faction != faction)
		to_chat(user, span_warning("The edges don't fit."))
		return TRUE
	held |= other.held
	other.held.Cut()
	qdel(other)
	to_chat(user, span_notice("You fit the pieces together."))
	if(length(held) == length(faction.parts))
		Complete()
	update_icon()
	return TRUE

/obj/item/lantern_fragment/proc/Complete()
	complete = TRUE
	name = "logo of [faction.name]"
	desc = "A whole logo, pieced back together from burnt scraps. It no longer catches fire."
	resistance_flags &= ~FLAMMABLE

/obj/item/lantern_fragment/Destroy()
	if(faction)
		faction.queue |= held
	faction = null
	return ..()
