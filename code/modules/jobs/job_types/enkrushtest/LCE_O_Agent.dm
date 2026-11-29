/datum/job/enkrush_operations
	title = "LCE Operations Agent"
	department_head = list("LCE Operations Officer")
	faction = "Station"
	total_positions = -1
	spawn_positions = -1
	supervisors = "The Operations Officer and Captain"
	selection_color = "#ccaaaa"
	exp_requirements = 240
	exp_type = EXP_TYPE_SECURITY
	exp_type_department = EXP_TYPE_SECURITY
	minimal_player_age = 1

	outfit = /datum/outfit/job/agent
	display_order = JOB_DISPLAY_ORDER_AGENT
	maptype = "enkephalin_rush"

	access = list() // LC13:To-Do
	minimal_access = list()

	allow_bureaucratic_error = FALSE
	departments = DEPARTMENT_SECURITY

	job_important = "You are a Limbus Company Enkephalin Researcher. As a member of the Operations division, your job is to work on and suppress Abnormalities, and secondarily to repair the damaged Lobotomy Corporation Branch. Use :h to talk on your departmental radio."

	job_abbreviation = "O-AGT"

	/// Values set in after_spawn() depending on var/normal_attribute_level and abnormality number per total abnormality cells
	roundstart_attributes = list(FORTITUDE_ATTRIBUTE, PRUDENCE_ATTRIBUTE, TEMPERANCE_ATTRIBUTE, JUSTICE_ATTRIBUTE)
	var/normal_attribute_level = 20 // Scales with round time & facility upgrades
