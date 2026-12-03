/obj/machinery/influence_console
	name = "influence console"
	desc = "A console used by major factions in order to keep track and \
		benefit from subjugated minor factions. Use the factions ID card on \
		the machine to make the faction into a tributary."
	icon = 'icons/obj/machines/research.dmi'
	icon_state = "nanite_program_hub"
	resistance_flags = INDESTRUCTIBLE
	anchored = TRUE
	density = TRUE
	//Used to determine if the user owns the console
	var/owner_faction = "the Thumb South"
	var/last_income_time
	var/income = 0
	//Amount of ahn given for each tributary
	var/tribute_income = 200
	//tribtaries is a term used for someone who pays tribute. These factions are allied and contribute to payout.
	var/list/tribtaries = list()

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

	if(last_income_time)
		//Income is every 20 minutes
		var/catchup_income = trunc(IncomeTime(last_income_time) / 20)
		if(catchup_income)
			AdjustMonies(catchup_income * tribute_income)
			last_income_time = world.time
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
		if(usr)
			Subjagate(usr)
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
	. = "|Welcome [user.job]| <br>"
	var/datum/city_faction/cf = ReturnCityFaction(user.job)
	if(cf.name == owner_faction)
		. = "|Current ahn stored:"
		GENERAL_BUTTON(src,"reclaimAhn",1,"[income]")
		. += "|Minutes Until Next Tribute:[20 - IncomeTime(last_income_time)]|<br>\
			Current tribtaries: <br>"
		var/list/tributer_list = ReturnTribtaries()
		for(var/i in tributer_list)
			. += "[i] <br>"
		. += "Tribute Income is [length(tributer_list) * tribute_income]"
		return

	GENERAL_BUTTON(src,"subjagate",user,"Become Subsidiary?")

/*--------\
|Technical|
\--------*/
//TELL ME WHAT FACTION THIS ONE BELONGS TO
/obj/machinery/influence_console/proc/ReturnCityFaction(job_name)
	var/list/active_factions = SScity_factions.ReturnActiveFactions()
	for(var/datum/city_faction/cf in active_factions)
		var/list/units = cf.members
		for(var/jobber in units)
			var/datum/job/J = jobber
			if(J.title == job_name)
				return cf

/obj/machinery/influence_console/proc/Subjagate(mob/living/L)
	var/job = L.job
	var/datum/city_faction/cf = ReturnCityFaction(job)
	if(!(cf.name in tribtaries) && cf.name != owner_faction)
		tribtaries += cf.name

/obj/machinery/influence_console/proc/IncomeTime(last_time = 0)
	return trunc((world.time - last_time) / (1 MINUTES))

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
/obj/machinery/influence_console/proc/ReturnTribtaries()
	var/list/active_factions = SScity_factions.ReturnActiveFactions()
	var/list/actually_active_factions = list()
	for(var/datum/city_faction/C in active_factions)
		var/living_members = C.Headcount()
		if(!living_members)
			continue
		var/faction_name = C.name
		if(!(faction_name in tribtaries))
			continue
		actually_active_factions += C.name
	tribtaries = actually_active_factions & tribtaries
	return tribtaries
