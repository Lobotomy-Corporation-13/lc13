/obj/item/reagent_containers/hypospray/emais
	name = "\improper E.M.A.I.S"
	desc = "The Emergency Medical Aid Injector and Synthesiser is a medical device used by L Corp to quickly administer drugs during emergencies."
	icon_state = "clerkhypo"
	reagent_flags = NONE
	var/list/reagent_ids = list(/datum/reagent/abnormality/sanity_gel,/datum/reagent/abnormality/healing_gel,/datum/reagent/medicine/epinephrine)
	var/list/reagent_names = list()
	var/chem_capacity = 5
	var/list/datum/reagents/reagent_list = list()
	var/list/datum/hypo_upgrade/upgrades = list()
	var/list/modes = list()
	var/mode = 1
	var/bypass_protection = FALSE
	var/recharge_time = 15
	var/charge_timer = 0
	var/locked = TRUE //clerks only

/obj/item/reagent_containers/hypospray/emais/Initialize()
	. = ..()

	for(var/R in reagent_ids)
		add_reagent(R)

	START_PROCESSING(SSobj, src)


/obj/item/reagent_containers/hypospray/emais/Destroy()
	STOP_PROCESSING(SSobj, src)
	return ..()

/obj/item/reagent_containers/hypospray/emais/process(delta_time) //Every [recharge_time] seconds, recharge some reagents for the cyborg
	charge_timer += delta_time
	if(charge_timer >= recharge_time)
		regenerate_reagents()
		charge_timer = 0
	return 1

/obj/item/reagent_containers/hypospray/emais/proc/add_reagent(datum/reagent/reagent)
	reagent_ids |= reagent
	var/datum/reagents/RG = new(chem_capacity)
	RG.my_atom = src
	reagent_list += RG

	var/datum/reagents/R = reagent_list[reagent_list.len]
	R.add_reagent(reagent, chem_capacity)

	modes[reagent] = modes.len + 1

	reagent_names[initial(reagent.name)] = reagent

/obj/item/reagent_containers/hypospray/emais/proc/del_reagent(datum/reagent/reagent)
	reagent_ids -= reagent
	reagent_names -= initial(reagent.name)
	var/datum/reagents/RG
	var/datum/reagents/TRG
	for(var/i in 1 to reagent_ids.len)
		TRG = reagent_list[i]
		if (TRG.has_reagent(reagent))
			RG = TRG
			break
	if (RG)
		reagent_list -= RG
		RG.del_reagent(reagent)

		modes[reagent] = modes.len - 1

/obj/item/reagent_containers/hypospray/emais/proc/regenerate_reagents()
	for(var/i in 1 to reagent_ids.len)
		var/datum/reagents/RG = reagent_list[i]
		if(RG.total_volume < RG.maximum_volume) 	//Don't recharge reagents and drain power if the storage is full.
			RG.add_reagent(reagent_ids[i], 5)		//And fill hypo with reagent.

/obj/item/reagent_containers/hypospray/emais/attack(mob/living/carbon/M, mob/user)
	if(!clerk_check(user))
		return
	if(GetCoreSuppression(/datum/suppression/safety))
		to_chat(user, span_warning("[src] seems to be remotely disabled."))
		return
	var/datum/reagents/R = reagent_list[mode]
	if(!R.total_volume)
		to_chat(user, span_warning("[src] is empty!"))
		return
	if(!istype(M))
		return
	if(R.total_volume && M.can_inject(user, 1, user.zone_selected,bypass_protection))
		to_chat(M, span_warning("You feel a tiny prick!"))
		to_chat(user, span_notice("You inject [M] with [src]."))
		if(M.reagents)
			var/trans = R.trans_to(M, amount_per_transfer_from_this, transfered_by = user, methods = INJECT)
			to_chat(user, span_notice("[trans] unit\s injected. [R.total_volume] unit\s remaining."))

	var/list/injected = list()
	for(var/datum/reagent/RG in R.reagent_list)
		injected += RG.name
	log_combat(user, M, "injected", src, "(CHEMICALS: [english_list(injected)])")


/obj/item/reagent_containers/hypospray/emais/attack_self(mob/user)
	ChooseReagent(user)

/obj/item/reagent_containers/hypospray/emais/proc/ChooseReagent(mob/user)
	var/list/temp_reag = list()
	/// These don't just use the name of the drug via a string in the case that we change their name at any point.
	var/datum/reagent/medicine/M = /datum/reagent/medicine/epinephrine
	temp_reag[initial(M.name)] = image(icon = 'icons/hud/screen_gen.dmi', icon_state = "health6")
	M = /datum/reagent/abnormality/healing_gel
	temp_reag[initial(M.name)] = image(icon = 'icons/hud/screen_gen.dmi', icon_state = "health5")
	M = /datum/reagent/abnormality/sanity_gel
	temp_reag[initial(M.name)] = image(icon = 'icons/hud/screen_gen.dmi', icon_state = "sanity5")

	for(var/reag in reagent_names) // For any added via AddReagent proc
		if(reag in temp_reag)
			continue
		temp_reag[reag] = image(icon = 'icons/hud/screen_gen.dmi', icon_state = "x3")

	var/choice = show_radial_menu(user, src, temp_reag, radius = temp_reag.len * 14, custom_check = CALLBACK(src, PROC_REF(check_menu), user), require_near = TRUE)
	if(!choice || !check_menu(user))
		return FALSE

	mode = modes[reagent_names[choice]]
	playsound(loc, 'sound/effects/pop.ogg', 50, FALSE)
	var/datum/reagent/R = GLOB.chemical_reagents_list[reagent_ids[mode]]
	to_chat(user, span_notice("[src] is now dispensing '[R.name]'."))
	return TRUE

/obj/item/reagent_containers/hypospray/emais/proc/check_menu(mob/user)
	if(!istype(user))
		return FALSE
	if(QDELETED(src))
		return FALSE
	if(user.incapacitated() || !user.is_holding(src))
		return FALSE
	return TRUE

/obj/item/reagent_containers/hypospray/emais/examine(mob/user)
	. = ..()
	. += DescribeContents()	//Because using the standardized reagents datum was just too cool for whatever fuckwit wrote this
	var/datum/reagent/loaded = modes[mode]
	. += "Currently loaded: [initial(loaded.name)]. [initial(loaded.description)]"
	. += span_info("<i>Alt+Click</i> to change transfer amount. Currently set to [amount_per_transfer_from_this == 5 ? "dose normally (5u)" : "microdose (2u)"].")

/obj/item/reagent_containers/hypospray/emais/proc/DescribeContents()
	. = list()
	var/empty = TRUE

	for(var/datum/reagents/RS in reagent_list)
		var/datum/reagent/R = locate() in RS.reagent_list
		if(R)
			. += span_notice("It currently has [R.volume] unit\s of [R.name] stored.")
			empty = FALSE

	if(empty)
		. += span_warning("It is currently empty! Allow some time for the internal synthesizer to produce more.")

/obj/item/reagent_containers/hypospray/emais/AltClick(mob/living/user)
	. = ..()
	if(user.stat == DEAD || user != loc)
		return //IF YOU CAN HEAR ME SET MY TRANSFER AMOUNT TO 1
	if(amount_per_transfer_from_this == 5)
		amount_per_transfer_from_this = 2
	else
		amount_per_transfer_from_this = 5
	to_chat(user, span_notice("[src] is now set to [amount_per_transfer_from_this == 5 ? "dose normally" : "microdose"]."))

/obj/item/reagent_containers/hypospray/emais/attackby(obj/item/I, mob/living/user, params)
	if(istype(I,/obj/item/hypo_upgrade))
		var/obj/item/hypo_upgrade/H = I
		H.add_upgrade(src,user)

/obj/item/reagent_containers/hypospray/emais/proc/clerk_check(mob/living/carbon/human/H)
	var/list/allowed_roles = list("Clerk", "Operations Officer", "Support Officer", "Agent Support Clerk", "Facility Support Clerk", "R-Corp Rat Corpsman",)
	var/datum/status_effect/chosen/C = H.has_status_effect(/datum/status_effect/chosen)
	if(C)
		to_chat(H, span_warning("A mysterious force prevents you from using this!"))
		return FALSE
	if(istype(H) && (H?.mind?.assigned_role in allowed_roles))
		return TRUE
	to_chat(H, span_warning("You don't know how to use this."))
	return FALSE

/obj/item/reagent_containers/hypospray/emais/syndi
	reagent_ids = list(/datum/reagent/toxin/mutetoxin,/datum/reagent/toxin/chloralhydrate,/datum/reagent/consumable/wellcheers_purple)

/obj/item/reagent_containers/hypospray/emais/syndi/ChooseReagent(mob/user)
	var/list/temp_reag = list()
	/// These don't just use the name of the drug via a string in the case that we change their name at any point.
	var/datum/reagent/medicine/M = /datum/reagent/consumable/wellcheers_purple
	temp_reag[initial(M.name)] = image(icon = 'icons/hud/screen_gen.dmi', icon_state = "health6")
	M = /datum/reagent/toxin/chloralhydrate
	temp_reag[initial(M.name)] = image(icon = 'icons/hud/screen_gen.dmi', icon_state = "health5")
	M = /datum/reagent/toxin/mutetoxin
	temp_reag[initial(M.name)] = image(icon = 'icons/hud/screen_gen.dmi', icon_state = "sanity5")

	for(var/reag in reagent_names) // For any added via AddReagent proc
		if(reag in temp_reag)
			continue
		temp_reag[reag] = image(icon = 'icons/hud/screen_gen.dmi', icon_state = "x3")

	var/choice = show_radial_menu(user, src, temp_reag, radius = temp_reag.len * 14, custom_check = CALLBACK(src, PROC_REF(check_menu), user), require_near = TRUE)
	if(!choice || !check_menu(user))
		return FALSE

	mode = modes[reagent_names[choice]]
	playsound(loc, 'sound/effects/pop.ogg', 50, FALSE)
	var/datum/reagent/R = GLOB.chemical_reagents_list[reagent_ids[mode]]
	to_chat(user, span_notice("[src] is now dispensing '[R.name]'."))
	return TRUE

//Corpsman EMAIS, deals sanity but is better than a EMAIS
/obj/item/reagent_containers/hypospray/emais/rcorp
	name = "\improper M.R.C.I.P"
	desc = "The Medical Rapid Combat Injector Prototype as per the name is a experimental device created in conjuction with L-Corp for R-Corp field operations. \
	While the efficiency of the MRCIP is much higher than the EMAIS many units report a sense of loss after treatment, as such the prototype is rarely fielded."
	icon_state = "combat_hypo"
	//More chems since RCA, however sanity heal is missing due to their gimmick, combat chems placed at end of list
	reagent_ids = list(
		/datum/reagent/medicine/epinephrine,
		/datum/reagent/abnormality/healing_fast,
		/datum/reagent/abnormality/burn_salve,
		/datum/reagent/antitoxin,
		/datum/reagent/medicine/ephedrine,
		/datum/reagent/medicine/morphine,
		/datum/reagent/medicine/metafactor, //may need to remove this one if proven too strong
	)
	chem_capacity = 5 //One dose
	recharge_time = 3 //Fast recharge

/obj/item/reagent_containers/hypospray/emais/rcorp/ChooseReagent(mob/user)
	var/list/temp_reag = list()
	/// These don't just use the name of the drug via a string in the case that we change their name at any point.
	var/datum/reagent/medicine/M = /datum/reagent/medicine/epinephrine
	temp_reag[initial(M.name)] = image(icon = 'icons/hud/screen_gen.dmi', icon_state = "health6")
	M = /datum/reagent/abnormality/healing_fast
	temp_reag[initial(M.name)] = image(icon = 'icons/hud/screen_gen.dmi', icon_state = "health5")
	M = /datum/reagent/abnormality/burn_salve
	temp_reag[initial(M.name)] = image(icon = 'icons/hud/screen_gen.dmi', icon_state = "health3")
	M = /datum/reagent/antitoxin
	temp_reag[initial(M.name)] = image(icon = 'icons/hud/screen_gen.dmi', icon_state = "health1")
	M = /datum/reagent/medicine/ephedrine
	temp_reag[initial(M.name)] = image(icon = 'icons/hud/screen_skills.dmi', icon_state = "fleetfoot_off")
	M = /datum/reagent/medicine/morphine
	temp_reag[initial(M.name)] = image(icon = 'icons/hud/screen_skills.dmi', icon_state = "battleready_off")
	M = /datum/reagent/medicine/metafactor
	temp_reag[initial(M.name)] = image(icon = 'icons/hud/screen_alert.dmi', icon_state = "fat")

	for(var/reag in reagent_names) // For any added via AddReagent proc
		if(reag in temp_reag)
			continue
		temp_reag[reag] = image(icon = 'icons/hud/screen_gen.dmi', icon_state = "x3")

	var/choice = show_radial_menu(user, src, temp_reag, radius = temp_reag.len * 7, custom_check = CALLBACK(src, PROC_REF(check_menu), user), require_near = TRUE)
	if(!choice || !check_menu(user))
		return FALSE

	mode = modes[reagent_names[choice]]
	playsound(loc, 'sound/effects/pop.ogg', 50, FALSE)
	var/datum/reagent/R = GLOB.chemical_reagents_list[reagent_ids[mode]]
	to_chat(user, span_notice("[src] is now dispensing '[R.name]'."))
	return TRUE

/obj/item/reagent_containers/hypospray/emais/rcorp/attack(mob/living/carbon/M, mob/user)
	if(!clerk_check(user))
		return
	if(GetCoreSuppression(/datum/suppression/safety))
		to_chat(user, span_warning("[src] seems to be remotely disabled."))
		return
	var/datum/reagents/R = reagent_list[mode]
	if(!R.total_volume)
		to_chat(user, span_warning("[src] is empty!"))
		return
	if(!istype(M))
		return
	if(R.total_volume && M.can_inject(user, 1, user.zone_selected,bypass_protection))
		to_chat(M, span_warning("You feel a prick, your body strengthens and your mind weakens."))
		to_chat(user, span_notice("You inject [M] with [src]."))
		if(M.reagents)
			var/trans = R.trans_to(M, amount_per_transfer_from_this, transfered_by = user, methods = INJECT)
			to_chat(user, span_notice("[trans] unit\s injected. [R.total_volume] unit\s remaining."))
		if(ishuman(M))
			var/mob/living/carbon/human/H = M
			if(!HAS_TRAIT(H, TRAIT_BRUTESANITY)) //If this check is skipped youd lower the sanity  of something that shouldnt have sanity
				H.adjustSanityLoss(H.maxSanity * 0.1)

	var/list/injected = list()
	for(var/datum/reagent/RG in R.reagent_list)
		injected += RG.name
	log_combat(user, M, "injected", src, "(CHEMICALS: [english_list(injected)])")
