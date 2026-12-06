class_name CreditsRoll
extends RefCounted










const MAKER: = "RBGames"





static var assets_on: bool = UserArgs.args.has("--creditassets")




static var models_on: bool = not UserArgs.args.has("--nocreditmodels")



static func shown(work: Dictionary) -> bool:
	if bool(work.get("asset", false)):
		return assets_on
	if bool(work.get("model", false)):
		return models_on or assets_on
	return true






const LEAD_BACKER: = "GAY_WEED_DAD_69"





const LEAD_TESTERS: = [
	"Nexus188", "Tadler", "Chaosindustries", "Padre", "WITNESS_ME", "bruh5h", "OVERLORD", "PabloCZ", "Slend", "atacms", 
	"Schnitzel", "CHAOS_HAUKR", "Perafilozof", 
]





const VOICES: = [
	["James ‘Jimmy’ Lee", "the West's soldiers in battle"], 
	["Voke", "the West's high command"], 
]








const PLAYTESTERS: = [
	"Akarath", "antipyev10", "Bandanner", "Batts", "BeasTucan", "BIG WOO", "Boggy", "Cainhurst", 
	"canarchiste_cabrelbeuk", "Chip Rockets", "Creeperman10106", "DaHerb", "Danny_Boi PC", "DarthBlitz", "Dave 76", 
	"Deathfinch", "DQ", "Dvsire", "E1VAPL.", "Eaucram", "Eccle", "Ethereal Focus", "Ettyg99", "FriendlyBurrito", "Frog", 
	"Frost_Blasted", "goofis", "Graboid", "Huggypig", "HVT : Weezie", "IcoMak", "Jaywray", "Jesse", "JimmE", "LilTollie", 
	"Mariopl97", "Nehemv4", "old ahh ZD30", "Operator_Cheese", "Or6nge_", "OTW", "Peliguano", "pepper0nc1n1", 
	"perzivval", "PonchoParty", "Pykls", "Remplisseur de Gourde", "SG Dragon", "SGodly", "shadow0095628", "Simon", 
	"Sinki", "SkypointMDX", "Snakeoids", "Snoopy", "Soulk", "ThatMedi", "TrevH", "Tweatch", "UEemperor", "Vader", "Vito", 
	"Waffenbrüder", "youssefbassem", "ZLexic", 
]



const KOFI: = ["Daniel Rey Vega", "objectiveforcewarrior", "b6ndit"]


const CC_BY: = [
	["re1monsen", "Stretcher"], 
	["Labus", "ZIL157 P-15 Flat Face radar"], 
	["00amza", "Pickup Truck"], 
	["Chenchanchong", "Rusty truck"], 
	["s-k_2005", "MANPADS model 9K333 Verba"], 
	["minhnguyenle0712", "Wheel Barrow"], 
	["Ashley Aslett", "Hind Attack Helicopter"], 
	["Kvasovich", "M2 Browning"], 
	["HMD'sculptor", "Mortar 60"], 
	["Killian_Delias", "Tank Trap"], 
	["Brout", "Ural 4320"], 
	["Renafox", "Destroyed Car 07 (Raw Scan), Destroyed Car 03 (Raw Scan), Gutted Junkyard Car (Free Raw Scan), Destroyed Car 03 / Backrooms Car (Gameready ver)"], 
	["Dari", "Coniferous Forest Assets Pack, Various Forest Assets Pack"], 
	["Helindu", "Highpoly rocks - Free Download"], 
	["Cleuza Costa", "Set of Modular Rocks"], 
	["JonhGillessen", "Free Rock Assets Pack"], 
	["PlantCatalog", "Realistic HD Rosemary willow (53/99), Realistic HD Chinese jungle geranium (8/10)"], 
	["charles.cla", "Lemon Grass"], 
	["Gatyh Interactive", "Low Poly Stylized 2D Grass"], 
	["Darren McNerney 3D", "Metal Crate"], 
	["lm9241221", "TOYOTA DO AFEGANISTÃO (LOW POLY)"], 
]
const CC_BY_FOOT: = "From Sketchfab, under the Creative Commons Attribution 4.0 licence (creativecommons.org/licenses/by/4.0). Cut down, fitted and repainted for the game."


const WORKS: = [
	{
		"head": "Models", 
		"model": true, 
		"rows": [
			["ultra3dmodels", "the M35 lorry, the M119 howitzer, the BTR-80, BMP-3, Stryker, M113, MT-LB, MaxxPro, Kozak-5, T-90A, Gepard, Kub, Tornado-G and TOS-1A"], 
			["ShuyangXi", "the T-72, the BM-13 and the missile launcher"], 
			["bogdanzhukov2012", "the soldiers of the West, the East and the rebels"], 
			["VityaB", "the Ratnik"], 
			["DarkTide Studios", "the naval infantryman"], 
			["PsyTi", "the M4 and its sights"], 
			["pedrobg", "the AK"], 
			["Reallusion", "the ActorCore M4"], 
			["ryzhkov-3d-models", "the Apache"], 
			["sergeykoznov", "the Black Hawk"], 
			["agitek", "the Bradley"], 
			["sinan-alzayde", "the B-52"], 
			["Luthendril", "the Spike"], 
			["MB-Studio", "the sniper's rifle and ghillie"], 
			["sanchiesp", "the ground drone"], 
			["EveryThing-Store", "the gun truck"], 
			["Lovely-3D", "the burnt-out jeep"], 
			["ellebetsch", "the bridge tank"], 
			["AndrasJordaki", "the parachute"], 
			["NeoStarStudios", "the old cars and the panel blocks"], 
			["3drille, Figur-Assets", "the industrial town"], 
			["scanforge", "the scanned wrecks"], 
			["hazex, Studio-Lab, LowPolyDays", "the trenches, the bunkers and the sandbags"], 
			["albaro3d, MLaDelfa", "the antenna and the crates"], 
			["KangaroOz3D", "the date palms and the war table's maps"], 
			["omda, engigraph, 3dReach, ehsangharaei", "FRONTLINES' war table, its candlestick, compass and AK"], 
			["Evermotion, levelUP, CgHelios", "the autumn and winter trees"], 
		], 
		"foot": "Also from Sketchfab: Console Art Cybernetic, vertexmonster, davidtsoenyane, Mathias De Potter, Noah, Sousinho, zekson3d, Luka Feric, mohamedhussien, Varleyhal, klara.kacir, assetfactory, MaX3Dd, EXcaliburK117, evolveduk, stylo0, cstys1994 and Juka.", 
	}, 
	{
		"head": "Animation", 
		"asset": true, 
		"rows": [
			["Reallusion", "ActorCore motion capture"], 
			["Kubold", "Cover (Rifle) Animset Pro"], 
			["MorStudios", "Rifle Locomotion Pro"], 
			["Gamma Studio", "Crouch Rifle Animation"], 
			["NexaFrame", "Med & Healing Animations"], 
			["MotionCapify", "Tactical Hand Signal Anim Set"], 
			["Kalungis_Arcana", "Quick Motion - NPC Carry & Pick Up Kit"], 
			["Wondar", "the grenade through the door"], 
			["Mixamo", "many of the men's moves"], 
		], 
	}, 
	{
		"head": "Sound", 
		"asset": true, 
		"rows": [
			["Frank Bry, The Recordist", "GUNFIRE HD Pro, Bell 206 Helicopter HD Pro"], 
			["Pole Position Production", "The Outdoor Gun Acoustics Library, The Indoor Gun Acoustics Library, The Warfare Library 3"], 
			["ZapSplat", "the tanks' engines and tracks"], 
			["THsalo, qubodup", "the car alarm, the alert and the FPV drone (Freesound)"], 
			["DanGasior, bruno.auzet", "the meadows (Freesound)"], 
			["shut_up_ghost, soundreality", "the wind (Pixabay)"], 
			["freesound_community", "the air in the tunnels (Pixabay)"], 
		], 
	}, 
	{
		"head": "Textures and scans", 
		"asset": true, 
		"rows": [
			["Poly Haven", "ground, walls, rooms, rubble, trees and rocks"], 
			["Quixel Megascans", "roads, walls and floors"], 
			["Dan Dennis", "a steel plate in the industrial town (Unsplash)"], 
		], 
		"foot": "Poly Haven's artists: Rob Tuytel, Amal Kumar, Charlotte Baglioni, Dario Barresi, Dimitrios Savva, Rico Cilliers, Jenelle van Heerden, James Ray Cock, Greg Zaal, Jan Burghardt, Sergej Majboroda, Jurita Burger, Yann Kervran, colormass, eye-candy.xyz, Adam Nekola, Anzor Lezhava, Aron Łyczek, Arrangemonk, Benny Weimer, Caspian Fortune, Ethan Place, Fabi_G, Fran Calvente, Gabriel Radić, GurJas Studios, Joe Seabuhr, John Malcolm, Jorge Camacho, Kirill Sannikov, Kosan Aziz, Kuutti Siitonen, Luca B, MP, Mateusz Sadek, Maximilian Schuster, Mia Pecina Zorko, Monsta3D, Oliver Harries, Pacific Penguin, Patrik Pangerl, Rahul Chaudhary, SV Garip, Savva Zakharov, Sean Buckley, Serhii Khromov, Slinc, Thomas Paul Mouilleron, Ulan Cabanilla and Vibrant Nordic.", 
	}, 
	{
		"head": "Type", 
		"rows": [
			["Rasmus Andersson", "Inter, with the Inter Project Authors"], 
		], 
	}, 
	{
		"head": "Engine and code", 
		"rows": [
			["Godot Engine", "Juan Linietsky, Ariel Manzur and the Godot contributors (godotengine.org)"], 
			["GodotSteam", "GP Garcia, Chris Ridenour and contributors"], 
			["Sentry", "the crash reports"], 
			["Valve", "Steamworks"], 
			["Inigo Quilez", "the star on the flags"], 
		], 
		"foot": "Their licences, and those of the parts of the engine, are under THIRD-PARTY LICENCES.", 
	}, 
]



const COMPONENTS: = [
	["GodotSteam", "2015-Current, GP Garcia, Chris Ridenour, and Contributors", "Expat"], 
	["Sentry SDK for Godot", "2024 Sentry", "Expat"], 
	["sentry-native and sentry-cocoa (in the Sentry SDK)", "Sentry (https://sentry.io) and individual contributors", "Expat"], 
	["Crashpad (in the Sentry SDK for Windows)", "2018 The Crashpad Authors", "Apache-2.0"], 
	["mini_chromium (in Crashpad)", "The Chromium Authors", "BSD-3-clause"], 
	["zlib (in Crashpad)", "1995-2022 Jean-loup Gailly and Mark Adler", "Zlib"], 
	["Inter (the menus' type)", "2016 The Inter Project Authors (https://github.com/rsms/inter)", "OFL-1.1"], 
	["sdStar5 (the flags' star)", "2019 Inigo Quilez", "Expat"], 
	["Steamworks API", "Valve Corporation", "the Steamworks SDK Access Agreement"], 
]
