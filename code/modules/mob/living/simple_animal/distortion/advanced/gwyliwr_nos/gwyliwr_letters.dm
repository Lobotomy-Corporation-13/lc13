// Pick a random person/issue/location, that the players will need to find.
/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/proc/RollIssue()
	current_person = pick(GLOB.first_names - current_person)
	current_issue = pick(issue_pool - current_issue)
	current_location = pick(location_pool - current_location)

// Checks if the inputed word is the same as the correct one, by ignoring lowercase and spaces
/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/proc/SameWord(written, answer)
	return lowertext(trim(html_decode(written))) == lowertext(answer)

// Returns a string which is the letter, along with replacing all "%_____%" spots, with the inputed keywords
/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/proc/WriteLetter(person, issue, location)
	if(!person)
		person = "_____"
	if(!issue)
		issue = "_____"
	if(!location)
		location = "_____"
	var/index = min(correct_letters + 1, length(letter_texts))
	var/text = letter_texts[index]
	text = replacetext(text, "%PERSON%", person)
	text = replacetext(text, "%ISSUE%", issue)
	text = replacetext(text, "%LOCATION%", location)
	return text

// First, removes all posters that we have already placed. Then after getting a list of all available walls,
// we go though the list of posters we have, and pick a random wall to place it on.
/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/proc/PostClippings()
	for(var/obj/structure/sign/poster/gwyliwr_clipping/C in owned)
		qdel(C)
	var/list/walls = ClippingWalls()
	for(var/kind in clipping_texts)
		if(!length(walls))
			return
		var/turf/W = pick_n_take(walls)
		var/obj/structure/sign/poster/gwyliwr_clipping/C = new(W)
		C.icon_state = "clipping_[kind]"
		C.clipping_text = WriteClipping(clipping_texts[kind])
		Own(C)

// Looks though every turf that we own, and check if they have a wall adjacent to them. If they do, they will be added to a list that gets returned.
/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/proc/ClippingWalls()
	var/list/walls = list()
	for(var/turf/T as anything in territory.claimed)
		for(var/dir in GLOB.cardinals)
			var/turf/W = get_step(T, dir)
			if(!isclosedturf(W))
				continue
			if(!(W in walls))
				walls += W
	return walls

// Writes a poster based on the inputed template, and replacing the %_____% with the answers.
// Along with that, we update the header based on how many correct letters have been smoked.
/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/proc/WriteClipping(template)
	var/text = replacetext(template, "%PERSON%", "<b>[current_person]</b>")
	text = replacetext(text, "%ISSUE%", "<b>[current_issue]</b>")
	text = replacetext(text, "%LOCATION%", "<b>[current_location]</b>")
	var/index = min(correct_letters + 1, length(clipping_editions))
	return "<i>The District 25 Courier, [clipping_editions[index]]</i><br><br>[text]"

/obj/structure/sign/poster/gwyliwr_clipping
	name = "news clipping"
	desc = "A clipping from a District 25 paper, pinned to the wall."
	icon = 'ModularLobotomy/_Lobotomyicons/gwyliwr_nos_32.dmi'
	icon_state = "clipping_neighbors"
	never_random = TRUE
	var/clipping_text

/obj/structure/sign/poster/gwyliwr_clipping/Initialize()
	. = ..()
	name = initial(name)
	desc = initial(desc)

/obj/structure/sign/poster/gwyliwr_clipping/attack_hand(mob/user)
	ShowText(user)

/obj/structure/sign/poster/gwyliwr_clipping/examine(mob/user)
	. = ..()
	if(!user.Adjacent(src))
		. += span_notice("The print is too small to read from here.")
		return
	ShowText(user)

// Creates a simple HTML page, which contains the clipping_text, and then opens a window for the user to read it.
/obj/structure/sign/poster/gwyliwr_clipping/proc/ShowText(mob/user)
	var/page = "<html><body style='background-color:#e8e4d8; color:#222; font-family:serif'>[clipping_text]</body></html>"
	user << browse(page, "window=gwyliwr_clipping;size=400x300")

/obj/item/stack/gwyliwr_scrap
	name = "letter scraps"
	singular_name = "letter scrap"
	desc = "Torn, blank pieces of a letter, scorched at the edges. Enough of them might fit back together into a whole page."
	icon = 'ModularLobotomy/_Lobotomyicons/gwyliwr_nos_32.dmi'
	icon_state = "scrap_1"
	max_amount = 20
	w_class = WEIGHT_CLASS_TINY
	full_w_class = WEIGHT_CLASS_TINY
	merge_type = /obj/item/stack/gwyliwr_scrap
	// Weakref is useful here, since it doesn't cause runtime errors it's target is deleted.
	// Instead it just returns a false.
	var/datum/weakref/owner_ref
	var/scraps_per_letter = 4

/obj/item/stack/gwyliwr_scrap/update_icon_state()
	. = ..()
	var/shown = min(amount, scraps_per_letter)
	icon_state = "scrap_[shown]"

/obj/item/stack/gwyliwr_scrap/copy_evidences(obj/item/stack/gwyliwr_scrap/from)
	. = ..()
	if(from.owner_ref)
		owner_ref = from.owner_ref

/obj/item/stack/gwyliwr_scrap/attack_self(mob/user)
	if(amount < scraps_per_letter)
		to_chat(user, span_warning("You need [scraps_per_letter] scraps to piece a letter back together."))
		return
	var/obj/item/gwyliwr_letter/L = new(get_turf(user))
	L.owner_ref = owner_ref
	use(scraps_per_letter)
	user.put_in_hands(L)
	to_chat(user, span_notice("You fit the scraps back together into a letter."))

/obj/item/gwyliwr_letter
	name = "pieced-together letter"
	desc = "Torn scraps fitted back into one page, addressed to the night watcher. The tears still show."
	icon = 'ModularLobotomy/_Lobotomyicons/gwyliwr_nos_32.dmi'
	icon_state = "letter_blank"
	w_class = WEIGHT_CLASS_TINY
	var/datum/weakref/owner_ref
	var/person
	var/issue
	var/location
	var/max_word_length = 30

/obj/item/gwyliwr_letter/proc/GetOwner()
	if(!owner_ref)
		return null
	return owner_ref.resolve()

/obj/item/gwyliwr_letter/proc/IsWritten()
	if(!person)
		return FALSE
	if(!issue)
		return FALSE
	if(!location)
		return FALSE
	return TRUE

// If have a owner and it is not filled in we will offer the user to fill it in. If it is filled in, we open a HTML window to read it.
/obj/item/gwyliwr_letter/attack_self(mob/user)
	var/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/owner = GetOwner()
	if(!owner)
		to_chat(user, span_warning("The words will not stay on the page."))
		return
	if(!IsWritten())
		FillIn(user)
		return
	var/letter_text = owner.WriteLetter(person, issue, location)
	var/page = "<html><body style='background-color:#ddd6c0; color:#2a2838; font-family:cursive'>[letter_text]</body></html>"
	user << browse(page, "window=gwyliwr_letter;size=400x300")

/obj/item/gwyliwr_letter/AltClick(mob/user)
	. = ..()
	if(loc != user)
		return
	if(!GetOwner())
		return
	FillIn(user)

// We check each of the key traits, and ask the user to write what they would like to change it to.
// If they write something new, we will replace the old keyword with the newly written on.
/obj/item/gwyliwr_letter/proc/FillIn(mob/user)
	var/new_person = stripped_input(user, "Who is it for?", "Letter", person, max_word_length)
	if(!new_person)
		return
	var/new_issue = stripped_input(user, "Which machine broke down?", "Letter", issue, max_word_length)
	if(!new_issue)
		return
	var/new_location = stripped_input(user, "Where is it?", "Letter", location, max_word_length)
	if(!new_location)
		return
	if(loc != user)
		return
	person = new_person
	issue = new_issue
	location = new_location
	update_icon()

/obj/item/gwyliwr_letter/update_icon_state()
	if(IsWritten())
		icon_state = "letter_written"
	else
		icon_state = "letter_blank"
	return ..()

/obj/item/gwyliwr_letter/examine(mob/user)
	. = ..()
	var/mob/living/simple_animal/hostile/distortion/advanced/gwyliwr_nos/owner = GetOwner()
	if(!owner)
		return
	. += "<i>[owner.WriteLetter(person, issue, location)]</i>"
	. += span_notice("Alt-click it while holding it to write it again.")
