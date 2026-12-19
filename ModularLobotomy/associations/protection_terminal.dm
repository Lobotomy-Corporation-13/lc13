
/obj/structure/protection
	name = "protection contract radio"
	desc = "A radio used by Zwei associated offices to get contracts. payment is made in timed intervals based on performance"
	icon = 'icons/obj/radio.dmi'
	icon_state = "radio"
	max_integrity = 300
	density = 1
	anchored = 1
	resistance_flags = INDESTRUCTIBLE
	var/livingplayers = 0
	var/isstarted = FALSE

	var/mob/living/target_player
	var/target_type
	var/list/protection_types = list("revive", "protect", "fine")
	var/fine_max = 500
	var/fine_amount
	var/contract_over = TRUE

/obj/structure/protection/attack_hand(mob/user)
	if(isstarted == FALSE)
		FindLiving()
		isstarted = TRUE
	if(!contract_over)
		if(target_type == "revive" || "protect")
			say("Contract: [target_type] on [target_player] incomplete.")
			return
		if(target_type == "fine")
			say("Contract: [target_type] on [target_player] for [fine_amount] incomplete.")
			return

	Contract()

/obj/structure/protection/attackby(obj/item/I, mob/living/user, params)
	. = ..()
	if(I.type != /obj/item/holochip)
		attack_hand(user)
		return
	if(target_type != "fine")
		say("Contract incompatible.")
		return

	var/obj/item/holochip/C = I
	if(C.credits > fine_amount)
		C.credits -= fine_amount
		fine_amount = 0
		say("Fine paid.")

	if(C.credits == fine_amount)
		fine_amount = 0
		say("Fine paid.")
		qdel(C)

	else
		fine_amount -= C.credits
		say("Remaining Fine: [fine_amount]")
		qdel(C)



/obj/structure/protection/proc/FindLiving(mob/living/user)
	livingplayers = 0
	for(var/mob/living/carbon/human/H in GLOB.player_list)
		if(H.z != z)
			continue
		if(H.stat == DEAD)
			continue
		livingplayers += 1
		new /obj/item/stack/spacecash/c20 (get_turf(src))
	say("Currently, there are [livingplayers] citizens alive. Payment issued.")

	addtimer(CALLBACK(src, PROC_REF(FindLiving)), 10 MINUTES) //automatically continues after the first manual activation. they should always be protecting.


//The Extra Contracts!
/obj/structure/protection/proc/Contract()
	//Always takes 10 mins.
	addtimer(CALLBACK(src, PROC_REF(ContractEnd)), 10 MINUTES)

	contract_over = FALSE
	var/list/all_players = list()
	for(var/mob/living/carbon/human/H in GLOB.player_list)
		if(H.z != z)
			continue
		all_players +=H


	target_player = pick(all_players)
	if(target_player.stat == DEAD)
		say("Target: [target_player.name] has perished with insurance. Please revive and keep alive for the next 10 minutes.")
		target_type = "revive"

	else
		switch(rand(1,2))
			if(1)
				say("Target: [target_player.name] has entered into a protection contract for the next 10 minutes.")
				target_type = "protect"

			if(2)
				fine_amount = rand(fine_max/4,fine_max)
				var/list/fine_reasons = list(
					"kicking a puppy",
					"loitering",
					"breaking a streetlamp")
				say("Target: [target_player.name] has received a [fine_amount] ahn fine for [pick(fine_reasons)].")
				target_type = "fine"

/obj/structure/protection/proc/ContractEnd(mob/living/user)
	contract_over = TRUE

/obj/structure/protection/proc/ContractConfirm(mob/living/user)
	say("Contract Class: [target_type] on [target_player] has expired.")
	switch(target_type)
		if("revive")
			if(target_player.stat != DEAD)
				new /obj/item/stack/spacecash/c500 (get_turf(src))
				say("Contract Success! Payout issued.")

		if("protection")
			if(target_player.stat != DEAD)
				new /obj/item/stack/spacecash/c500 (get_turf(src))
				say("Contract Success! Payout issued.")

		if("fine")
			if(fine_amount <=0)
				new /obj/item/stack/spacecash/c500 (get_turf(src))
				say("Contract Complete. Payout issued.")

	target_type = null
	target_player = null

