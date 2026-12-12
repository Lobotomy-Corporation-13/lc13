#define CITY_INFLU_BUTTON(topic, topic_detail, desc_text) " <A href='byond://?src=[REF(src)];[topic]=[topic_detail]'>[desc_text]</A>"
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

//Used to determine if the user owns the console
	var/owner_faction

//Numerical Variables
	var/last_income_time
	var/income = 0
	//Delay between payments in minutes
	var/income_delay = 7
	//Amount of ahn given for each tributary
	var/tribute_income = 200
	//For producing influence scanners
	var/fabricator_cooldown = 0

//Button Effecting Variables
	//Last Major Choice Mob Tag List
	var/list/major_choicers = list()

//Critical Component Lists
	/*
	* tributaries is a term used for someone who pays tribute.
	* These factions are allied and contribute to payout.
	* The assigned values are the time that the faction joined,
	* this is to prevent having several factions join and gain
	* profits as if they all joined at the same time.
	*/
	var/static/list/tributaries = list()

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

	if(href_list["forgive"])
		var/faction_name = href_list["forgive"]
		if(faction_name)
			var/amt_to_forgive = input(usr, "FORGIVE AMOUNT", "FORGIVE DEBT") as null|num
			if(amt_to_forgive)
				var/debt_amt = ReturnDebt(faction_name)
				var/formatted_credits = clamp(amt_to_forgive, 0, debt_amt)
				if(formatted_credits > 0)
					AdjustDebt(faction_name, -1 * formatted_credits)
		updateUsrDialog()
		return TRUE

	if(href_list["spout"])
		var/faction_name = href_list["spout"]
		var/debtors_debt = ReturnDebt(faction_name)
		if(faction_name)
			//This is mainly for audiable justification
			say("Dear [faction_name], you currently owe [owner_faction] [debtors_debt] Ahn")
		updateUsrDialog()
		return TRUE

	if(href_list["register"])
		var/faction_name = href_list["register"]
		if(faction_name)
			var/datum/city_faction_profile/profile = RegisterFaction(usr)
			profile.has_console = TRUE
			owner_faction = faction_name
		updateUsrDialog()
		return TRUE

	if(href_list["subjagate"])
		var/job_name = href_list["subjagate"]
		if(job_name)
			say("Welcome to the family [job_name]")
			AlterLoyalty(usr, owner_faction)
			MadeChoiceTime(usr)
			playsound(get_turf(src), 'sound/machines/terminal_prompt_confirm.ogg', 50, TRUE)
		updateUsrDialog()
		return TRUE

	if(href_list["break"])
		var/job_name = href_list["break"]
		if(job_name)
			AlterLoyalty(usr)
			MadeChoiceTime(usr)
			playsound(get_turf(src), 'sound/machines/terminal_prompt_confirm.ogg', 50, TRUE)
		updateUsrDialog()
		return TRUE

	if(href_list["print"])
		new /obj/item/influence_scanner(get_turf(src))
		fabricator_cooldown = world.time + (10 SECONDS)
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

	if(!owner_faction)
		var/isleader = ReturnCityFaction(user.job, TRUE)
		if(isleader)
			return RegistrationUI(user, isleader)
		else
			. += "Please present a faction leader to register console.<br>"
			return

	if(!last_income_time)
		last_income_time = world.time

	if(income_delay - IncomeTime(last_income_time) <= 0)
		ReturnOwedTribute()
		last_income_time = world.time

	. = "|[owner_faction] Influence Console|Welcome [user.job]| <br>"
	var/datum/city_faction/cf = ReturnCityFaction(user.job)
	if(!cf)
		return "ERROR_404:FACTION"

	if(fabricator_cooldown <= world.time)
		. += CITY_INFLU_BUTTON("print","","Print Influence Scanner")
		. += "<br>"

	//If part of owner faction show the REAL stuff.
	if(cf.name == owner_faction)
		. = "|Current ahn stored:"
		. += CITY_INFLU_BUTTON("reclaimAhn",1,"[income]")
		. += "|Minutes Until Next Tribute:[income_delay - IncomeTime(last_income_time)]|<br>\
			Registered Factions: <br>"
		for(var/i in tributaries)
			. += FormatListUI(i)
		var/list/tributer_list = ReturnTributaries()
		. += "Tribute Income is [length(tributer_list) * tribute_income] per [income_delay] minutes"
		return

	var/major_choice_time_left = MadeChoiceCooldown(user)

	var/datum/city_faction_profile/faction_profile
	if(cf.name in tributaries)
		faction_profile = tributaries[cf.name]

	var/loyal_to_owner = FALSE
	if(faction_profile)
		loyal_to_owner = (faction_profile.loyalty == owner_faction ? TRUE : FALSE)


	if(loyal_to_owner)
		. += "Welcome to the family [user].<br>"

	if(!major_choice_time_left)
		if(loyal_to_owner)
			. += CITY_INFLU_BUTTON("break","[user.job]","Break contract with [owner_faction]?")
		else
			if(faction_profile.loyalty in tributaries)
				var/datum/city_faction_profile/master_profile = tributaries[faction_profile.loyalty]
				//In order to avoid circular pledges where the master pledges to his tributaries.
				if(master_profile.loyalty == faction_profile.name)
					return
				. += CITY_INFLU_BUTTON("subjagate","[user.job]","Sign contract with [owner_faction]?")
		return

	. += "Minutes Until Contract Reconsideration:[major_choice_time_left * -1]"

/obj/machinery/influence_console/proc/RegistrationUI(mob/living/user, datum/city_faction/cf)
	var/datum/city_faction_profile/profile = RegisterFaction(user)
	if(profile.has_console)
		. += "Faction already has a Influence Console. \
			Please contact customer support to alter has_console \
			in tributaries profile if incorrect."
		return
	. += CITY_INFLU_BUTTON("register","[cf.name]","Register Console under [cf.name]?")

/obj/machinery/influence_console/proc/FormatListUI(faction_name, remote)
	var/datum/city_faction_profile/profile = tributaries[faction_name]
	var/loyal_to_owner = (profile.loyalty == owner_faction ? TRUE : FALSE)
	var/debt_text = ""
	if(loyal_to_owner)
		debt_text = profile.ReturnDebt()
	else if(!isnull(profile.loyalty))
		debt_text = "Loyal to [profile.loyalty]"

	. += span_notice("[faction_name]|[debt_text]")
	if(loyal_to_owner && !remote)
		. += CITY_INFLU_BUTTON("forgive",faction_name,"Forgive Debt")
		. += "|"
		. += CITY_INFLU_BUTTON("spout",faction_name,"Play Audio of Debt")
		. += "|"
	. += "<br>"

/*--------------\
|Faction Related|
\--------------*/
/obj/machinery/influence_console/proc/RegisterFaction(mob/living/applier)
	var/datum/city_faction/cf = ReturnCityFaction(applier.job)
	var/datum/city_faction_profile/profile
	if(!(cf.name in tributaries))
		profile = new(cf.name)
		tributaries += cf.name
		tributaries[cf.name] = profile
	return tributaries[cf.name]

//TELL ME WHAT FACTION THIS ONE BELONGS TO
/obj/machinery/influence_console/proc/ReturnCityFaction(job_name, only_find_leader = FALSE)
	if(only_find_leader && !(job_name in GLOB.command_positions))
		return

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

		if(only_find_leader)
			continue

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
* Code for adding and removing loyalties -IP
*/
/obj/machinery/influence_console/proc/AlterLoyalty(mob/living/user, loyal_target)
	if(!user)
		return
	var/datum/city_faction_profile/profile = RegisterFaction(user)
	if(!profile)
		return
	profile.Pledge(loyal_target)

//Remember to put code in here to detect if a faction got wiped out.
/obj/machinery/influence_console/proc/ReturnTributaries()
	var/list/loyal_tributaries = list()
	for(var/i in tributaries)
		var/datum/city_faction_profile/profile = tributaries[i]
		if(profile.loyalty == owner_faction)
			loyal_tributaries += i
			loyal_tributaries[i] = profile
	return loyal_tributaries

/*
* Returns the amount of tribute from tributaries
* based on the time they signed up.
*/
/obj/machinery/influence_console/proc/ReturnOwedTribute()
	var/tribute_amt = 0
	var/list/tribute_factions = ReturnTributaries()
	//Income is every income_delay
	for(var/faction in tribute_factions)
		var/datum/city_faction_profile/cf = tribute_factions[faction]
		cf.AccumulateDebt(income_delay, tribute_income)

	return tribute_amt

/*--------\
|Technical|
\--------*/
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

/obj/machinery/influence_console/proc/ReturnDebt(faction)
	var/datum/city_faction_profile/cf = tributaries[faction]
	return cf.ReturnDebt()

/obj/machinery/influence_console/proc/AdjustDebt(faction, new_monies)
	var/datum/city_faction_profile/cf = tributaries[faction]
	cf.AdjustDebt(new_monies)
	return cf

/obj/machinery/influence_console/proc/AdjustMonies(new_monies)
	income += new_monies
	return income

/obj/machinery/influence_console/proc/RefundMonies(refund_monies)
	if(refund_monies <= 0)
		return
	var/obj/item/holochip/holochip = new (get_turf(src))
	holochip.credits = refund_monies
	holochip.name = "[holochip.credits] ahn holochip"
	AdjustMonies(-1 * refund_monies)

/*-----------------\
|City Profile Datum|
\-----------------*/
/datum/city_faction_profile
	var/name
	//Who this faction is pledged to.
	var/loyalty
	//How much debt this faction owes
	var/debt = 0
	//Last Tribute Given
	var/last_tribute
	//If the faction has a influence console
	var/has_console = FALSE

/datum/city_faction_profile/New(faction_name, new_loyalty)
	name = faction_name
	loyalty = new_loyalty
	last_tribute = world.time

/datum/city_faction_profile/proc/Pledge(faction_name)
	if(!faction_name)
		loyalty = null
		return
	loyalty = faction_name

/datum/city_faction_profile/proc/ReturnDebt()
	return debt

/datum/city_faction_profile/proc/AccumulateDebt(payment_delay = 10, debt_amt = 1)
	var/rawtime = trunc((world.time - last_tribute) / (payment_delay MINUTES))
	AdjustDebt(rawtime * debt_amt, TRUE)

/datum/city_faction_profile/proc/AdjustDebt(debt_amt, is_tribute)
	debt += debt_amt
	if(is_tribute)
		last_tribute = world.time

#undef CITY_INFLU_BUTTON

/*----------\
|Remote Item|
\----------*/
/obj/item/influence_scanner
	name = "unlinked influence scanner"
	desc = "A device that links to a factions influence console. \
		Can be used in the field to retrieve money from fallen faction leaders \
		that the user was tributary to. Use in hand to check tributaries debt."
	icon = 'ModularLobotomy/_Lobotomyicons/teguitems.dmi'
	icon_state = "gadget5"
	w_class = WEIGHT_CLASS_SMALL
	force = 5
	var/display_cooldown = 0
	var/datum/city_faction_profile/faction_profile
	var/obj/machinery/influence_console/influ_console

/obj/item/influence_scanner/examine(mob/living/M)
	. = ..()
	if(!influ_console)
		. += span_notice("Requires link to Influence Console.")
	. += span_notice("Currently Linked to [faction_profile ? faction_profile.name : "none"].")
	if(faction_profile)
		. += span_notice("Loyal to [faction_profile.loyalty]")

/obj/item/influence_scanner/Destroy()
	//Just to be safe and avoid hard deletes lets set these to null -IP
	faction_profile = null
	influ_console = null
	return ..()

/obj/item/influence_scanner/attack_self(mob/user)
	. = ..()
	if(!influ_console)
		to_chat(user, "404 missing influence console")
		return
	if(!faction_profile)
		return
	var/dat = ""
	//Please do not spam
	if(display_cooldown > world.time)
		return
	display_cooldown = world.time + (10 SECONDS)
	for(var/i in influ_console.tributaries)
		dat += influ_console.FormatListUI(faction_profile.name, TRUE)
	var/datum/browser/popup = new(user, "Influence", "FactionInfluence", 500, 600)
	popup.set_content(dat)
	popup.open()

/obj/item/influence_scanner/afterattack(atom/target, mob/user, proximity_flag)
	. = ..()
	// Adjacent thing.
	if(proximity_flag == 1)
		if(istype(target, /obj/machinery/influence_console))
			influ_console = target
			LinkToFaction(user, influ_console)
			return

		if(isliving(target))
			if(!faction_profile || !influ_console)
				return

			var/mob/living/L = target
			var/datum/city_faction/CF = influ_console.ReturnCityFaction(L.job, TRUE)
			if(CF)
				if(CF.name == faction_profile.loyalty)
					//reset loyalty var for our faction and spawn some money
					say("Contract with [CF.name] broken, payment issued.")
					faction_profile.Pledge()
					new /obj/item/stack/spacecash/c1000 (get_turf(user))

/obj/item/influence_scanner/proc/LinkToFaction(mob/living/user, obj/machinery/influence_console/IC)
	if(faction_profile)
		return
	if(!user)
		return
	faction_profile = IC.RegisterFaction(user)
	name = "[faction_profile.name] influence scanner"
	to_chat(user, "[src] Linking Complete")
