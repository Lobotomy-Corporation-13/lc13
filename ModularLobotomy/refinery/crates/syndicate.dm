//Syndicate Stuff, Very expensive, but all round pretty good. Mostly finger-related stuff
/obj/structure/lootcrate/syndicate
	name = "syndicate workshop crate"
	desc = "A crate recieved from the syndicate. Open with a Crowbar."
	icon_state = "crate_syndicate"
	rarechance = 30
	veryrarechance = 5
	cosmeticchance = 20
	lootlist =	list(
		/obj/item/clothing/suit/armor/ego_gear/city/blade_lineage_salsu,
		/obj/item/clothing/suit/armor/ego_gear/city/index,
		/obj/item/ego_weapon/shield/middle_chain,
		/obj/item/clothing/suit/armor/ego_gear/city/middle,
		/obj/item/clothing/suit/armor/ego_gear/city/middle/little_sister,
		/obj/item/clothing/suit/armor/ego_gear/city/middle/tank_top,
		/obj/item/storage/book/middle,
	)

	rareloot =	list(
		/obj/item/clothing/suit/armor/ego_gear/city/blade_lineage_cutthroat,
		/obj/item/clothing/suit/armor/ego_gear/index_proxy,
		/obj/item/ego_weapon/city/index,
		/obj/item/ego_weapon/city/awl,
		/obj/item/ego_weapon/city/kurokumo,
		/obj/item/ego_weapon/city/kurokumo/ink,
		/obj/item/ego_weapon/city/kurokumo/lenticular,
		/obj/item/ego_weapon/city/kurokumo/gloom,
		/obj/item/ego_weapon/city/bladelineage,
		/obj/item/ego_weapon/shield/middle_chain/younger,
		/obj/item/clothing/suit/armor/ego_gear/city/middle_younger,
		/obj/item/clothing/suit/armor/ego_gear/city/middle_younger/younger_sister
	)

	veryrareloot =	list(
		/obj/item/clothing/suit/armor/ego_gear/city/index_mess,
		/obj/item/ego_weapon/city/index/proxy,
		/obj/item/ego_weapon/city/index/proxy/spear,
		/obj/item/ego_weapon/city/index/yan,
		/obj/item/ego_weapon/city/kurokumo/batto,
		/obj/item/ego_weapon/city/kurokumo/backstreets,
		/obj/item/ego_weapon/city/kurokumo/rend,
		/obj/item/ego_weapon/shield/middle_chain/big,
		/obj/item/clothing/suit/armor/ego_gear/city/middle_big,
		/obj/item/clothing/suit/armor/ego_gear/city/middle_big/big_sister,
	)

	cosmeticloot = list(
		/obj/item/clothing/glasses/middle_sunglasses,
	)

//Backstreets stuff, mostly cheap and also quite good. Mostly non-fingers related villain stuff.
/obj/structure/lootcrate/backstreets
	name = "backstreet workshop crate"
	desc = "A crate recieved from the backstreet workshop. Open with a Crowbar."
	icon_state = "crate_backstreets"
	rarechance = 30
	veryrarechance = 10
	lootlist =	list(
		/obj/item/ego_weapon/city/rats,
		/obj/item/ego_weapon/city/rats/knife,
		/obj/item/ego_weapon/city/rats/scalpel,
		/obj/item/ego_weapon/city/rats/brick,
		/obj/item/ego_weapon/city/rats/pipe,
		/obj/item/ego_weapon/ranged/pistol/rats,
		/obj/item/ego_weapon/city/axegang,
	)

	rareloot =	list(
		/obj/item/ego_weapon/city/sweeper,
		/obj/item/ego_weapon/city/axegang/leader,
		/obj/item/ego_weapon/city/district23,
		/obj/item/ego_weapon/city/district23/pierre,
		/obj/item/clothing/suit/armor/ego_gear/city/masquerade_cloak/masquerade_coat,
		/obj/item/clothing/suit/armor/ego_gear/city/carnival_robes,
		/obj/item/ego_weapon/city/smiling_faces,
		/obj/item/ego_weapon/city/smiling_faces/pipe,
		/obj/item/ego_weapon/city/smiling_faces/greatsword,
		/obj/item/ego_weapon/city/smiling_faces/pipe/long,
		/obj/item/ego_weapon/city/smiling_faces/pipe/heavy,
		/obj/item/ego_weapon/city/musician,
		/obj/item/ego_weapon/city/musician/bat,
		/obj/item/ego_weapon/city/musician/hammer,
	)

	veryrareloot =	list(
		/obj/item/ego_weapon/city/sweeper/hooksword,
		/obj/item/ego_weapon/city/sweeper/sickle,
		/obj/item/ego_weapon/city/sweeper/claw,
		/obj/item/ego_weapon/city/carnival_spear,
		/obj/item/clothing/suit/armor/ego_gear/city/masquerade_cloak,
	)

//J-corp syndicate stuff, normally priced and most weapons are very gimmicky to use. Good for early game, bad for late. Has 1 more armor over weapons.
/obj/structure/lootcrate/jcorp
	name = "jcorp syndicate crate"
	desc = "A crate recieved from J-corp syndicates. Open with a Crowbar"
	icon_state = "crate_jcorp"
	rarechance = 30
	veryrarechance = 10
	lootlist =	list(
		/obj/item/clothing/suit/armor/ego_gear/city/mariachi,
		/obj/item/clothing/suit/armor/ego_gear/city/mariachi/vivaz,
		/obj/item/ego_weapon/city/mariachi_blades,
		/obj/item/ego_weapon/city/ting_tang,
		/obj/item/ego_weapon/city/ting_tang/cleaver,
		/obj/item/ego_weapon/city/ting_tang/pipe,
		/obj/item/clothing/suit/armor/ego_gear/city/ting_tang,
		/obj/item/clothing/suit/armor/ego_gear/city/ting_tang/puffer,
		/obj/item/clothing/suit/armor/ego_gear/city/ting_tang/rustic,
	)

	rareloot =	list(
		/obj/item/clothing/suit/armor/ego_gear/city/ting_tang/boss,
		/obj/item/ego_weapon/city/ting_tang/knife,
		/obj/item/clothing/suit/armor/ego_gear/city/mariachi/aida,
		/obj/item/ego_weapon/city/mariachi,
		/obj/item/ego_weapon/city/mariachi/dual,
	)

	veryrareloot =	list(
		/obj/item/clothing/suit/armor/ego_gear/city/mariachi/aida/boss,
		/obj/item/ego_weapon/city/mariachi/dual/boss,
	)

/// The Thumb's own lootcrate. RED damage, which is bad, but has some pretty decent gear in here. Also has ammo boxes for Thumb E weapons.
/// The ammo can be sold on city mode if you don't need it, but is otherwise a wasted crate if you don't have the corresponding weapon to use it with.
/// Reliable but not great armour, Thumb S weaponry includes rifles that reload on melee and have extra reach, and Thumb E weaponry use physical ammo to boost their melee.
/// Also I got talked into adding Kurokumo into it, they're a subsidiary and also RED damage.
/obj/structure/lootcrate/thumb
	name = "thumb crate"
	desc = "A crate received from the Thumb finger syndicate. Open with a Crowbar."
	// Placeholder sprite.
	icon_state = "crate_thumb"
	rarechance = 33
	veryrarechance = 10
	cosmeticchance = 30
	lootlist = list(
		// Thumb S Soldato Weapons
		/obj/item/ego_weapon/ranged/city/thumb,
		// Thumb S Soldato Armour
		/obj/item/clothing/suit/armor/ego_gear/city/thumb,

		// Kurokumo Wakashu armour
		/obj/item/clothing/suit/armor/ego_gear/city/kurokumo,
	)
	rareloot = list(
		// Thumb E Soldato Weapons
		// Woah, why did I put the same weapon here twice? BOOSTED RATES BANNER. (the loot pool is really diluted and I want people to test it)
		/obj/item/ego_weapon/city/thumb_east,
		/obj/item/ego_weapon/city/thumb_east,

		// Thumb S Capo Weapons
		/obj/item/ego_weapon/ranged/city/thumb/capo,
		/obj/item/ego_weapon/city/thumbmelee,
		// Thumb E Soldato Armour
		/obj/item/clothing/suit/armor/ego_gear/city/thumb_east,
		// Thumb S Capo Armour
		/obj/item/clothing/suit/armor/ego_gear/city/thumb_capo,

		// Kurokumo Blade - used by all its members.
		/obj/item/ego_weapon/city/kurokumo,
		// Kurokumo Kimono - used by the Captain. Bad numbers but makes you speedy.
		/obj/item/clothing/suit/armor/ego_gear/city/kurokumo/captain,
	)
	veryrareloot = list(
		// Thumb E Capo Weapons
		/obj/item/ego_weapon/city/thumb_east/podao,
		// Thumb S Sottocapo Weapons
		/obj/item/ego_weapon/ranged/city/thumb/sottocapo,
		/obj/item/ego_weapon/city/thumbcane,
		// Thumb E Capo Armour
		/obj/item/clothing/suit/armor/ego_gear/city/thumb_east/capo,
		// Thumb S Sottocapo Armour
		/obj/item/clothing/suit/armor/ego_gear/city/thumb_sottocapo,
	)
	// We drop ammo in the cosmetic loot list so it doesn't block other loot from spawning, basically.
	cosmeticloot = list(
		// Thumb E Ammo Box (9x Surplus Propellant, 6x Ligermark)
		/obj/item/storage/box/thumb_east_ammo,
	)
