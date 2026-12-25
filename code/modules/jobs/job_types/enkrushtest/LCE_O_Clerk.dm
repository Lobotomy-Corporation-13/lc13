/datum/job/assistant/enkrush_operations_clerk
	title = "LCE Operations Clerk"
	faction = "Station"
	total_positions = -1
	spawn_positions = -1
	supervisors = "absolutely everyone"
	selection_color = "#dddddd"
	access = list(ACCESS_ROBOTICS)
	minimal_access = list(ACCESS_ROBOTICS)
	outfit = /datum/outfit/job/assistant
	antag_rep = 7
	display_order = JOB_DISPLAY_ORDER_CLERK
	maptype = "enkephalin_rush"

	liver_traits = list(TRAIT_GREYTIDE_METABOLISM)

	allow_bureaucratic_error = FALSE
	departments = DEPARTMENT_SERVICE
	job_important = "You are a Operations Clerk. You are unable to do work, but are expected to assist Researchers in any way that you can. In your belt are various tools to assist them."

	job_abbreviation = "O-CLK"

	clerk_belts = /obj/item/storage/belt/clerk/agent
