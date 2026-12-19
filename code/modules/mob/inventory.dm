//This proc is called whenever someone clicks an inventory ui slot.
/mob/proc/attack_ui(slot)
	var/obj/item/W = get_active_hand()
	var/obj/item/E = get_equipped_item(slot)
	if (istype(E))
		if(istype(W))
			W.resolve_attackby(E, src)
		else
			E.attack_hand(src)
	else
		equip_to_slot_if_possible(W, slot)

//These procs handle putting s tuff in your hand. It's probably best to use these rather than setting l_hand = ...etc
//as they handle all relevant stuff like adding it to the player's screen and updating their over-lays.

//Returns the thing in our active hand
/mob/proc/get_active_hand()
	if(hand)	return l_hand
	else		return r_hand

//Returns the thing in our inactive hand
/mob/proc/get_inactive_hand()
	if(hand)	return r_hand
	else		return l_hand

//Declarations. Overrided in human/robots subtypes
//Puts the Item into your l_hand/r_hand if possible and calls all necessary triggers/updates. returns TRUE on success.
/mob/proc/put_in_l_hand(var/obj/item/Item)
/mob/proc/put_in_r_hand(var/obj/item/Item)

//Puts the item into our active hand if possible. returns 1 on success.
/mob/proc/put_in_active_hand(var/obj/item/W)
	return FALSE // Moved to human procs because only they need to use hands.

//Puts the item into our inactive hand if possible. returns 1 on success.
/mob/proc/put_in_inactive_hand(var/obj/item/W)
	return FALSE // As above.

//Puts the item our active hand if possible. Failing that it tries our inactive hand. Returns 1 on success.
//If both fail it drops it on the floor and returns 0.
//This is probably the main one you need to know :)
/mob/proc/put_in_hands(var/obj/item/W)
	if(!W)
		return FALSE
	W.forceMove(get_turf(src))
	W.layer = initial(W.layer)
	W.set_plane(initial(W.plane))
	W.dropped(usr)
	return FALSE

// Removes an item from inventory and places it in the target atom.
// If canremove or other conditions need to be checked then use unEquip instead.
/mob/proc/drop_from_inventory(var/obj/item/W, var/atom/Target = null, drop_flag = null)
	if(W)
		if(W.wielded)
			W.unwield(src)
		if(!Target)
			Target = loc

		remove_from_mob(W)
		if(!(W && W.loc))
			return TRUE // self destroying objects (tk, grabs)

		if(W.loc != Target)
			W.do_putdown_animation(Target, src)
			W.forceMove(Target, drop_flag)
		if(istype(src, /mob/living/carbon/human))
			var/mob/living/carbon/human/H = src
			H.regenerate_icons()
		else
			update_icons()
		return TRUE
	return FALSE

//Drops the item in our left hand
/mob/proc/drop_l_hand(var/atom/Target)
	return unEquip(l_hand, Target)

//Drops the item in our right hand
/mob/proc/drop_r_hand(var/atom/Target)
	return unEquip(r_hand, Target)

//Drops the item in our active hand. TODO: rename this to drop_active_hand or something
/mob/proc/drop_item(var/atom/Target)
	var/obj/item/I = get_active_hand()
	unEquip(I, Target, MOVED_DROP)

/mob/proc/drop_offhand(var/atom/Target)
	var/obj/item/I = get_inactive_hand()
	unEquip(I, Target, MOVED_DROP)

/mob/proc/is_holding(var/obj/item/W)
	return is_holding_in_active_hand(W) || is_holding_in_inactive_hand(W)

/mob/proc/is_holding_in_active_hand(var/obj/item/W)
	return get_active_hand() == W

/mob/proc/is_holding_in_inactive_hand(var/obj/item/W)
	return get_inactive_hand() == W

//You should never need to use these unless the item calling requires proper alignment with a structure.
/mob/proc/is_holding_in_l_hand(var/obj/item/W)
	return l_hand == W

/mob/proc/is_holding_in_r_hand(var/obj/item/W)
	return r_hand == W

/mob/proc/hands_are_full()
	return l_hand && r_hand

/*
	Removes the object from any slots the mob might have, calling the appropriate icon update proc.
	Does nothing else.

	DO NOT CALL THIS PROC DIRECTLY. It is meant to be called only by other inventory procs.
	It's probably okay to use it if you are transferring the item between slots on the same mob,
	but chances are you're safer calling remove_from_mob() or drop_from_inventory() anyways.

	As far as I can tell the proc exists so that mobs with different inventory slots can override
	the search through all the slots, without having to duplicate the rest of the item dropping.
*/
/mob/proc/u_equip(obj/W as obj)
	if (W == r_hand)
		r_hand = null
		update_inv_r_hand(0)
	else if (W == l_hand)
		l_hand = null
		update_inv_l_hand(0)
	else if (W == back)
		back = null
		update_inv_back(0)
	else if (W == wear_mask)
		wear_mask = null
		update_inv_wear_mask(0)
	return

/mob/proc/isEquipped(obj/item/I)
	if(!I)
		return FALSE
	return get_inventory_slot(I) != 0

/mob/proc/canUnEquip(obj/item/I)
	if(!I) //If there's nothing to drop, the drop is automatically successful.
		return TRUE
	var/slot = get_inventory_slot(I)
	return slot && I.mob_can_unequip(src, slot)

/mob/proc/get_inventory_slot(obj/item/I)
	var/slot = slot_none
	if (I.get_holding_mob() == src)
		slot = I.get_equip_slot()
	return slot

//This differs from remove_from_mob() in that it checks if the item can be unequipped first.
/mob/proc/unEquip(obj/item/I, var/atom/Target = null, force = 0) //Force overrides NODROP for things like wizarditis and admin undress.
	if(!canUnEquip(I))
		return
	if(I)
		LEGACY_SEND_SIGNAL(src, COMSIG_CLOTH_DROPPED, I)
		LEGACY_SEND_SIGNAL(I, COMSIG_CLOTH_DROPPED, src)
	return drop_from_inventory(I,Target)

//Attemps to remove an object on a mob.
/mob/proc/remove_from_mob(var/obj/O)
	src.u_equip(O)
	if (src.client)
		src.client.screen -= O
	O.layer = initial(O.layer)
	O.set_plane(initial(O.plane))
	O.screen_loc = null
	if(istype(O, /obj/item))
		var/obj/item/I = O
		I.forceMove(src.loc, MOVED_DROP)
		I.dropped(src)
	return TRUE

//This function is an unsafe proc used to prepare an item for being moved to a slot, or from a mob to a container
//It should be equipped to a new slot or forcemoved somewhere immediately after this is called
/mob/proc/prepare_for_slotmove(obj/item/I)
	src.u_equip(I)
	if (src.client)
		src.client.screen -= I
	I.layer = initial(I.layer)
	I.set_plane(initial(I.plane))
	I.screen_loc = null
	I.on_slotmove(src)
	return 1


//Returns the item equipped to the specified slot, if any.
/mob/proc/get_equipped_item(var/slot)
	switch(slot)
		if(slot_l_hand) return l_hand
		if(slot_r_hand) return r_hand
		if(slot_back) return back
		if(slot_wear_mask) return wear_mask
	return null

//Outdated but still in use apparently. This should at least be a human proc.
/mob/proc/get_equipped_items()
	return list()

/mob/proc/get_max_w_class()
	return 0 //zero

//Returns the inventory slot for the current hand
/mob/proc/get_active_hand_slot()
	if (hand)
		return slot_l_hand
	return slot_r_hand

/mob/proc/delete_inventory(var/include_carried = FALSE)
	for(var/entry in get_equipped_items(include_carried))
		drop_from_inventory(entry)
		qdel(entry)

/mob/proc/equip_to_slot_or_store_or_drop(obj/item/W as obj, slot)
	var/store = equip_to_slot_if_possible(W, slot, 0, 1, 0)
	if(!store)
		return equip_to_storage_or_drop(W)
	return store

/mob/proc/equip_to_storage_or_drop(obj/item/newitem)
	var/stored = equip_to_storage(newitem)
	if(!stored && newitem)
		newitem.forceMove(loc)
	return stored

// Returns all items which covers any given body part
/mob/proc/get_covering_equipped_items(var/body_parts)
	. = list()
	for(var/entry in get_equipped_items())
		var/obj/item/I = entry
		if(I.body_parts_covered & body_parts)
			. += I

/mob/living/carbon/human/verb/bag_equip()
	set name = "bag-equip"
	set hidden = TRUE

	var/obj/item/storage/S
	var/obj/item/AC = get_active_hand()
	var/obj/item/INAC = get_inactive_hand()

	if(back) //something on the back
		S = find_storage_in_slot(back)
		if(!S) //there is no storage, we try to:
			if(!AC) //if the hand is empty - we take the item from the back slot
				equip_to_from_back_storage(src.back)
			else //if the hand is full - we try to find an offhand backpack/RIG
				S = find_storage_in_slot(INAC)
				if(S)
					equip_to_from_bag(AC, S)
				else
					to_chat(src, SPAN_NOTICE("There's no place to put [AC] in."))
		else //if there is a backpack/RIG, we just equip into it
			equip_to_from_bag(AC, S)

	else //nothing on the back
		if(AC && can_equip(AC, slot_back, TRUE)) //if we can, we put an item from the hand onto the back
			equip_to_from_back_storage(AC)
		else //if not, we search for an off-hand backpack
			S = find_storage_in_slot(INAC)
			if(S)
				equip_to_from_bag(AC, S) //and equip into there
			else
				to_chat(src, SPAN_NOTICE("You are not holding anything to equip or draw."))

/mob/living/carbon/human/proc/equip_to_from_bag(var/obj/item/Item, obj/item/storage/store)
	if(Item)
		store.attackby(Item,src)
		return TRUE
	else if(!Item && store.contents.len >=1)
		var/return_hand = hand ? slot_l_hand : slot_r_hand
		equip_to_slot_if_possible(store.contents[store.contents.len], return_hand)
		return TRUE
	return FALSE

/*Verb to eq/unequip from the belt slot
I AM stupid sorry this is pretty much an altered copypasta
of the code I did for bags but it's also almost the same thing so forgive forget*/
/mob/living/carbon/human/verb/belt_equip()
	set name = "belt-equip"
	set hidden = 1

	var/obj/item/storage/S
	var/obj/item/AC = get_active_hand()

	if(belt) //something on the belt
		if(istype(belt, /obj/item/storage/belt)) //is it a storage belt?
			S = belt
		if(!S) //there is no storage belt, we try to:
			if(!AC) //if the hand is empty - we take the item from the belt slot
				equip_to_from_belt_storage(src.belt)
			else //if the hand is full - we try to find an offhand backpack/RIG
				to_chat(src, SPAN_NOTICE("There's already something on the belt."))
		else //if there is a backpack/RIG, we just equip into it
			equip_to_from_bag(AC, S)

	else //nothing on the belt
		if(AC && can_equip(AC, slot_belt, TRUE)) //if we can, we put an item from the hand onto the belt
			equip_to_from_belt_storage(AC)
		else if(AC)//if not, we search for an off-hand backpack
			to_chat(src, SPAN_NOTICE("[AC] won't fit on belt."))
		else
			to_chat(src, SPAN_NOTICE("You are not holding anything to equip or draw."))

//Verb to use the suit eq/unequip proc
//stolen from cev eris
/mob/living/carbon/human/verb/suit_storage_equip()
	set name = "suit-storage-equip"
	set hidden = 1

	var/obj/item/I = get_active_hand()
	if(I)
		if(src.s_store)
			to_chat(src, SPAN_NOTICE("You have no room to equip or draw."))
			return
		else
			equip_to_from_suit_storage(I)
	else if ( src.s_store )
		equip_to_from_suit_storage(src.s_store)
	else
		to_chat(src, SPAN_NOTICE("You are not holding anything to equip or draw."))
	return

//equips/unequips stuff into suit storage slot
//stolen from cev eris
/mob/living/carbon/human/proc/equip_to_from_suit_storage(obj/item/Item)
	if(Item == src.s_store)
		if(put_in_active_hand(Item))
			return TRUE
	else
		if(equip_to_slot_if_possible(Item, slot_s_store))
			return TRUE

/*Really sorry about those two but I didn't quite figure the [] out yet so
he he
equips/unequips stuff into back slot
remade from stolen cev eris code*/
/mob/living/carbon/human/proc/equip_to_from_back_storage(obj/item/Item)
	if(Item == src.back)
		if(put_in_active_hand(Item))
			return TRUE
	else
		if(equip_to_slot_if_possible(Item, slot_back))
			return TRUE

/*equips/unequips stuff into back slot
remade from stolen cev eris code*/
/mob/living/carbon/human/proc/equip_to_from_belt_storage(obj/item/Item)
	if(Item == src.belt)
		if(put_in_active_hand(Item))
			return TRUE
	else
		if(equip_to_slot_if_possible(Item, slot_belt))
			return TRUE

//searches for backpack or rig storage in the chosen slot and returns it
/mob/living/carbon/human/proc/find_storage_in_slot(slot)
	var/obj/item/storage/Stor
	if(istype(slot, /obj/item/storage/backpack))
		Stor = slot
	else if(istype(slot, /obj/item/rig))
		var/obj/item/rig/Rig = slot
		if(Rig.storage)
			Stor = Rig.storage.container
	return Stor
