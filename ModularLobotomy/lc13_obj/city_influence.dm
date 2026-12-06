/obj/machinery/influence_console
	name = "influence console"
	desc = "A console used by major factions in order to keep track and \
		benefit from subjugated minor factions. A faction leader must \
		be coersed into signing up as a tributary on this console."
	icon = 'icons/obj/machines/research.dmi'
	icon_state = "nanite_program_hub"
	resistance_flags = INDESTRUCTIBLE
	anchored = TRUE
	density = TRUE
	var/last_income_time
	var/income = 0
	//Used to determine if the user owns the console
	var/owner_faction = "the Thumb South"
	//Delay between payments in minutes
	var/income_delay = 10
	//Amount of ahn given for each tributary
	var/tribute_income = 200
	//tributaries is a term used for someone who pays tribute. These factions are allied and contribute to payout.
	var/list/tributaries = list()
	//Last Major Choice Mob Tag List
	var/list/major_choicers = list()

//Stolen from nanite_program_hub.dm
/obj/machinery/influence_console/update_overlays()
	. = ..()
	SSvis_overlays.remove_vis_overlay(src, managed_vis_overlays)
	SSvis_overlays.add_vis_overlay(src, icon, "nanite_program_hub_on", layer, plane)
	SSvis_overlays.add_vis_overlay(src, icon, "nanite_program_hub_on", EMISSIVE_LAYER, EMISSIVE_PLANE)

/obj/machinery/influence_console/ui_interact(mob/user)
	. = ..()
	if(isliving(user))
		playsound(src, 'sound/machines/terminal_prompt_confirm.ogg', 50, FALSE)

	var/dat = UIProc(user)
	var/datum/browser/popup = new(user, "Influence", "FactionInfluence", 500, 600)
	popup.set_content(dat)
	popup.open()
	return

/obj/machinery/influence_console/Topic(href, href_list)
	. = ..()
	if(.)
		return .
	if(!ishuman(usr))
		return
	usr.set_machine(src)
	add_fingerprint(usr)

	if(href_list["subjagate"])
		var/job_name = href_list["subjagate"]
		if(job_name)
			say("Welcome to the family [job_name]")
			Subjagate(job_name)
			MadeChoiceTime(usr)
			playsound(get_turf(src), 'sound/machines/terminal_prompt_confirm.ogg', 50, TRUE)
		updateUsrDialog()
		return TRUE

	if(href_list["break"])
		var/job_name = href_list["break"]
		if(job_name)
			BreakAway(job_name)
			MadeChoiceTime(usr)
			playsound(get_turf(src), 'sound/machines/terminal_prompt_confirm.ogg', 50, TRUE)
		updateUsrDialog()
		return TRUE

	if(href_list["reclaimAhn"])
		var/credits = input(usr, "WITHDRAWL AMOUNT", "WITHDRAW AHN") as null|num
		if(credits)
			var/formatted_credits = clamp(credits, 0, income)
			if(formatted_credits > 0)
				RefundMonies(formatted_credits)
				updateUsrDialog()
		return TRUE
/*-------------\
|User Interface|
\-------------*/

/obj/machinery/influence_console/proc/UIProc(mob/living/user)
	if(!user)
		return "ERROR_404:USER"

	if(last_income_time)
		//Income is every income_delay
		var/catchup_income = trunc(IncomeTime(last_income_time) / income_delay)
		if(catchup_income > 0)
			AdjustMonies(catchup_income * tribute_income)
			last_income_time = world.time
	else
		last_income_time = world.time

	. = "|[owner_faction] Influence Console|Welcome [user.job]| <br>"
	var/datum/city_faction/cf = ReturnCityFaction(user.job)
	if(!cf)
		return "ERROR_404:FACTION"


	//If part of owner faction show the REAL stuff.
	if(cf.name == owner_faction)
		. = "|Current ahn stored:"
		GENERAL_BUTTON(REF(src),"reclaimAhn",1,"[income]")
		. += "|Minutes Until Next Tribute:[income_delay - IncomeTime(last_income_time)]|<br>\
			Current tributaries: <br>"
		var/list/tributer_list = ReturnTributaries()
		for(var/i in tributer_list)
			. += span_notice("[i] <br>")
		. += "Tribute Income is [length(tributer_list) * tribute_income]"
		return

	var/major_choice_time_left = MadeChoiceCooldown(user)


	if(cf.name in tributaries)
		. += "Welcome to the family.<br>"

	if(!major_choice_time_left)
		if(cf.name in tributaries)
			GENERAL_BUTTON(REF(src),"break","[user.job]","Break contract with [owner_faction]?")
		else
			GENERAL_BUTTON(REF(src),"subjagate","[user.job]","Sign contract with [owner_faction]?")
		return

	. += "<br>Minutes Until Contract Reconsideration:[major_choice_time_left * -1]"

/*--------\
|Technical|
\--------*/
//TELL ME WHAT FACTION THIS ONE BELONGS TO
/obj/machinery/influence_console/proc/ReturnCityFaction(job_name)
	var/list/active_factions = SScity_factions.ReturnActiveFactions()
	for(var/datum/city_faction/cf in active_factions)
		/*
		* Leader is not listed as a member for some reason
		* so i have to check this way.
		*/
		var/datum/job/job_leader_type = cf.leader_job
		if(job_leader_type)
			var/job_leader_name = initial(job_leader_type.title)
			if(job_leader_name == job_name)
				return cf

		/*
		* Okay just check normal members now
		* Remove this if you only want
		* faction leaders to control the
		* console.
		*/
		var/list/units = cf.members
		for(var/jobber in units)
			var/datum/job/J = jobber
			if(J.title == job_name)
				return cf

/*
* I worry that due to my goal of not changing too much of
* prexisting code i am making this the most spaggeti code
* it can possibly be. -IP
*/
/obj/machinery/influence_console/proc/Subjagate(job_title)
	if(!job_title)
		return
	var/datum/city_faction/cf = ReturnCityFaction(job_title)
	if(!cf)
		return job_title
	if(!(cf.name in tributaries))
		tributaries += cf.name
		return cf

//Removes the jobs faction from the tribute list
/obj/machinery/influence_console/proc/BreakAway(job_title)
	if(!job_title)
		return
	var/datum/city_faction/cf = ReturnCityFaction(job_title)
	if(!cf)
		return job_title
	if((cf.name in tributaries))
		tributaries -= cf.name
		return cf

//Return time until income in minutes
/obj/machinery/influence_console/proc/IncomeTime(last_time = 0)
	return trunc((world.time - last_time) / (1 MINUTES))

//Adds mob_tag to the list with the time it had made a choice
/obj/machinery/influence_console/proc/MadeChoiceTime(mob/living/L)
	if(!L)
		return
	var/mob_tag = L.tag
	if(!mob_tag)
		return
	if(!(mob_tag in major_choicers))
		major_choicers += mob_tag
	major_choicers[mob_tag] = world.time + (10 MINUTES)

//Returns time left if the cooldown is not up for major choices
/obj/machinery/influence_console/proc/MadeChoiceCooldown(mob/living/L)
	if(!L)
		return
	var/mob_tag = L.tag
	if(!mob_tag)
		say("ERROR MOBTAG MISSING")
		return
	if(mob_tag in major_choicers)
		var/time_limit = IncomeTime(major_choicers[mob_tag])
		//If less than 10 minutes
		if(time_limit < world)
			return time_limit
	return 0

/obj/machinery/influence_console/proc/AdjustMonies(new_monies)
	income += new_monies

/obj/machinery/influence_console/proc/RefundMonies(refund_monies)
	if(refund_monies <= 0)
		return
	var/obj/item/holochip/holochip = new (get_turf(src))
	holochip.credits = refund_monies
	holochip.name = "[holochip.credits] ahn holochip"
	AdjustMonies(-1 * refund_monies)

//Checks the city_factions subsystem and then returns the factions that are not wiped out.
/obj/machinery/influence_console/proc/ReturnTributaries()
	var/list/active_factions = SScity_factions.ReturnActiveFactions()
	var/list/actually_active_factions = list()
	for(var/datum/city_faction/C in active_factions)
		var/living_members = C.Headcount()
		if(!living_members)
			continue
		var/faction_name = C.name
		if(!(faction_name in tributaries))
			continue
		actually_active_factions += C.name
	tributaries = actually_active_factions.Copy()
	return tributaries
