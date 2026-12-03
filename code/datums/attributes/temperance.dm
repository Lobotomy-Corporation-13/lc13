/datum/attribute/temperance
	name = TEMPERANCE_ATTRIBUTE
	desc = "Attribute responsible for work speed and success rate."
	affected_stats = list("Work Modifier") //todo: split into work chance and work speed.

/datum/attribute/temperance/New()
	level_buff = func_check("Training") ? ENKRUSH_DEBUFF : ENKRUSH_ZERO
