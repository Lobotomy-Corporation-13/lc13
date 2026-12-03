//This file contains the components of the facility functions that you can fix.

//Warning very W.I.P. code probs nothing of this is final since this is for texting.

/obj/machinery/enkrush_func
	density = TRUE
	anchored = TRUE
	var/department
	var/repaired = FALSE
	var/fixed_state = "exonet_node"
	var/fix_announcement

//Unless we make a more complex way to fix them, I suggest adding a required item to fix, atleast for now. Maybe we can implement something like that later?
//	var/required_item


//Checks if a certain department was fixed. If it was, return FALSE, if not. Return TRUE.
/proc/func_check(department)
	if(SSmaptype.maptype == "enkephalin_rush" && SSlobotomy_corp.fixed_departments[department] == FALSE)
		return TRUE
	else
		return FALSE

/obj/machinery/enkrush_func/proc/fix_department(user, announcement)
	icon_state = fixed_state
	repaired = TRUE
	balloon_alert(user, "You fix the [src].")
	SSlobotomy_corp.fixed_departments[department] = TRUE
	priority_announce(announcement ,"Facility Announcement")

/obj/machinery/enkrush_func/attackby(obj/item/P, mob/user, params)
	if(repaired == FALSE)
		if(!fix_announcement)
			fix_announcement = "The [src] has been fixed."
		fix_department(user, fix_announcement)
		return

/obj/machinery/enkrush_func/info
	name = "Information Processing Console"
	icon_state = "exonet_node_off"
	fixed_state = "exonet_node"
	department = "Information"

/obj/machinery/enkrush_func/safety
	name = "Central Regenerator Unit"
	icon_state = "exonet_node_off"
	department = "Safety"

/obj/machinery/enkrush_func/training
	name = "Agent Training Optimization Algorithm Server"
	icon_state = "exonet_node_off"
	department = "Training"

/obj/machinery/enkrush_func/
	name = "Disciplinary Whatever Come Up For A Better Name Before The Test"
	icon_state = "exonet_node_off"
	department = "Disciplinary"

/obj/machinery/enkrush_func/control
	name = "Control Department Whatevs"
	icon_state = "exonet_node_off"
	department = "Control"

/obj/machinery/enkrush_func/control/fix_department()
	..()
	for(var/client/C in GLOB.clients)
		if(istype(C.mob, /mob/living/carbon))
			C.mob:attributes["Fortitude"].level_buff -= ENKRUSH_DEBUFF
			C.mob:attributes["Prudence"].level_buff -= ENKRUSH_DEBUFF


/obj/machinery/enkrush_func/training/fix_department()
	..()
	for(var/client/C in GLOB.clients)
		if(istype(C.mob, /mob/living/carbon))
			C.mob:attributes["Temperance"].level_buff -= ENKRUSH_DEBUFF

/obj/machinery/door/poddoor/ert/enkrush
	desc = "A heavy duty blast door. It seems that it won't open until all the departments are fixed."
	id = "enkrush1"

/obj/machinery/door/poddoor/ert/enkrush/all
	id = "enkrush2"

/obj/machinery/button/door/indestructible/enkrush
	id = "enkrush1"
	//If all five deps are needed.
	var/five_departments = FALSE

/obj/machinery/button/door/indestructible/enkrush/all
	id = "enkrush2"
	five_departments = TRUE

/obj/machinery/button/door/indestructible/enkrush/attack_hand()
	var/fixed_departments_total = 0
	var/i
	say("Part 1 works.")
	for(i=0, i<5, i++)
		say("      Part      2      works.")
		if(SSlobotomy_corp.fixed_departments[i])
			fixed_departments_total ++
		say(fixed_departments_total)
	if(fixed_departments_total >= 4 && !five_departments)
		..()
	if(fixed_departments_total >= 5 && five_departments)
		..()
		return
	say("UNAUTHORIZED ACCESS: SITE LOCKDOWN IN PROGRESS")
