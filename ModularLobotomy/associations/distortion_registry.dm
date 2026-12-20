/obj/machinery/computer/distortion_registry
	name = "distortion registry"
	desc = "An LCA Udjat terminal for recording Distortions from photographs."
	icon_screen = "udjat_registry"
	icon_keyboard = "udjat_key"
	resistance_flags = INDESTRUCTIBLE
	var/datum/picture/current_picture
	var/current_scribble
	// The current picture as base64, converted once when it is handed in
	var/current_photo_data
	// This holds a list of paths of the distortions within the current_picture
	// The reason we are storing paths instead of mobs, is due to distortions
	// deleting themselves on death. So if someone takes a photo and then the distortion
	// is killed, it could cause issues reading their info.
	var/list/current_distortions = list()
	var/chosen_distortion
	var/name_length = 64
	var/text_length = 2048
	var/max_scale = 10
	var/max_district = 25
	var/list/files = list()
	var/next_file = 1
	var/next_entry = 1
	var/save_path = "data/distortion_registry.json"
	var/archive_loaded = FALSE
	var/list/viewed_files = list()
	// The list of photo IDs, that we can use for showing in the records.
	var/list/photo_cache = list()
	// Ahn charged to file a new record
	var/upload_cost = 500
	// Ahn charged to unlock one record for one player
	var/unlock_cost = 500
	// Most records one file can hold, closed ones included
	var/max_records = 20
	// Shared by everyone at this console, so file operations cannot be spammed
	var/action_delay = 1 SECONDS
	// The world.time at which the console takes its next action
	var/next_action = 0
	// Maps a ckey to the list of entry numbers that player unlocked this round. Not saved.
	var/list/unlocked = list()
	// Ckeys of admins who chose to see every record without unlocking. Not saved.
	var/list/see_all = list()

/obj/machinery/computer/distortion_registry/Initialize(mapload)
	. = ..()
	LoadArchive()

/obj/machinery/computer/distortion_registry/proc/LoadArchive()
	var/archive_file = file(save_path)
	if(!fexists(archive_file))
		archive_loaded = TRUE
		return
	// Decodes a json file into list of distortion files, code\controllers\subsystem\persistence.dm used as reference
	var/list/json = json_decode(file2text(archive_file))
	if(!islist(json) || !islist(json["files"]))
		stack_trace("[src] could not read [save_path]. Saving is off so the file is not overwritten.")
		return
	// A list of all distortion files
	files = json["files"]
	// The number for the next file
	next_file = json["next_file"]
	// the entry number the next record will get, counted across the whole archive
	next_entry = json["next_entry"]
	archive_loaded = TRUE

/obj/machinery/computer/distortion_registry/proc/SaveArchive()
	if(!archive_loaded)
		return
	// Removes the old archive file, and then writes a new json file to save all of the distortion records.
	// Looked at code\modules\photography\_pictures.dm for reference.
	var/archive_file = file(save_path)
	fdel(archive_file)
	WRITE_FILE(archive_file, json_encode(list("files" = files, "next_file" = next_file, "next_entry" = next_entry)))

/obj/machinery/computer/distortion_registry/attackby(obj/item/I, mob/living/user, params)
	if(!istype(I, /obj/item/photo))
		return ..()
	var/obj/item/photo/photo = I
	if(!photo.picture)
		to_chat(user, span_warning("[photo] is blank."))
		return TRUE

	var/list/found = list()
	for(var/mob/living/simple_animal/hostile/distortion/D in photo.picture.mobs_seen)
		// The |= adds the seen distortion's path to the found list. It also prevents duplicates.
		found |= D.type
	if(!length(found))
		to_chat(user, span_warning("[src] finds no Distortion in [photo]."))
		return TRUE
	if(world.time < next_action)
		to_chat(user, span_warning("[src] is still processing."))
		return TRUE
	next_action = world.time + action_delay
	current_picture = photo.picture
	current_photo_data = icon2base64(current_picture.picture_image)
	current_scribble = photo.scribble
	current_distortions = found
	chosen_distortion = length(found) == 1 ? found[1] : null
	//This proc forces the UI to update for everyone who is reviewing the terminal. So they could see the new data.
	update_static_data_for_all_viewers()
	playsound(src, 'sound/machines/terminal_processing.ogg', 40, TRUE)
	to_chat(user, span_notice("[src] reads [photo]. [length(found)] Distortion\s in frame."))
	return TRUE

/obj/machinery/computer/distortion_registry/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "DistortionRegistry", name)
		ui.open()

/obj/machinery/computer/distortion_registry/ui_static_data(mob/user)
	var/list/data = list()
	//Sending over the current picture and the current distortions to the UI!
	data["photo"] = current_photo_data
	data["distortion_count"] = length(current_distortions)
	data["picture_ref"] = current_picture ? REF(current_picture) : null
	// We are also sending over the limits here, so we don't have to adjust DistortionRegistry.js directly
	data["name_length"] = name_length
	data["text_length"] = text_length
	data["max_scale"] = max_scale
	data["max_district"] = max_district
	data["upload_cost"] = upload_cost
	data["unlock_cost"] = unlock_cost
	var/list/target_file = chosen_distortion ? files["[chosen_distortion]"] : null
	data["record_number"] = target_file ? length(target_file["records"]) + 1 : 1
	var/list/target_top = target_file ? TopRecord(target_file) : null
	data["suggested_name"] = target_top?["name"]
	data["file_number"] = target_file ? target_file["number"] : next_file
	data["file_records"] = target_file ? OpenRecords(target_file) : 0
	data["round"] = GLOB.round_id
	var/archive_count = 0
	for(var/file_key in files)
		archive_count += OpenRecords(files[file_key])
	data["archive_count"] = archive_count
	data["recorder"] = user.mind?.assigned_role ? "[user.real_name], [user.mind.assigned_role]" : user.real_name
	data["subject_count"] = current_picture ? length(current_picture.mobs_seen) : 0
	data["photo_tiles"] = current_picture ? "[current_picture.psize_x / world.icon_size]x[current_picture.psize_y / world.icon_size]" : null
	data["scribble"] = current_scribble
	data["chosen"] = chosen_distortion ? current_distortions.Find(chosen_distortion) : null
	var/list/subjects = list()
	// If the photo contains more than 1 distortion, we save their icons, and other data about them.
	if(length(current_distortions) > 1)
		// We need to use the "as anything", since loops by default skip over paths, due to it using istype().
		for(var/mob/living/simple_animal/hostile/distortion/distortion_type as anything in current_distortions)
			var/list/subject_file = files["[distortion_type]"]
			// Use the TopRecord to find the highest rated record for this distortion, and use its name for it.
			var/list/subject_top = subject_file ? TopRecord(subject_file) : null
			subjects += list(list(
				"known_as" = subject_top?["name"],
				"icon" = icon2base64(icon(initial(distortion_type.icon), initial(distortion_type.icon_state), SOUTH, 1)),
				"file" = subject_file ? subject_file["number"] : null,
				"records" = subject_file ? length(subject_file["records"]) : 0,
			))
	data["subjects"] = subjects
	var/is_admin = check_rights_for(user.client, R_ADMIN)
	data["is_admin"] = is_admin
	var/sees_all = is_admin && (user.ckey in see_all)
	data["sees_all"] = sees_all
	var/list/my_unlocked = unlocked[user.ckey]
	// Creates an archive list out of the files list
	var/list/archive = list()
	// We go though every distortion file within json file, and gather voting data from them.
	for(var/file_key in files)
		var/list/distortion_file = files[file_key]
		var/list/records = distortion_file["records"]
		var/list/counts = CountVotes(distortion_file)
		var/list/approvals = counts["approvals"]
		var/list/disapprovals = counts["disapprovals"]
		var/list/top = TopRecord(distortion_file)
		var/list/shown_records = list()
		// Goes though the records within a distortion file
		for(var/i in 1 to length(records))
			var/list/record = records[i]
			//If the record is closed, hide it unless you are an admin.
			if(record["closed"] && !is_admin)
				continue
			// Locked records send no text or photo, only what the UI needs to draw the unlock button.
			if(!sees_all && !(record["entry"] in my_unlocked))
				shown_records += list(list("entry" = record["entry"], "number" = i, "locked" = TRUE, "top" = record == top, "closed" = record["closed"]))
				continue
			// We create a shown list, which is a copy of the record. However it is adjusted if needed without changing the base json record.
			// Such as making it so it's owner is able to close it and not vote on it.
			var/list/shown = record.Copy()
			shown["number"] = i
			shown["can_close"] = !record["closed"] && CanClose(user, record)
			shown["approvals"] = approvals["[record["entry"]]"] || 0
			shown["disapprovals"] = disapprovals["[record["entry"]]"] || 0
			var/list/record_votes = record["votes"]
			shown["my_vote"] = 0
			if(record_votes && record_votes[user.ckey])
				shown["my_vote"] = record_votes[user.ckey]
			// The voters' ckeys stay on the server
			shown -= "votes"
			shown["can_vote"] = !record["closed"] && record["ckey"] != user.ckey
			shown["top"] = record == top
			if(!is_admin)
				shown -= "ckey"
			shown_records += list(shown)
		if(!length(shown_records))
			continue
		// Once we are done checking all of the records, and if a file has records (safety check)
		archive += list(list("number" = distortion_file["number"], "name" = top?["name"], "records" = shown_records))
	data["archive"] = archive
	var/list/viewed_file
	// For every list within the archive, to check which file we are currently viewing
	for(var/list/archive_file in archive)
		if(archive_file["number"] == viewed_files[user.ckey])
			viewed_file = archive_file
	if(!viewed_file && length(archive))
		viewed_file = archive[1]
	// Once we find the file we are viewing, we find its records' photo_ids
	// and then use it to show for each record
	if(viewed_file)
		data["viewed_file"] = viewed_file["number"]
		for(var/list/shown in viewed_file["records"])
			if(shown["locked"])
				continue
			shown["photo"] = RecordPhoto(shown["photo_id"])
	return data

/obj/machinery/computer/distortion_registry/proc/RecordPhoto(photo_id)
	if(!photo_id)
		return null
	// We check if the photo_id is not within our photo cache, if it is not
	// then we load the picture and save its icon. load_picture_from_disk() is from
	// code\modules\photography\_pictures.dm, line 92.
	if(!(photo_id in photo_cache))
		var/datum/picture/loaded = load_picture_from_disk(photo_id)
		photo_cache[photo_id] = loaded ? icon2base64(loaded.picture_image) : null
	return photo_cache[photo_id]

// Basically, every record has its own list of votes, one per player, that could look like this:
// record["votes"] = list(
// "ckey_1" = 1,
// "ckey_2" = -1,
// "ckey_3" = 1)
/obj/machinery/computer/distortion_registry/proc/CountVotes(list/distortion_file)
	var/list/approvals = list()
	var/list/disapprovals = list()
	for(var/list/record in distortion_file["records"])
		var/list/record_votes = record["votes"]
		for(var/voter in record_votes)
			if(record_votes[voter] > 0)
				approvals["[record["entry"]]"]++
			else
				disapprovals["[record["entry"]]"]++
	return list("approvals" = approvals, "disapprovals" = disapprovals)

// This reports the highest rated Record within a distortion file
/obj/machinery/computer/distortion_registry/proc/TopRecord(list/distortion_file)
	var/list/counts = CountVotes(distortion_file)
	var/list/approvals = counts["approvals"]
	var/list/disapprovals = counts["disapprovals"]
	var/list/top
	var/top_score
	var/top_approvals
	for(var/list/record in distortion_file["records"])
		// If it is closed, don't show it.
		if(record["closed"])
			continue
		var/record_approvals = approvals["[record["entry"]]"] || 0
		var/score = record_approvals - (disapprovals["[record["entry"]]"] || 0)
		if(!top || score > top_score || (score == top_score && record_approvals >= top_approvals))
			top = record
			top_score = score
			top_approvals = record_approvals
	return top

// Returns the total number of records within a distortion_file
/obj/machinery/computer/distortion_registry/proc/OpenRecords(list/distortion_file)
	. = 0
	for(var/list/record in distortion_file["records"])
		if(!record["closed"])
			.++

// Takes cost ahn from the account of the ID worn by user. Returns TRUE if it was paid.
/obj/machinery/computer/distortion_registry/proc/ChargeAhn(mob/user, cost)
	if(!ishuman(user))
		return FALSE
	var/mob/living/carbon/human/payer = user
	// FALSE means only worn ID slots are checked, not the hands
	var/obj/item/card/id/ID = payer.get_idcard(FALSE)
	if(!ID?.registered_account)
		to_chat(user, span_warning("You need to wear an ID card with a bank account."))
		user.playsound_local(get_turf(src), 'sound/machines/terminal_error.ogg', 40, TRUE)
		return FALSE
	if(!ID.registered_account.has_money(cost))
		to_chat(user, span_warning("That costs [cost] ahn. Insufficient funds."))
		user.playsound_local(get_turf(src), 'sound/machines/terminal_error.ogg', 40, TRUE)
		return FALSE
	ID.registered_account.adjust_money(-cost)
	return TRUE

/obj/machinery/computer/distortion_registry/proc/CanClose(mob/user, list/record)
	return user.ckey == record["ckey"] || check_rights_for(user.client, R_ADMIN)

// This proc allows us to find a particular record, by scanning all distortion files.
/obj/machinery/computer/distortion_registry/proc/FindRecord(entry)
	for(var/file_key in files)
		var/list/distortion_file = files[file_key]
		for(var/list/record in distortion_file["records"])
			if(record["entry"] == entry)
				return record

// This proc finds a distortion file, based on the particular record
/obj/machinery/computer/distortion_registry/proc/FindFile(entry)
	for(var/file_key in files)
		var/list/distortion_file = files[file_key]
		for(var/list/record in distortion_file["records"])
			if(record["entry"] == entry)
				return distortion_file

// Admin ghosts get an interactive window. ui_act limits what they can press.
/obj/machinery/computer/distortion_registry/ui_status(mob/user, datum/ui_state/state)
	. = ..()
	if(isobserver(user) && check_rights_for(user.client, R_ADMIN))
		. = max(., UI_INTERACTIVE)

/obj/machinery/computer/distortion_registry/ui_act(action, list/params)
	. = ..()
	if(.)
		return
	// Ghosts may only switch the admin view and browse files
	if(isobserver(usr) && action != "toggle_see_all" && action != "view_file")
		return
	// Every action but changing tabs reads files or rebuilds the window
	if(action != "tab_click")
		if(world.time < next_action)
			to_chat(usr, span_warning("[src] is still processing."))
			return
		next_action = world.time + action_delay
	if(action == "view_file")
		viewed_files[usr.ckey] = text2num(params["number"])
		usr.playsound_local(get_turf(src), 'sound/machines/terminal_select.ogg', 30, TRUE)
		update_static_data(usr)
		return TRUE
	if(action == "choose")
		// If we have 2 or more distortions within the photo, we ask the user to pick one
		// to write the log about.
		var/index = text2num(params["index"])
		if(!current_picture || !ISINRANGE(index, 1, length(current_distortions)))
			return
		chosen_distortion = current_distortions[index]
		usr.playsound_local(get_turf(src), 'sound/machines/terminal_select.ogg', 30, TRUE)
		update_static_data_for_all_viewers()
		return TRUE
	if(action == "tab_click")
		usr.playsound_local(get_turf(src), 'sound/machines/terminal_button01.ogg', 30, TRUE)
		return TRUE
	if(action == "toggle_see_all")
		if(!check_rights_for(usr.client, R_ADMIN))
			return
		usr.playsound_local(get_turf(src), 'sound/machines/terminal_button03.ogg', 30, TRUE)
		if(usr.ckey in see_all)
			see_all -= usr.ckey
		else
			see_all += usr.ckey
		update_static_data(usr)
		return TRUE
	if(action == "unlock")
		var/entry = text2num(params["entry"])
		var/list/unlocking = FindRecord(entry)
		if(!unlocking || unlocking["closed"])
			return
		var/list/my_unlocked = unlocked[usr.ckey]
		if(entry in my_unlocked)
			return
		if(!ChargeAhn(usr, unlock_cost))
			return TRUE
		if(!my_unlocked)
			my_unlocked = list()
			unlocked[usr.ckey] = my_unlocked
		my_unlocked += entry
		usr.playsound_local(get_turf(src), 'sound/machines/terminal_prompt_confirm.ogg', 40, TRUE)
		to_chat(usr, span_notice("Record unlocked. [unlock_cost] ahn charged."))
		update_static_data(usr)
		return TRUE
	if(action == "remove")
		if(!check_rights_for(usr.client, R_ADMIN))
			return
		var/entry = text2num(params["entry"])
		var/list/removing_file = FindFile(entry)
		var/list/removing = FindRecord(entry)
		if(!removing_file || !removing)
			return
		var/list/removing_records = removing_file["records"]
		removing_records -= list(removing)
		log_admin("[key_name(usr)] permanently removed distortion registry record [entry].")
		usr.playsound_local(get_turf(src), 'sound/machines/terminal_prompt_deny.ogg', 40, TRUE)
		SaveArchive()
		update_static_data_for_all_viewers()
		return TRUE
	if(action == "close")
		var/list/closing = FindRecord(text2num(params["entry"]))
		if(!closing || closing["closed"] || !CanClose(usr, closing))
			return
		var/closed_by = usr.ckey == closing["ckey"] ? "its author" : "admin [usr.ckey]"
		closing["closed"] = list("by" = closed_by, "round" = GLOB.round_id)
		usr.playsound_local(get_turf(src), 'sound/machines/terminal_prompt_deny.ogg', 40, TRUE)
		SaveArchive()
		update_static_data_for_all_viewers()
		return TRUE
	if(action == "vote")
		// Converts the param's entry and value into vars that can be adjusted here.
		// Also entry is the record's entry number, and value is this player's vote: 1 to approve, -1 to disapprove.
		var/entry = text2num(params["entry"])
		var/value = text2num(params["value"])
		var/list/voted_record = FindRecord(entry)
		if(!voted_record || (value != 1 && value != -1) || voted_record["closed"] || voted_record["ckey"] == usr.ckey)
			return
		// Only unlocked records can be voted on
		var/list/my_unlocked = unlocked[usr.ckey]
		var/admin_sees_all = (usr.ckey in see_all) && check_rights_for(usr.client, R_ADMIN)
		if(!(entry in my_unlocked) && !admin_sees_all)
			return
		var/list/record_votes = voted_record["votes"]
		if(!record_votes)
			record_votes = list()
			voted_record["votes"] = record_votes
		// Pressing the same vote again takes it back
		if(record_votes[usr.ckey] == value)
			record_votes -= usr.ckey
		else
			record_votes[usr.ckey] = value
		usr.playsound_local(get_turf(src), 'sound/machines/terminal_button05.ogg', 30, TRUE)
		SaveArchive()
		update_static_data_for_all_viewers()
		return TRUE
	if(action == "commit")
		if(!current_picture || !chosen_distortion)
			return
		// record is going to become an associative list, where every value has a key
		// example: list("name" = "Lantern", "risk" = "WAW", ...)
		var/list/record = list()

		for(var/key in list("name", "risk", "scale", "sin", "district", "visual", "behavior", "taboo", "handling"))
			// This gets the text written within the params, and records it as a text var.
			// There is a limit for how long it can be, in order to prevent players from messing up the UI.
			var/text = trim(params[key], (key == "name" ? name_length : text_length) + 1)
			if(!text)
				usr.playsound_local(get_turf(src), 'sound/machines/terminal_error.ogg', 40, TRUE)
				to_chat(usr, span_warning("The record is incomplete. Fill in every field."))
				return TRUE
			// This checks for prohibited words, since this is going to be persistent across rounds, I am adding this extra check
			// Used in code\modules\mob\living\living_say.dm, line 104
			if(CHAT_FILTER_CHECK(text))
				usr.playsound_local(get_turf(src), 'sound/machines/terminal_error.ogg', 40, TRUE)
				to_chat(usr, span_warning("The record contains a word prohibited in IC chat."))
				return TRUE
			record[key] = text
		if(!(record["risk"] in list("ZAYIN", "TETH", "HE", "WAW", "ALEPH")))
			return TRUE
		if(!(record["sin"] in list("IR", "LU", "PI", "GU", "TR", "SU", "IN")))
			return TRUE
		// ISINRANGE is a macro that just checks if a number is between 2 numbers.
		if(!ISINRANGE(text2num(record["scale"]), 1, max_scale) || !ISINRANGE(text2num(record["district"]), 1, max_district))
			return TRUE
		var/list/target_file = files["[chosen_distortion]"]
		if(target_file)
			if(length(target_file["records"]) >= max_records)
				usr.playsound_local(get_turf(src), 'sound/machines/terminal_error.ogg', 40, TRUE)
				to_chat(usr, span_warning("That file is full."))
				return TRUE
			for(var/list/old_record in target_file["records"])
				if(old_record["ckey"] == usr.ckey && !old_record["closed"])
					usr.playsound_local(get_turf(src), 'sound/machines/terminal_error.ogg', 40, TRUE)
					to_chat(usr, span_warning("You already have a record in that file. Close it first."))
					return TRUE
		if(!ChargeAhn(usr, upload_cost))
			return TRUE
		var/record_number = FileRecord(record, usr)
		usr.playsound_local(get_turf(src), 'sound/machines/terminal_success.ogg', 50, TRUE)
		to_chat(usr, span_notice("Filed as record [record_number]. [upload_cost] ahn charged."))
		return TRUE

/obj/machinery/computer/distortion_registry/proc/FileRecord(list/record, mob/user)
	// Records the mob path of the chosen distortion, like .../distortion/another_day_work as the file key
	var/file_key = "[chosen_distortion]"
	// distortion_file is a list that holds a "number", its position in all recorded distortions
	// and it holds a records list, which will hold all of the records made across rounds.
	var/list/distortion_file = files[file_key]
	// If the distortion has no file yet, make one with a new number and an empty records list.
	if(!distortion_file)
		distortion_file = list("number" = next_file++, "records" = list())
		files[file_key] = distortion_file
	// Proc that saves the picture as a PNG and gives it an ID that can be used in the future.
	// Requires LOG_PICTURES to be on to work but the system will not break without a picture.
	// This proc is defined in code\modules\photography\_pictures.dm
	current_picture.log_to_file()
	// Adds a few more keys to the record
	record["entry"] = next_entry++
	record["round"] = GLOB.round_id
	record["date"] = time2text(world.realtime, "YYYY-MM-DD")
	record["round_time"] = gameTimestamp("hh:mm", world.time - SSticker.round_start_time)
	record["character"] = user.real_name
	record["job"] = user.mind?.assigned_role
	record["ckey"] = user.ckey
	record["photo_id"] = current_picture.id
	// We add this record to the records list within the distortion_file list.
	var/list/records = distortion_file["records"]
	records += list(record)
	SaveArchive()
	current_picture = null
	current_scribble = null
	current_photo_data = null
	current_distortions = list()
	chosen_distortion = null
	update_static_data_for_all_viewers()
	return length(records)
