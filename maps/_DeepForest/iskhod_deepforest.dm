//#include "map/old/_Deep_Forest.dmm"
//#include "map/old/_Prepper_Bunker.dmm"
//#include "map/old/_River_Forest.dmm"

#include "map/_Beast_Cave.dmm"
#include "map/_Greyson_Field_Office.dmm"
#include "map/_River_To_Colony.dmm"
#include "map/_Isk_DeepForest.dmm"
#include "map/_Isk_ExcelCompound.dmm"
#include "map/_Isk_Spaceport.dmm"
#include "map/isk_snowmap.dmm"

/obj/map_data/iskhod_df
	name = "Deep Forest"
	is_station_level = FALSE
	is_player_level = TRUE
	is_contact_level = FALSE
	is_accessable_level = FALSE
	is_sealed = TRUE
	generate_asteroid = TRUE
	height = 5
	digsites = "TECHNICAL"

/obj/map_data/excel_compound
	name = "Excel Compound"
	is_station_level = FALSE
	is_player_level = TRUE
	is_contact_level = FALSE
	is_accessable_level = FALSE
	is_sealed = TRUE
	generate_asteroid = TRUE
	height = 3
	digsites = "TECHNICAL"

/obj/map_data/iskhod_spaceport
	name = "Spaceport"
	is_station_level = FALSE
	is_player_level = TRUE
	is_contact_level = FALSE
	is_accessable_level = FALSE
	is_sealed = TRUE
	generate_asteroid = TRUE
	height = 2
	digsites = "TECHNICAL"

/obj/map_data/greyson_field_offices
	name = "Greyson Field Offices"
	is_station_level = FALSE
	is_player_level = TRUE
	is_contact_level = TRUE
	is_accessable_level = FALSE
	is_sealed = TRUE
	generate_asteroid = FALSE
	height = 2

/obj/map_data/river_to_colony
	name = "Scrap Haven"
	is_station_level = FALSE
	is_player_level = TRUE
	is_contact_level = FALSE
	is_accessable_level = FALSE
	is_sealed = TRUE
	height = 3
	generate_asteroid = TRUE
	digsites = "WAR"

/obj/map_data/snow_village
	name = "Snow Village"
	is_station_level = FALSE
	is_player_level = TRUE
	is_contact_level = FALSE
	is_accessable_level = TRUE
	is_sealed = TRUE
	height = 2
	generate_asteroid = FALSE

/obj/map_data/beast_cave
	name = "Beast Cave"
	is_station_level = FALSE
	is_player_level = TRUE
	is_contact_level = FALSE
	is_accessable_level = FALSE
	is_sealed = TRUE
	generate_asteroid = TRUE
	height = 1
	digsites = "TEMPLE"

/*
/obj/map_data/the_vault //No longer currently used
	name = "Bunker Vault"
	is_station_level = FALSE
	is_player_level = TRUE
	is_contact_level = FALSE
	is_accessable_level = FALSE
	is_sealed = TRUE
	generate_asteroid = TRUE
	height = 1

/obj/map_data/river_forest
	name = "River Forest"
	is_station_level = FALSE
	is_player_level = TRUE
	is_contact_level = FALSE
	is_accessable_level = FALSE
	is_sealed = TRUE
	generate_asteroid = TRUE
	height = 1
	digsites = "Fossil"
*/
