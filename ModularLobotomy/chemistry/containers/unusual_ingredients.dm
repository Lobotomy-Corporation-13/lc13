/obj/item/reagent_containers/glass/beaker/jar/brain_supplement
	name = "brain supplement"
	desc = "A sealed jar containing one of the many brains harvested by K-corp."
	icon_state = "Brain_supplement"

	var/obj/item/organ/brain/contained_brain

/obj/item/reagent_containers/glass/beaker/jar/brain_supplement/Initialize()
	. = ..()
	contained_brain = new /obj/item/organ/brain(src)

/obj/item/reagent_containers/glass/beaker/jar/brain_supplement/Destroy()
	QDEL_NULL(contained_brain)
	return ..()
