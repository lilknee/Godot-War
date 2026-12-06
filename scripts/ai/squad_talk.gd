class_name SquadTalk
extends RefCounted






































































const SQUAD_SIGNS: = preload("res://scripts/ai/squad_signs.gd")
enum Kind{SPEECH, SHOUT, THOUGHT}


enum P{CHAT, ORDER, ALARM}

static var enabled: = not UserArgs.args.has("--nosquadtalk")

const THINK_EVERY: = 0.1

const WAIT_MAX: = [1.8, 3.0, 0.4]

const DUR_BASE: = 1.05
const DUR_PER_CHAR: = 0.055
const DUR_MIN: = 1.6
const DUR_MAX: = 3.6

const REPLY_GAP: = 0.12

const EARSHOT: = 34.0


const CLOSE_CALL: = 14.0


const LOST_AFTER: = 3.5

const WHO_SUPPRESSION: = 0.5

const URGE_AFTER: = 11.0

const URGE_BACK_SUPPRESSION: = 0.62

const PINNED_SPOKEN: = 2.4


const REST: = {
	&"reload": 5.0, &"moving": 4.5, &"set": 7.0, &"kill": 3.0, &"lost": 22.0, 
	&"who": 25.0, &"urge": 45.0, &"back": 40.0, &"pinned": 15.0, &"bumped": 4.0, 
	&"contact": 2.5, &"more": 10.0, &"regroup": 12.0, &"fix": 6.0, 
	&"dead": 3.0, &"clear": 30.0, &"dive": 2.0, 
	&"sq_lead": 8.0, &"sq_spread": 14.0, &"sq_file": 14.0, &"sq_firm": 10.0, 
	&"sq_mount": 8.0, &"sq_dismount": 8.0, &"sq_cheer": 20.0, &"sq_cheer_ack": 20.0, 
	&"handup": 2.0, &"handup_ack": 2.0, 
	&"rope_call": 6.0, &"rope_throw": 2.0, &"rope_again": 2.0, &"rope_pull": 4.0, 
	&"rope_cover": 8.0, &"rope_join": 1.0, &"rope_heave": 4.5, &"rope_in": 4.0, 
	&"pen_freed": 20.0, &"pen_empty": 20.0, &"cant_reach": 20.0, 
	&"sniper": 12.0, &"cease": 8.0, 

	&"ap_plan_assault": 8.0, &"ap_plan_pincer": 8.0, &"ap_plan_line": 8.0, &"ap_plan_smoke": 8.0, 
	&"ap_plan_trench": 8.0, &"ap_plan_house": 8.0, &"ap_plan_bunker": 8.0, &"ap_plan_creep": 8.0, 
	&"ap_plan_rush": 8.0, &"ap_plan_support": 8.0, &"ap_ack": 4.0, &"ap_fire": 14.0, &"ap_go": 6.0, 
	&"ap_moving": 6.0, &"ap_hold": 18.0, &"ap_online": 20.0, &"ap_mortar": 20.0, &"ap_drone": 20.0, 
	&"ap_cease": 15.0, &"ap_smoke": 4.0, &"ap_smoke_wait": 8.0, &"ap_set": 8.0, &"ap_nogo": 15.0, 
	&"ap_rush": 9.0, &"ap_frag": 2.5, &"ap_frags": 8.0, &"ap_lift": 10.0, &"ap_through": 8.0, 
	&"ap_fight": 14.0, &"ap_edge": 10.0, &"ap_in": 10.0, &"ap_bay": 6.0, &"ap_bend": 5.0, 
	&"ap_gun_down": 8.0, &"ap_taken": 15.0, &"ap_taken_ack": 15.0, &"ap_back": 10.0, &"ap_back_ack": 10.0, 
	&"ap_rally": 20.0, &"ap_friends": 25.0, &"ap_coming": 20.0, &"ap_moved": 15.0, &"ap_rocket": 8.0, 
	&"ap_numbers": 15.0, &"ap_corridor": 10.0, &"ap_corridor_next": 3.0, &"ap_down_wait": 9.0, &"ap_break": 20.0, 
}


const NAMES: = [
	["MILLER", "HAYES", "REYES", "KOWALSKI", "BROOKS", "DAVIS", "NGUYEN", "OKAFOR", 
		"MURPHY", "JENSEN", "WALSH", "PARKER", "COLLINS", "SANTOS", "BAKER", "FISCHER", 
		"GRANT", "HOLT", "MORGAN", "TURNER", "DUBOIS", "HANSEN", "RIVERA", "SHAW"], 
	["IVANOV", "PETROV", "SOKOLOV", "VOLKOV", "KOZLOV", "MOROZOV", "ORLOV", "LEBEDEV", 
		"POPOV", "SEMYONOV", "EGOROV", "PAVLOV", "ZAITSEV", "BELOV", "TITOV", "KUZNETSOV", 
		"MAKAROV", "NIKITIN", "GROMOV", "FROLOV", "ZHUKOV", "KRYLOV", "DENISOV", "BORISOV"], 
	["KARIM", "YUSUF", "DAVIT", "ARMAN", "RUSLAN", "TARIQ", "SAMIR", "OMAR", "AZIZ", 
		"BASHIR", "NABIL", "FARID", "HAMZA", "ILYAS", "JAMAL", "KHALID", "MALIK", "RASHID", 
		"SULTAN", "TIMUR", "VAHID", "ZAUR", "EMIL", "GORAN"], 
]

const LEADER_WORD: = [["SARGE", "SERGEANT"], ["SERGEANT", "COMMANDER"], ["BOSS", "CHIEF"]]
const HOURS: = ["TWELVE", "ONE", "TWO", "THREE", "FOUR", "FIVE", "SIX", "SEVEN", "EIGHT", 
	"NINE", "TEN", "ELEVEN"]








const BANK: = {




	&"ap_plan_assault": {"kind": Kind.SHOUT, "texts": [
		"BASE OF FIRE HERE! ASSAULT TEAM GOES ROUND THE {SIDE}!", 
		"THE {SIDE} SIDE HAS THE COVER. ASSAULT TEAM, THAT'S YOUR WAY!", 
		"WE FIX THEM FROM HERE. THREE OF YOU, ROUND THE {SIDE}!", 
		"GUN STAYS WITH ME! ASSAULT TEAM, ROUND THE {SIDE} ON MY WORD!", 
		"I WANT A BASE OF FIRE! ASSAULT TEAM, READY TO GO {SIDE}!"]}, 
	&"ap_plan_pincer": {"kind": Kind.SHOUT, "texts": [
		"TWO TEAMS, ONE EACH SIDE! THE REST FIRE WITH ME!", 
		"WE CLOSE ON THEM FROM BOTH SIDES! BASE OF FIRE HERE!", 
		"LEFT TEAM, RIGHT TEAM, ON MY WORD! THE GUN STAYS!"]}, 
	&"ap_plan_line": {"kind": Kind.SHOUT, "texts": [
		"ON LINE! WE GO IN BY RUSHES!", "NO WAY ROUND. ON LINE, AND WE BOUND IN!", 
		"EVERYBODY ON LINE! ONE HALF MOVES, ONE HALF SHOOTS!"]}, 
	&"ap_plan_smoke": {"kind": Kind.SHOUT, "texts": [
		"SMOKE FIRST, THEN WE GO THROUGH IT!", "GET YOUR SMOKE READY! WE CROSS BEHIND IT!", 
		"NO COVER OUT THERE. WE MAKE OUR OWN. SMOKE!"]}, 
	&"ap_plan_trench": {"kind": Kind.SHOUT, "texts": [
		"WE TAKE THE TRENCH FROM ITS END!", "IN AT THE END AND ROLL IT UP, BAY BY BAY!", 
		"BASE OF FIRE ON THAT TRENCH! ASSAULT TEAM TO ITS END!"]}, 
	&"ap_plan_house": {"kind": Kind.SHOUT, "texts": [
		"THAT HOUSE. FIRE ON THE WINDOWS, STACK ON THE DOOR!", "WE'RE TAKING THE HOUSE! ASSAULT TEAM TO THE DOOR!", 
		"KEEP THE WINDOWS BUSY! STACK UP ON THE SIDE DOOR!"]}, 
	&"ap_plan_bunker": {"kind": Kind.SHOUT, "texts": [
		"ALL FIRE ON THAT GUN! TWO MEN ROUND ITS BLIND SIDE!", "EVERYTHING ON THE GUN! GRENADE TEAM, GO ROUND!", 
		"KNOCK OUT THAT GUN! TWO OF YOU, BLIND SIDE, GRENADES!"]}, 
	&"ap_plan_creep": {"kind": Kind.SPEECH, "texts": [
		"PAIRS, ONE AT A TIME. STAY LOW.", "WE WORK FORWARD IN PAIRS. NOBODY BUNCHES UP.", 
		"SLOW AND LOW. FIRST PAIR, GO WHEN YOU'RE READY."]}, 
	&"ap_plan_rush": {"kind": Kind.SHOUT, "texts": [
		"THEY'RE RIGHT THERE! THROUGH THEM, NOW!", "NO TIME! ASSAULT THROUGH!", "CLOSE ENOUGH! GO, GO, GO!"]}, 
	&"ap_plan_support": {"kind": Kind.SHOUT, "texts": [
		"FIRING LINE HERE! KEEP THEIR HEADS DOWN!", "WE DON'T GO IN. WE SHOOT THEM OFF IT!", 
		"EVERY RIFLE ON LINE! WE'RE THE BASE OF FIRE!"]}, 
	&"ap_ack": {"kind": Kind.SHOUT, "texts": [
		"ROGER!", "ON IT!", "GOT IT!", "UNDERSTOOD, {LEADER}!", "READY WHEN YOU SAY!"]}, 
	&"ap_fire": {"kind": Kind.SHOUT, "texts": [
		"SUPPRESSING!", "ROUNDS ON THEM!", "KEEP IT GOING! DON'T LET THEM UP!", 
		"PICK YOUR MAN AND KEEP HIM DOWN!"]}, 
	&"ap_go": {"kind": Kind.SHOUT, "texts": [
		"THEIR HEADS ARE DOWN. ASSAULT TEAM, GO!", "NOW! ASSAULT TEAM, MOVE!", 
		"WE HAVE THE FIREFIGHT. GO, GO!", "THEY'RE PINNED! MOVE OUT!"]}, 
	&"ap_moving": {"kind": Kind.SHOUT, "texts": [
		"MOVING!", "ASSAULT TEAM MOVING!", "ON OUR WAY ROUND!", "WE'RE OFF!"]}, 
	&"ap_hold": {"kind": Kind.SHOUT, "texts": [
		"TOO MANY OF THEM. WE HOLD HERE!", "NOT YET! KEEP FIRING!", "WE DON'T GO UNTIL THEY'RE DOWN!", 
		"HOLD THE LINE! WE NEED MORE GUNS ON THEM!"]}, 
	&"ap_online": {"kind": Kind.SHOUT, "texts": [
		"EVERYBODY ON LINE! FILL IN LEFT AND RIGHT!", "ALL RIFLES UP HERE! SPREAD OUT!", 
		"COME UP ON LINE! FIVE METRES APART!"]}, 
	&"ap_mortar": {"kind": Kind.SHOUT, "texts": [
		"GET MORTARS ON THAT POSITION!", "MORTARS, ON THEM, NOW!", "CALL IT IN! MORTARS ON THE POSITION!"]}, 
	&"ap_drone": {"kind": Kind.SHOUT, "texts": [
		"PUT A DRONE ON THAT GUN!", "DRONE ON THE GUN, NOW!"]}, 
	&"ap_cease": {"kind": Kind.SHOUT, "texts": [
		"CEASE THE MORTARS! WE'RE CLOSE!", "CHECK FIRE ON THE MORTARS! OUR MEN ARE IN THERE!"]}, 
	&"ap_smoke": {"kind": Kind.SHOUT, "texts": ["SMOKE OUT!", "SMOKE'S OUT!", "POPPING SMOKE!"]}, 

	&"ap_corridor": {"kind": Kind.SHOUT, "texts": ["SMOKE THE WAY IN!", "SMOKE AHEAD, STAY IN IT!", 
		"LAYING SMOKE TO THE TRENCH!", "SMOKE ALL THE WAY IN!"]}, 
	&"ap_corridor_next": {"kind": Kind.SHOUT, "texts": ["NEXT SMOKE!", "ANOTHER ONE AHEAD!", "KEEP THE SMOKE GOING!", 
		"SMOKE, THEN MOVE!"]}, 

	&"ap_break": {"kind": Kind.SHOUT, "texts": ["WE CAN'T WIN THIS FROM HERE! BACK OUT OF THEIR REACH!", 
		"THEY'RE DUG IN TOO DEEP! PULL BACK, WE NEED ANOTHER SQUAD!", "BREAK CONTACT! WE WAIT FOR SUPPORT!"]}, 

	&"ap_down_wait": {"kind": Kind.SHOUT, "texts": ["MAN DOWN! KEEP FIRING, WE GET HIM AFTER!", 
		"MAN DOWN! HEADS DOWN FIRST, THEN HIM!", "HE WAITS! KEEP UP THE FIRE!", "MAN DOWN! STAY ON YOUR RIFLES!"]}, 
	&"ap_smoke_wait": {"kind": Kind.SHOUT, "texts": [
		"WAIT FOR THE SMOKE!", "LET IT BUILD!", "HOLD! LET THE SMOKE STAND!"]}, 
	&"ap_set": {"kind": Kind.SHOUT, "texts": [
		"IN POSITION ON THE FLANK!", "ASSAULT TEAM SET!", "WE'RE ON THEIR SIDE. READY!"]}, 
	&"ap_nogo": {"kind": Kind.SHOUT, "texts": [
		"MORE OF THEM THAN WE THOUGHT! HOLDING HERE!", "NO GO! THERE'S {N} OF THEM! WE FIRE FROM HERE!", 
		"TOO MANY TO RUSH! WE SHOOT FROM THE FLANK!"]}, 
	&"ap_rush": {"kind": Kind.SHOUT, "texts": ["BOUNDING!", "COVER ME! MOVING!", "NEXT BOUND! GO!"]}, 
	&"ap_frag": {"kind": Kind.SHOUT, "texts": ["FRAG OUT!", "GRENADE OUT!", "FRAG! FRAG!"]}, 
	&"ap_frags": {"kind": Kind.SHOUT, "texts": [
		"GRENADES! EVERYTHING YOU HAVE!", "FRAGS IN, THEN WE GO!", "GRENADES, NOW! ALL OF YOU!"]}, 
	&"ap_lift": {"kind": Kind.SHOUT, "texts": [
		"LIFT FIRE! LIFT FIRE!", "SHIFT FIRE! THEY'RE GOING IN!", "CHECK FIRE! FRIENDLIES ON IT!"]}, 
	&"ap_through": {"kind": Kind.SHOUT, "texts": [
		"GOING THROUGH!", "ASSAULTING!", "THROUGH THE POSITION! DON'T STOP ON IT!"]}, 
	&"ap_fight": {"kind": Kind.SHOUT, "texts": [
		"THEY'RE STILL UP! FIGHT FROM HERE!", "NOT YET! SHOOT THEM OFF IT FIRST!"]}, 
	&"ap_edge": {"kind": Kind.SHOUT, "texts": ["ON THE EDGE!", "AT THE LIP! FRAG GOING IN!"]}, 
	&"ap_in": {"kind": Kind.SHOUT, "texts": ["IN!", "WE'RE IN THE TRENCH!", "FOOTHOLD!"]}, 
	&"ap_bay": {"kind": Kind.SHOUT, "texts": ["BAY CLEAR! NEXT!", "CLEAR! MOVING UP!", "NEXT BAY!"]}, 
	&"ap_bend": {"kind": Kind.SHOUT, "texts": [
		"FRAG ROUND THE BEND!", "GRENADE ROUND THE CORNER!", "FRAG AHEAD!"]}, 
	&"ap_gun_down": {"kind": Kind.SHOUT, "texts": ["GUN'S DOWN!", "THAT GUN'S OUT!", "GOT THE GUNNER!"]}, 
	&"ap_taken": {"kind": Kind.SHOUT, "texts": [
		"POSITION'S OURS! ALL-ROUND WATCH!", "WE HAVE IT! WATCH FOR THE COUNTER-ATTACK!", 
		"CLEAR! SPREAD OUT, FACE OUT!", "IT'S OURS. AMMO CHECK, THEN EYES OUT!"]}, 
	&"ap_taken_ack": {"kind": Kind.SPEECH, "texts": [
		"LEFT SIDE CLEAR.", "RIGHT SIDE CLEAR.", "CLEAR HERE.", "ALL CLEAR THIS END."]}, 
	&"ap_back": {"kind": Kind.SHOUT, "texts": [
		"BREAK CONTACT! BACK THE WAY WE CAME!", "PULL BACK! SMOKE, AND MOVE!", 
		"CALL IT OFF! FALL BACK TO THE LINE!", "WE'RE NOT TAKING THIS ONE. BACK, NOW!"]}, 
	&"ap_back_ack": {"kind": Kind.SHOUT, "texts": [
		"FALLING BACK!", "MOVING BACK! COVER US!", "COMING BACK TO YOU!"]}, 
	&"ap_rally": {"kind": Kind.SPEECH, "texts": [
		"WE HOLD THIS LINE. NOBODY GOES BACK IN WITHOUT MORE MEN.", "EVERYBODY HERE? SOUND OFF.", 
		"STAY ON THIS LINE. WE WAIT FOR HELP."]}, 
	&"ap_friends": {"kind": Kind.SHOUT, "texts": [
		"SECOND SQUAD'S WITH US! NOW WE HAVE THE NUMBERS!", "WE'VE GOT HELP ON THE LINE! GET READY TO GO!", 
		"MORE RIFLES ON OUR FLANK! THIS CHANGES IT!"]}, 
	&"ap_coming": {"kind": Kind.SHOUT, "texts": [
		"THEY'RE COMING TO US! HOLD, AND LET THEM COME!", "HERE THEY COME! STAY DOWN AND SHOOT!", 
		"NO NEED TO GO TO THEM. THEY'RE COMING!"]}, 
	&"ap_moved": {"kind": Kind.SHOUT, "texts": ["THEY'VE PULLED OUT! NEW PLAN!", "THEY'VE MOVED! HOLD UP!"]}, 
	&"ap_rocket": {"kind": Kind.SHOUT, "texts": ["ROCKET ON THE GUN!", "BACKBLAST CLEAR! ROCKET!"]}, 
	&"ap_numbers": {"kind": Kind.SHOUT, "texts": ["TWO TO ONE NOW. WE GO!", "WE HAVE THE NUMBERS! GET READY!"]}, 

	&"pen_freed": {"kind": Kind.SPEECH, "texts": [
		"THEY'RE FREE.", "GOT THEM. MOVE!", "THEY'RE OUT. STAY WITH US!"]}, 
	&"cant_reach": {"kind": Kind.SPEECH, "texts": [
		"I CAN'T GET TO HIM.", "CAN'T REACH HIM FROM HERE.", "NO WAY THROUGH TO HIM."]}, 
	&"pen_empty": {"kind": Kind.SPEECH, "texts": [
		"EMPTY. THEY'VE MOVED THEM.", "NOBODY HERE. THEY'VE MOVED THEM.", "TOO LATE. THEY'RE GONE."]}, 

	&"contact": {"kind": Kind.SHOUT, "texts": [
		"CONTACT {DIR}!", "CONTACT! {PLACE}, {DIR}!", "ENEMY {DIR}! {RANGE} METRES!", 
		"EYES ON! {PLACE}!", "MOVEMENT {DIR}! {PLACE}!", "{PLACE}! {CLOCK} O'CLOCK!", 
		"CONTACT, {CLOCK} O'CLOCK, {RANGE} METRES!", "I SEE HIM! {PLACE}!", 
		"ENEMY! {PLACE}, {RANGE} METRES!", "CONTACT {DIR}! {RANGE} METRES, {PLACE}!"]}, 
	&"contact_close": {"kind": Kind.SHOUT, "texts": [
		"HE'S RIGHT THERE!", "CONTACT! CLOSE! {DIR}!", "RIGHT ON TOP OF US!", 
		"{PLACE}! RIGHT THERE!", "CLOSE! {PLACE}! {DIR}!", "{DIR}! {DIR}! HE'S RIGHT THERE!", 
		"CONTACT! TEN METRES!", "THEY'RE RIGHT HERE!"]}, 
	&"contact_more": {"kind": Kind.SHOUT, "texts": [
		"ANOTHER ONE, {DIR}!", "SECOND CONTACT! {PLACE}!", "THERE'S MORE OF THEM, {DIR}!", 
		"TWO OF THEM! {PLACE}!", "NEW CONTACT {CLOCK} O'CLOCK!", "MORE! {PLACE}, {DIR}!"]}, 
	&"contact_ack": {"kind": Kind.SHOUT, "texts": [
		"RETURN FIRE!", "GET DOWN! RETURN FIRE!", "I SEE HIM! FIRE!", "PUT ROUNDS ON HIM!", 
		"EVERYBODY DOWN! FIRE!", "TAKE COVER! RETURN FIRE!", "WHERE?!", "WHERE, WHERE?!"]}, 
	&"contact_where": {"kind": Kind.SHOUT, "texts": [
		"{PLACE}! {CLOCK} O'CLOCK!", "THERE! {PLACE}!", "{DIR}! {PLACE}!", 
		"{CLOCK} O'CLOCK! {PLACE}!", "{PLACE}, {RANGE} METRES! {DIR}!"]}, 
	&"bumped": {"kind": Kind.SHOUT, "texts": [
		"CONTACT! RIGHT HERE!", "THEY'RE HERE! RIGHT IN FRONT!", "WE WALKED INTO THEM!", 
		"CONTACT! GET DOWN!", "HE'S RIGHT HERE!", "ENEMY! ON US!"]}, 

	&"fix": {"kind": Kind.SHOUT, "texts": [
		"HOLD HERE! SUPPRESS!", "BASE OF FIRE, ON ME!", "PIN HIM DOWN!", "KEEP HIM BUSY!", 
		"GET SOME FIRE ON THAT {PLACE}!", "FIND COVER! RETURN FIRE!", 
		"STAY IN COVER AND SHOOT!", "NOBODY MOVES! PUT ROUNDS ON HIM!"]}, 
	&"fix_ack": {"kind": Kind.SPEECH, "texts": [
		"COPY!", "ON IT!", "SUPPRESSING!", "GOT IT!", "HOLDING!", "UNDERSTOOD!"]}, 

	&"c_propose": {"kind": Kind.SPEECH, "texts": [
		"{NAME}! TAKE {MATE}, GO {SIDE}!", "{NAME}, {MATE}! FLANK {SIDE}, {ROUTE}!", 
		"WE GO ROUND THE {SIDE}! {NAME}, YOU LEAD!", "{NAME}! YOU AND {MATE}! {SIDE}, {ROUTE}!", 
		"{NAME}! GET ROUND ON THE {SIDE}! TAKE {MATE}!", "FLANK {SIDE}! {NAME}, {MATE}, GO {ROUTE}!"]}, 
	&"c_propose_solo": {"kind": Kind.SPEECH, "texts": [
		"{NAME}! WORK YOUR WAY {SIDE}!", "{NAME}, GO {SIDE}! {ROUTE}!", 
		"{NAME}! GET ROUND ON THE {SIDE}!", "{NAME}! {SIDE} FLANK, {ROUTE}!"]}, 
	&"c_propose_alone": {"kind": Kind.SPEECH, "texts": [
		"I'M GOING {SIDE}! COVER ME!", "COVER ME! I'M GOING ROUND THE {SIDE}!", 
		"KEEP HIM BUSY! I'M GOING {SIDE}!", "I'LL GO {SIDE}! {ROUTE}!"]}, 
	&"c_propose_self": {"kind": Kind.SPEECH, "texts": [
		"{NAME}, WITH ME! WE GO {SIDE}!", "I'M TAKING {NAME} {SIDE}! COVER US!", 
		"{NAME}! ON ME! {SIDE}, {ROUTE}!", "WE'RE GOING {SIDE}! {NAME}, WITH ME!"]}, 
	&"c_object_open": {"kind": Kind.SPEECH, "texts": [
		"{SIDE}? IT'S WIDE OPEN, {LEADER}!", "NOT {SIDE}! WE'LL GET CUT DOWN!", 
		"{SIDE} IS ALL OPEN GROUND!", "THERE'S NO COVER {SIDE}, {LEADER}!", 
		"{SIDE}?! HE CAN SEE ALL OF IT!", "WE'LL NEVER MAKE IT {SIDE}!"]}, 
	&"c_object_cover": {"kind": Kind.SPEECH, "texts": [
		"{ALT}'S GOT BETTER COVER!", "GO {ALT}! {ALT_ROUTE}!", "WHY NOT {ALT}? THERE'S COVER!", 
		"{ALT} IS SAFER, {LEADER}!", "{LEADER}, {ALT}! {ALT_ROUTE}!", "WHAT ABOUT {ALT}?!"]}, 
	&"c_object_near": {"kind": Kind.SPEECH, "texts": [
		"WE'RE ALREADY ON THE {ALT}!", "{ALT} IS QUICKER FROM HERE!", 
		"WE'RE CLOSER TO THE {ALT}, {LEADER}!", "{ALT}! WE'RE HALFWAY THERE!"]}, 
	&"c_object_both": {"kind": Kind.SPEECH, "texts": [
		"IT'S OPEN EITHER WAY, {LEADER}!", "WE'LL NEVER MAKE IT ACROSS!", 
		"THEY'LL SEE US COMING!", "WE'LL BE IN THE OPEN THE WHOLE WAY!", 
		"HE'S STILL FIRING, {LEADER}! NOT YET!"]}, 
	&"c_accept": {"kind": Kind.SPEECH, "texts": [
		"FINE. {ALT}! GO!", "ALL RIGHT, {ALT} THEN! MOVE!", "GOOD CALL. {ALT}! GO!", 
		"{ALT} IT IS! GO, GO!", "OKAY, OKAY. {ALT}! MOVE!"]}, 
	&"c_overrule": {"kind": Kind.SHOUT, "texts": [
		"NO! {SIDE}! NOW!", "DON'T ARGUE! GO {SIDE}!", "I SAID {SIDE}! MOVE!", 
		"NO TIME! {SIDE}!", "{SIDE}! WE'VE GOT YOU COVERED! GO!", "JUST GO! {SIDE}!"]}, 
	&"c_wait": {"kind": Kind.SPEECH, "texts": [
		"FINE. MORE FIRE FIRST!", "WAIT THEN! SUPPRESS HIM!", "HOLD UP! PIN HIM FIRST!", 
		"OKAY! NOBODY MOVES YET! KEEP FIRING!", "ALL RIGHT, WE WAIT! KEEP HIS HEAD DOWN!"]}, 
	&"c_sayagain": {"kind": Kind.SHOUT, "texts": [
		"SAY AGAIN?!", "WHAT?! WHICH WAY?!", "I CAN'T HEAR YOU!", "LEFT OR RIGHT?!", 
		"SAY AGAIN, {LEADER}?!", "WHAT?!"]}, 
	&"c_repeat": {"kind": Kind.SHOUT, "texts": [
		"{FINAL}! GO {FINAL}!", "I SAID {FINAL}! {FINAL}!", "{FINAL} SIDE! MOVE!", 
		"{FINAL}! {FINAL}! GO!"]}, 
	&"c_cut": {"kind": Kind.SHOUT, "texts": [
		"FORGET IT, MAN DOWN!", "HOLD THE FLANK! WE'VE GOT A CASUALTY!", 
		"STOP! NOBODY GOES! MAN DOWN!", "WAIT! WHO'S HIT?!"]}, 
	&"c_cut_lost": {"kind": Kind.SPEECH, "texts": [
		"HOLD IT. WHERE'D HE GO?", "WAIT. I'VE LOST HIM.", "NEVER MIND. HE'S GONE QUIET."]}, 

	&"c_ack": {"kind": Kind.SPEECH, "texts": [
		"MOVING!", "GOING {FINAL}!", "{MATE}, ON ME!", "COPY, MOVING!", "WE'RE GOING!", 
		"ON MY WAY!"]}, 
	&"c_grumble": {"kind": Kind.SPEECH, "texts": [
		"WHY IS IT ALWAYS US...", "HERE WE GO AGAIN...", 
		"YOU OWE ME FOR THIS.", "I KNEW HE'D PICK ME.", "ONE DAY I'LL GET TO STAY BEHIND..."]}, 
	&"base_cover": {"kind": Kind.SHOUT, "texts": [
		"COVERING FIRE!", "GO! WE'VE GOT YOU!", "SUPPRESSING! GO!", "KEEP HIS HEAD DOWN!", 
		"PUT EVERYTHING ON HIM!", "COVER THEM! FIRE!"]}, 
	&"order_flank": {"kind": Kind.SHOUT, "texts": [
		"YOU HEARD IT! {SIDE}! MOVE!", "FLANK {SIDE}! GO, GO!", "{NAME}, {MATE}! {SIDE}! NOW!", 
		"ORDERS ARE {SIDE}! MOVE!", "WE'RE GOING {SIDE}! {NAME}, LEAD!"]}, 

	&"team_go": {"kind": Kind.SHOUT, "texts": [
		"{TEAM}, MOVE UP!", "{TEAM}! GO! WE'VE GOT YOU!", "{TEAM}, NEXT COVER! GO!", 
		"{TEAM}, PUSH UP!", "{TEAM}, BOUND! GO!", "COVER {TEAM}! {TEAM}, MOVE!"]}, 
	&"team_moving": {"kind": Kind.SHOUT, "texts": [
		"{TEAM} MOVING!", "MOVING!", "ON ME! GO!", "MOVING UP!", "GOING!", "{TEAM}, ON ME!"]}, 
	&"team_set": {"kind": Kind.SHOUT, "texts": [
		"{TEAM} SET!", "SET!", "SET! YOUR GO!", "IN POSITION! MOVE UP!", "WE'RE SET!", 
		"{TEAM} SET! GO!"]}, 
	&"in_position": {"kind": Kind.SHOUT, "texts": [
		"IN POSITION!", "WE'RE ON HIS FLANK!", "SET! READY!", "WE'RE THERE!", 
		"GOT HIM FROM THE SIDE!", "READY WHEN YOU ARE!"]}, 
	&"assault": {"kind": Kind.SHOUT, "texts": [
		"GO! GO! GO!", "PUSH! PUSH!", "HIT THEM!", "SHIFT FIRE! GO!", "NOW! ASSAULT!", 
		"MOVE IN! MOVE IN!"]}, 
	&"assault_base": {"kind": Kind.SHOUT, "texts": [
		"SHIFTING FIRE!", "CHECK FIRE! FRIENDLIES MOVING!", "LIFTING FIRE!", 
		"WATCH YOUR FIRE! THEY'RE GOING IN!"]}, 


	&"cease": {"kind": Kind.SHOUT, "texts": ["CEASE FIRE!"]}, 
	&"regroup": {"kind": Kind.SHOUT, "texts": [
		"HOLD UP! REGROUP!", "CONSOLIDATE!", "EVERYONE OKAY?!", "SOUND OFF!", 
		"TAKE COVER! CATCH YOUR BREATH!", "STOP! REGROUP ON ME!"]}, 
	&"regroup_ok": {"kind": Kind.SPEECH, "texts": [
		"GOOD!", "I'M OKAY!", "STILL HERE!", "UP!", "ALL GOOD!", "FINE!"]}, 
	&"regroup_low": {"kind": Kind.SPEECH, "texts": [
		"LOW ON AMMO!", "TWO MAGS LEFT!", "I'M NEARLY OUT!", "NEED AMMO!"]}, 
	&"recover": {"kind": Kind.SHOUT, "texts": [
		"COVER HIM! GET {NAME} OUT!", "{NAME}'S DOWN! PULL HIM BACK!", 
		"SUPPRESS! WE'RE GETTING HIM!", "{NAME}'S HIT! COVER HIM!", "KEEP FIRING! GET {NAME}!"]}, 

	&"reload": {"kind": Kind.SHOUT, "texts": [
		"RELOADING!", "CHANGING MAG!", "COVER ME, RELOADING!", "MAG!", "I'M CHANGING!", 
		"RELOAD!"]}, 
	&"cover_reply": {"kind": Kind.SPEECH, "texts": [
		"COVERING!", "GOT YOU!", "GO!", "I'VE GOT IT!", "COVERING YOU!"]}, 
	&"moving": {"kind": Kind.SHOUT, "texts": [
		"MOVING!", "I'M UP!", "CHANGING POSITION!", "COVER ME!", "RELOCATING!", "GOING!"]}, 
	&"moving_reply": {"kind": Kind.SPEECH, "texts": [
		"COVERING!", "GO!", "MOVE!", "GOT YOU!", "GO, GO!"]}, 
	&"set": {"kind": Kind.SPEECH, "texts": [
		"SET!", "IN COVER!", "I'M SET!", "SET! GO!"]}, 
	&"kill": {"kind": Kind.SHOUT, "texts": [
		"GOT HIM!", "HE'S DOWN!", "ONE DOWN!", "TARGET DOWN!", "THAT'S ONE!", "HIT! HE'S DOWN!"]}, 
	&"kill_reply": {"kind": Kind.SPEECH, "texts": [
		"NICE!", "GOOD SHOT!", "ANY MORE?!", "KEEP YOUR EYES OPEN!", "GOOD. NEXT!"]}, 
	&"pinned_reply": {"kind": Kind.SHOUT, "texts": [
		"STAY DOWN, {NAME}! WAIT FOR IT!", "HANG ON, {NAME}!", "KEEP YOUR HEAD DOWN!", 
		"WE'LL GET YOU OUT OF THERE!", "DON'T MOVE, {NAME}!"]}, 
	&"lost": {"kind": Kind.SPEECH, "texts": [
		"WHERE'D HE GO?!", "I LOST HIM!", "ANYONE SEE HIM?!", "HE'S GONE QUIET...", 
		"WHERE ARE THEY?!", "CAN'T SEE A THING!"]}, 
	&"lost_reply": {"kind": Kind.SPEECH, "texts": [
		"NO!", "NOTHING!", "LAST SEEN {DIR}!", "WATCH THAT {PLACE_SHORT}!", "STAY SHARP!", 
		"HE'S STILL THERE. I KNOW IT.", "EYES OPEN!", "LAST I SAW, {PLACE}!"]}, 
	&"who": {"kind": Kind.SHOUT, "texts": [
		"WHO'S SHOOTING?!", "WHERE'S THAT COMING FROM?!", "IS THAT US?!", "SNIPER?!", 
		"WHERE ARE THEY?!"]}, 
	&"who_reply": {"kind": Kind.SHOUT, "texts": [
		"I DON'T KNOW! GET DOWN!", "THAT'S THEM! STAY DOWN!", "NOT US! TAKE COVER!", 
		"FIND HIM!", "SOMEWHERE {DIR}!"]}, 


	&"sniper": {"kind": Kind.SHOUT, "texts": [
		"SNIPER!", "SNIPER! GET DOWN!", "SNIPER, {DIR}!", "SNIPER! {DIR}! GET DOWN!"]}, 
	&"sniper_reply": {"kind": Kind.SHOUT, "texts": [
		"STAY DOWN!", "GET BEHIND SOMETHING!", "KEEP YOUR HEADS DOWN!", "NOBODY MOVE!", 
		"HE'S {DIR}! STAY LOW!"]}, 
	&"urge_push": {"kind": Kind.SPEECH, "texts": [
		"WE CAN'T JUST SIT HERE!", "LET'S GO GET HIM!", "WE SHOULD PUSH, {LEADER}!", 
		"HE'S RELOADING! GO NOW!", "WHAT ARE WE WAITING FOR?!"]}, 
	&"urge_hold": {"kind": Kind.SPEECH, "texts": [
		"WAIT! NOT YET!", "PATIENCE! HOLD!", "NOBODY MOVES!", "STAY PUT!", 
		"HOLD YOUR POSITION!", "WHEN I SAY SO!"]}, 
	&"urge_hold_order": {"kind": Kind.SPEECH, "texts": [
		"WE HOLD! THOSE ARE THE ORDERS!", "ORDERS ARE TO HOLD!", "NOBODY MOVES! WE HOLD HERE!"]}, 
	&"urge_back": {"kind": Kind.SHOUT, "texts": [
		"WE SHOULD PULL BACK!", "THIS IS TOO HOT!", "WE CAN'T STAY HERE!", 
		"THEY'VE GOT US ZEROED!", "WE NEED TO GET OUT OF HERE!"]}, 
	&"buddy_dead": {"kind": Kind.SHOUT, "texts": [
		"{NAME}! NO!", "THEY GOT {NAME}!", "{NAME}'S GONE!", "NO, NO, NO... {NAME}!", 
		"{NAME}!", "WE LOST {NAME}!"]}, 
	&"clear": {"kind": Kind.SPEECH, "texts": [
		"CLEAR... I THINK.", "IS THAT ALL OF THEM?", "STAY SHARP. THEY MIGHT BE BACK.", 
		"EYES OPEN! NOBODY RELAX!", "I THINK WE GOT THEM."]}, 
	&"clear_reply": {"kind": Kind.SPEECH, "texts": [
		"CLEAR HERE!", "NOTHING THIS SIDE.", "I'VE GOT NOTHING.", "CLEAR!", 
		"CAN'T SEE ANY MORE."]}, 
	&"dive_nade": {"kind": Kind.SHOUT, "texts": [
		"GRENADE!", "GRENADE! GET DOWN!", "NADE! MOVE!", "GRENADE! GRENADE!"]}, 
	&"dive_drone": {"kind": Kind.SHOUT, "texts": [
		"DRONE!", "DRONE! GET DOWN!", "DRONE OVERHEAD!", "INCOMING DRONE!"]}, 
	&"urge_back_reply": {"kind": Kind.SHOUT, "texts": [
		"NOBODY RUNS!", "HOLD YOUR GROUND!", "STEADY! STEADY!", "EASY! KEEP FIRING!", 
		"WE STAY! SHOOT BACK!"]}, 




	&"cmd_stage": {"kind": Kind.SPEECH, "texts": [
		"FORM UP HERE. WE GO TOGETHER.", "WAIT FOR THE OTHERS. NOBODY GOES ALONE.", 
		"GATHER ON ME. WE MOVE WHEN WE'RE ALL HERE.", "HOLD HERE FOR THE REST OF THE PLATOON.", 
		"STAGING HERE. CHECK YOUR AMMO.", "GET IN COVER AND WAIT FOR THE WORD."]}, 
	&"cmd_go": {"kind": Kind.SHOUT, "texts": [
		"THAT'S EVERYONE. MOVE OUT!", "ALL TOGETHER NOW, GO!", "WE'RE GOING IN! STAY CLOSE!", 
		"ON MY MARK... GO!", "PLATOON, ADVANCE!", "MOVE! KEEP YOUR SPACING!"]}, 
	&"cmd_abort": {"kind": Kind.SHOUT, "texts": [
		"TOO MANY OF THEM! FALL BACK!", "CALL IT OFF! BACK TO THE RALLY POINT!", 
		"PULL BACK! WE'LL COME AGAIN!", "BREAK CONTACT! FALL BACK!", "WE CAN'T HOLD THIS! BACK!"]}, 
	&"cmd_armour": {"kind": Kind.SHOUT, "texts": [
		"ARMOUR SPOTTED! GET THE ROCKETS UP!", "TANKS! WE NEED ANTI-TANK HERE!", 
		"ENEMY ARMOUR! CALL IT IN!", "VEHICLES! GET THE RPGS FORWARD!"]}, 
	&"cmd_counter": {"kind": Kind.SHOUT, "texts": [
		"THEY'RE BREAKING! AFTER THEM!", "THEIR ATTACK FAILED! PUSH NOW!", 
		"HIT THEM WHILE THEY'RE DOWN!", "NOW! COUNTER-ATTACK!"]}, 
	&"cmd_probe": {"kind": Kind.SPEECH, "texts": [
		"GO AND HAVE A LOOK. DON'T GET STUCK IN.", "FIND OUT WHAT'S THERE AND COME BACK.", 
		"RECON ONLY. EYES ON AND BACK.", "TAKE A LOOK. REPORT WHAT YOU SEE."]}, 
	&"cmd_point": {"kind": Kind.SHOUT, "texts": [
		"TAKE THAT FLAG!", "GET ON THE POINT!", "SECURE THE FLAG!", 
		"THAT POINT IS OURS. TAKE IT!"]}, 



	&"sq_lead": {"kind": Kind.SHOUT, "texts": [
		"I'VE GOT THE SQUAD! ON ME!", "I'M IN CHARGE NOW! ON ME!", "LISTEN UP! I'M LEADING!", 
		"SQUAD, ON ME!", "YOU'RE WITH ME NOW!", "I'VE GOT IT! FORM ON ME!"]}, 
	&"sq_spread": {"kind": Kind.SPEECH, "texts": [
		"SPREAD OUT!", "WEDGE! KEEP YOUR SPACING!", "OPEN UP! WATCH YOUR SIDES!", 
		"SPREAD IT OUT, WE'RE IN THE OPEN!", "FIVE METRES! SPREAD OUT!"]}, 
	&"sq_file": {"kind": Kind.SPEECH, "texts": [
		"SINGLE FILE!", "TIGHTEN UP! ON MY TRACK!", "FILE ON ME! WATCH THE WINDOWS!", 
		"CLOSE IT UP! STAY ON MY LINE!", "ONE BEHIND THE OTHER!"]}, 
	&"sq_firm": {"kind": Kind.SPEECH, "texts": [
		"HOLD HERE! TAKE A KNEE!", "SET! WATCH YOUR SECTORS!", "THIS IS IT. GET DOWN!", 
		"HALT! ALL ROUND, EYES OUT!", "WE HOLD HERE!", "FIND COVER, WATCH YOUR ARCS!"]}, 
	&"sq_mount": {"kind": Kind.SHOUT, "texts": [
		"MOUNT UP!", "EVERYONE IN!", "GET ON THE VEHICLE! MOVE!", "LOAD UP! WE'RE RIDING!"]}, 
	&"sq_dismount": {"kind": Kind.SHOUT, "texts": [
		"DISMOUNT! DISMOUNT!", "EVERYONE OUT!", "OUT! GET IN COVER!", "DEBUS! SPREAD OUT!"]}, 
	&"sq_cheer": {"kind": Kind.SPEECH, "texts": [
		"NICE SHOT!", "GOT HIM!", "GOOD WORK!", "THAT'S HOW IT'S DONE!", "NICE ONE!", 
		"WE GOT THEM!", "CLEAR! GOOD JOB!"]}, 
	&"sq_cheer_ack": {"kind": Kind.SPEECH, "texts": [
		"HA! YEAH!", "TOLD YOU!", "TEAMWORK!", "EASY!", "LET'S KEEP IT UP!"]}, 



	&"handup": {"kind": Kind.SPEECH, "texts": [
		"YOU GOOD?", "{NAME}! YOU GOOD?", "YOU OK?", "YOU GOOD? COME ON!", 
		"CAN YOU STAND?", "UP YOU GET!", "TALK TO ME! YOU GOOD?"]}, 
	&"handup_ack": {"kind": Kind.SPEECH, "texts": [
		"I'M GOOD.", "YEAH... I'M GOOD.", "I'M OK. I'M OK.", "MY EARS...", 
		"GOOD. THANKS.", "WHAT HIT US?", "STILL HERE."]}, 






	&"rope_call": {"kind": Kind.SHOUT, "texts": [
		"NOBODY GO OUT THERE! I'VE GOT A ROPE!", "STAY BACK! ROPE!", "DON'T GO OUT! GET A ROPE!", 
		"HOLD ON, {NAME}! ROPE COMING!", "STAY DOWN, {NAME}! I'LL PULL YOU IN!", 
		"NO MORE RUNNERS! ROPE!"]}, 
	&"rope_throw": {"kind": Kind.SHOUT, "texts": [
		"ROPE! GRAB IT!", "{NAME}! GRAB THE ROPE!", "CATCH!", "ROPE COMING!", 
		"GRAB THE ROPE!", "{NAME}! HOLD ON TO IT!"]}, 
	&"rope_again": {"kind": Kind.SHOUT, "texts": [
		"SHORT! AGAIN!", "MISSED! ONE MORE!", "TOO SHORT! HOLD ON!", "AGAIN! GET READY!", 
		"COMING AGAIN!"]}, 
	&"rope_pull": {"kind": Kind.SHOUT, "texts": [
		"HE'S GOT IT! PULL!", "PULL!", "HOLD ON, {NAME}!", "DON'T LET GO!", 
		"PULLING! HANG ON!", "GOT HIM! PULL!"]}, 
	&"rope_cover": {"kind": Kind.SHOUT, "texts": [
		"COVERING! GET HIM IN!", "I'VE GOT YOU COVERED! PULL!", "SUPPRESSING!", 
		"KEEP PULLING! I'VE GOT THEM!", "COVERING FIRE!", "KEEP THEIR HEADS DOWN!"]}, 
	&"rope_join": {"kind": Kind.SPEECH, "texts": [
		"I'VE GOT THE ROPE!", "ON THE ROPE!", "I'M ON IT!", "PULLING WITH YOU!", 
		"TOGETHER! PULL!", "GIVE ME SOME ROPE!"]}, 
	&"rope_heave": {"kind": Kind.SHOUT, "texts": [
		"HEAVE!", "PULL!", "AND PULL!", "TOGETHER!", "NEARLY THERE!", "KEEP PULLING!", 
		"COME ON!", "HOLD ON!"]}, 
	&"rope_in": {"kind": Kind.SHOUT, "texts": [
		"HE'S IN!", "GOT HIM!", "WE'VE GOT HIM!", "HE'S IN! STAY DOWN!", 
		"I'VE GOT YOU. STAY WITH ME.", "HE'S SAFE!"]}, 
}


const ROPE_PRIO: = {
	&"rope_call": P.ALARM, &"rope_throw": P.ALARM, &"rope_again": P.ALARM, 
	&"rope_pull": P.ORDER, &"rope_cover": P.ORDER, &"rope_in": P.ORDER, 
	&"rope_join": P.CHAT, &"rope_heave": P.CHAT, 
}

var game: Node = null

var _live: = {}

var _queue: Array = []

var _sq: = {}

var _men: = {}

var _deals: = {}

var _names: = {}


var _name_team: = {}


var _hits: Array = []
var _hooked: = {}



var _events: Array = []

var said: = 0
var heard: = 0
var councils_voiced: = 0
var by_line: = {}

var _last_text: = ""

var test_clock: = - INF
var _last_think: = - INF





func assault_line(who, bank: StringName, fill: = {}, after: = 0.0) -> bool:
	if who == null or not is_instance_valid(who) or not _watched(int(who.team)):
		return false
	var key: = _squad_key(who)
	if not _rested(key, bank, _now()):
		return false
	return _say(who, bank, fill, after, P.ORDER) >= 0.0






func drill_line(who, bank: StringName, after: = 0.0) -> bool:
	if who == null or not is_instance_valid(who) or not _watched(int(who.team)):
		return false
	var key: = _squad_key(who)
	if not _rested(key, bank, _now()):
		return false
	return _say(who, bank, {}, after, P.ORDER) >= 0.0






func cease_line(who) -> bool:

	if not SHOUTS.enabled or Net.puppet():
		return false
	if who == null or not is_instance_valid(who) or not _watched(int(who.team)):
		return false
	if not _rested(_squad_key(who), &"cease", _now()):
		return false

	return _say(who, &"cease", {}, 0.0, P.ALARM) >= 0.0





func hand_up_line(who, bank: StringName, about) -> bool:
	if who == null or not is_instance_valid(who) or not _watched(int(who.team)):
		return false
	if not _rested(_squad_key(who), bank, _now()):
		return false
	var fill: = {"NAME": name_of(about)} if about != null and is_instance_valid(about) else {}
	return _say(who, bank, fill, 0.0, P.ALARM if bank == &"handup" else P.CHAT) >= 0.0






func rope_line(who, bank: StringName, about = null, after: = 0.0) -> bool:
	if who == null or not is_instance_valid(who) or not _watched(int(who.team)):
		return false
	if not _rested(_squad_key(who), bank, _now()):
		return false
	var fill: = {"NAME": name_of(about)} if about != null and is_instance_valid(about) else {}
	return _say(who, bank, fill, after, ROPE_PRIO.get(bank, P.CHAT)) >= 0.0





func pen_line(who, bank: StringName) -> bool:
	if who == null or not is_instance_valid(who) or not _watched(int(who.team)):
		return false
	var key: = _squad_key(who)
	if not _rested(key, bank, _now()):
		return false

	if _say(who, bank, {}, 0.0, P.ORDER) >= 0.0:
		return true


	(_mem_of(key)["rests"] as Dictionary).erase(bank)
	return false





func commander(sq, bank: StringName) -> bool:
	if sq == null or not is_instance_valid(sq):
		return false

	var lb = sq.get("leader")
	var who = lb.body if lb != null and is_instance_valid(lb) else null
	if who == null or not is_instance_valid(who) or who.dead or who.downed:
		var men: Array = sq.alive()
		if men.is_empty():
			return false
		who = men[0].body
	return _say(who, bank, {}, 0.0, P.ORDER) >= 0.0


func _init(in_game: Node) -> void :
	game = in_game



func clear() -> void :
	_live.clear()
	_queue.clear()
	_sq.clear()
	_men.clear()
	_deals.clear()
	_names.clear()
	_name_team.clear()
	_hits.clear()
	_hooked.clear()
	_events.clear()
	SQUAD_SIGNS.clear()
	_last_think = - INF


func _now() -> float:
	if test_clock > - INF:
		return test_clock
	return float(SimClock.ms()) * 0.001





func saying(s: Soldier) -> Dictionary:
	if s == null or not is_instance_valid(s):
		return {}
	var u: Dictionary = _live.get(s.get_instance_id(), {})
	if u.is_empty():
		return u
	var now: = _now()
	if now < float(u["since"]) or now >= float(u["until"]):
		return {}
	return u



func line() -> String:
	var top: Array = []
	for k in by_line:
		top.append([int(by_line[k]), String(k)])
	top.sort_custom( func(a, b): return a[0] > b[0])
	var parts: Array = []
	for i in mini(top.size(), 8):
		parts.append("%s %d" % [top[i][1], top[i][0]])
	return "[squadtalk] said=%d heard=%d councils=%d queue=%d top={%s}" % [
		said, heard, councils_voiced, _queue.size(), ", ".join(parts)]







func tick(_delta: float) -> bool:
	if game == null:
		return false
	var now: = _now()
	if now - _last_think < THINK_EVERY:
		return false
	_last_think = now
	var did: = false
	if enabled and not Net.puppet():
		while not _events.is_empty():
			var ev: Array = _events.pop_front()
			(ev[0] as Callable).callv(ev[1])
			did = true
		if _poll(now):
			did = true
	if _pump(now):
		did = true
	SQUAD_SIGNS.tick()
	_expire(now)
	return did


func _pump(now: float) -> bool:
	var did: = false
	while not _queue.is_empty() and float(_queue[0]["at"]) <= now:
		var u: Dictionary = _queue.pop_front()
		var who = u["who"]
		if who == null or not is_instance_valid(who) or who.dead or who.downed\
		or who.surrendered or who.retired:
			continue
		_put(who, String(u["text"]), int(u["kind"]), now, now + float(u["dur"]))
		_out(who, String(u["text"]), int(u["kind"]), float(u["dur"]), u.get("bank", &""))
		_voice(who, u.get("bank", &""), String(u["text"]))
		SQUAD_SIGNS.spoken(self, who, u.get("bank", &""))
		did = true
	return did


func _put(who: Soldier, text: String, kind: int, since: float, until: float) -> void :
	_live[who.get_instance_id()] = {"who": who, "text": text, "kind": kind, 
		"since": since, "until": until}
	said += 1


func _expire(now: float) -> void :
	if _live.is_empty():
		return
	for id in _live.keys():
		var u: Dictionary = _live[id]
		var w = u["who"]
		if now > float(u["until"]) + 0.5 or w == null or not is_instance_valid(w):
			_live.erase(id)





func _out(who: Soldier, text: String, kind: int, dur: float, bank: StringName = &"") -> void :
	if not Net.tells():
		return
	var ng = game.get("net_game")
	if ng == null or not is_instance_valid(ng) or ng.command == null:
		return
	ng.command.talk_out(who, text, kind, dur, bank)





func _voice(who, bank: StringName, text: String) -> void :
	var in_air: = false
	var sh = game.get("shouts") if game != null else null
	if sh != null and bank != &"":
		in_air = bool(sh.talk(who, bank, text))
	var r = game.get("radio") if game != null else null
	if r != null and bank != &"":
		r.talk(who, bank, text, in_air)



func receive(who, text: String, kind: int, dur: float, bank: StringName = &"") -> void :
	if who == null or not is_instance_valid(who) or not (who is Soldier):
		return
	var now: = _now()
	_live[who.get_instance_id()] = {"who": who, "text": text, "kind": kind, 
		"since": now, "until": now + dur}
	heard += 1
	_voice(who, bank, text)










func _say(who, bank: StringName, fill: = {}, after: = 0.0, prio: = P.CHAT, 
		max_dur: = 0.0) -> float:
	if who == null or not is_instance_valid(who) or who.dead or who.downed\
	or who.surrendered or who.retired:
		return -1.0
	var line: Dictionary = BANK.get(bank, {})
	if line.is_empty():
		return -1.0
	var now: = _now()
	var want: = now + after
	var at: = want
	var m: = _mem_of(_squad_key(who))
	if prio != P.ALARM:
		at = maxf(at, float(m["floor"]))
	if at - want > float(WAIT_MAX[prio]):
		return -1.0
	var text: = _fill(_deal(who, bank), fill, who)
	_last_text = text
	var dur: = clampf(DUR_BASE + DUR_PER_CHAR * float(text.length()), DUR_MIN, DUR_MAX)
	if max_dur > 0.0:
		dur = minf(dur, maxf(max_dur - 0.1, 1.2))
	m["floor"] = maxf(float(m["floor"]), at + dur * (0.7 if prio == P.ALARM else 1.0))
	var u: = {"at": at, "who": who, "text": text, "kind": int(line["kind"]), "dur": dur, 
		"bank": bank}
	var i: = _queue.size()
	while i > 0 and float(_queue[i - 1]["at"]) > at:
		i -= 1
	_queue.insert(i, u)
	by_line[bank] = int(by_line.get(bank, 0)) + 1
	return at + dur









const SHOUT_TEXTS: = {&"who": ["TAKING FIRE!", "TAKING FIRE! WHERE'S IT COMING FROM?!"], 
	&"c_ack": ["FLANKING {FINAL}!"], &"moving_reply": ["GO, I'VE GOT YOU!"]}

const SHOUTS: = preload("res://scripts/fx/battle_shouts.gd")


func _deal(who: Soldier, bank: StringName) -> String:
	var texts: Array = BANK[bank]["texts"]
	if SHOUTS.enabled and SHOUT_TEXTS.has(bank):
		texts = texts + (SHOUT_TEXTS[bank] as Array)
	var n: = texts.size()
	if n == 1:
		return String(texts[0])
	var seed: = Interrogation.seed_of(game, who)
	var key: = "%d|%s" % [seed, bank]
	var d: Array = _deals.get(key, [0, -1])
	var k: = Interrogation.mix(seed, hash(bank), int(d[0])) % n
	if k == int(d[1]):
		k = (k + 1 + Interrogation.mix(seed, int(d[0]), 11) % (n - 1)) % n
	_deals[key] = [int(d[0]) + 1, k]
	return String(texts[k])


func _fill(text: String, fill: Dictionary, who: Soldier) -> String:
	if not text.contains("{"):
		return text
	var out: = text
	if out.contains("{LEADER}"):
		out = out.replace("{LEADER}", _leader_word(who))
	for k in fill:
		out = out.replace("{%s}" % k, String(fill[k]))


	if out.contains("{"):
		out = _UNFILLED.sub(out, "", true).strip_edges()
		while out.contains("  "):
			out = out.replace("  ", " ")
		out = out.replace(" !", "!").replace(" ?", "?").replace(",!", "!").lstrip(", ")
	return out


static var _UNFILLED: = RegEx.create_from_string("[ ,]*\\{[A-Z_]+\\}")




static func roll(a: int, b: int, salt: int) -> float:
	return float(Interrogation.mix(a, b, salt) % 10007) / 10007.0






func name_of(s) -> String:
	if s == null or not is_instance_valid(s):
		return ""


	if s is Soldier and (s as Soldier).record != null:
		return (s as Soldier).record.call_name()
	var id: int = s.get_instance_id()
	if _names.has(id):
		return _names[id]
	var bank: Array = NAMES[clampi(_faction_of(s), 0, NAMES.size() - 1)]
	var seed: = Interrogation.seed_of(game, s)
	var k: = Interrogation.mix(seed, 911, 5) % bank.size()
	var taken: = {}
	var team: int = int(s.team)
	for other in _names:
		if int(_name_team.get(other, -1)) == team:
			taken[_names[other]] = true
	for i in bank.size():
		var cand: String = bank[(k + i) % bank.size()]
		if not taken.has(cand):
			k = (k + i) % bank.size()
			break
	_names[id] = bank[k]
	_name_team[id] = team
	return bank[k]


func _faction_of(s) -> int:
	if game != null and game.has_method("faction_of"):
		return int(game.faction_of(int(s.team)))
	return Faction.of(Faction.DEFAULT, int(s.team))


func _leader_word(who: Soldier) -> String:


	var lead = null
	if who != null and who.brain != null and who.brain.squad != null\
	and who.brain.squad.leader != null and is_instance_valid(who.brain.squad.leader):
		lead = who.brain.squad.leader.body
	if lead != null and is_instance_valid(lead) and lead.record != null and lead != who:
		var g: int = lead.record.grade
		if g <= 1:
			return lead.record.call_name()
		if g == 2 and lead.record.faction == Faction.Kind.BLUE:
			return "CORPORAL"
	var words: Array = LEADER_WORD[clampi(_faction_of(who), 0, LEADER_WORD.size() - 1)]
	return String(words[Interrogation.mix(Interrogation.seed_of(game, who), 3, 1) % words.size()])






static func side_word(side: float) -> String:
	return "RIGHT" if side > 0.0 else "LEFT"




static func bearing_words(fwd: Vector3, from: Vector3, at: Vector3) -> Array:
	var to: = at - from
	to.y = 0.0
	var f: = Vector3(fwd.x, 0.0, fwd.z)
	if to.length_squared() < 0.01 or f.length_squared() < 0.0001:
		return ["FRONT", "TWELVE"]

	var ang: = rad_to_deg(f.normalized().signed_angle_to(to.normalized(), Vector3.UP))
	var a: = absf(ang)
	var lr: = "LEFT" if ang > 0.0 else "RIGHT"
	var dir: = "FRONT"
	if a > 150.0:
		dir = "REAR"
	elif a > 110.0:
		dir = "REAR " + lr
	elif a > 65.0:
		dir = lr
	elif a > 22.0:
		dir = "FRONT " + lr
	var hour: = int(round( - ang / 30.0))
	hour = ((hour % 12) + 12) % 12
	return [dir, HOURS[hour]]



func place_words(p: Vector3) -> String:
	var a = game.get("arena")



	if SHOUTS.enabled and SoldierBrain.ROOF_REACH.block_under(game, p) != null:
		return "ON THE ROOF"
	if a != null and is_instance_valid(a) and a.has_method("building_at"):
		if a.building_at(p, 0.4) != null:
			return "UPSTAIRS" if p.y > SoldierBrain.UPSTAIRS_Y else "IN THE HOUSE"
	var tr = game.get("trench")
	if tr != null and is_instance_valid(tr) and tr.contains_point(p):
		return "IN THE TRENCH"
	for v in game.get("vehicles") if game.get("vehicles") != null else []:
		if v != null and is_instance_valid(v) and v.global_position.distance_to(p) < 6.0:
			return "BY THE WRECK" if v.dead else "BY THE TRUCK" if v.is_logistics()\
			else "BY THE VEHICLE"
	var cv = game.get("cover")
	if cv != null and is_instance_valid(cv):
		var high: = false
		var low: = false
		for q in cv.near(p, 2.6):
			if q.position.distance_to(p) > 2.6:
				continue
			if q.window:
				return "IN THE WINDOW"
			if q.kind == CoverPoint.Kind.HIGH:
				high = true
			elif q.kind == CoverPoint.Kind.LOW:
				low = true
		if high:
			return "BY THE CORNER"
		if low:
			return "BEHIND THE WALL"
	var gr = a.get("growth") if SHOUTS.enabled and a != null and is_instance_valid(a) else null
	if gr != null and is_instance_valid(gr) and gr.has_method("trees_near")\
	and gr.trees_near(p, TREE_LINE_M).size() >= 2:
		return "IN THE TREE LINE"
	return "IN THE OPEN"



const TREE_LINE_M: = 6.0



static func place_short(place: String) -> String:
	match place:
		"UPSTAIRS", "IN THE WINDOW": return "WINDOW"
		"IN THE HOUSE": return "DOOR"
		"IN THE TRENCH": return "TRENCH"
		"BY THE CORNER": return "CORNER"
		"BEHIND THE WALL": return "WALL"
		"ON THE ROOF": return "ROOF"
		"IN THE TREE LINE": return "TREE LINE"
	return "CORNER"



func route_words(stage: Vector3, cover_n: int, expo: float) -> String:
	var a = game.get("arena")
	if a != null and is_instance_valid(a) and a.has_method("building_at"):
		for off in [Vector3.ZERO, Vector3(6, 0, 0), Vector3(-6, 0, 0), Vector3(0, 0, 6), 
				Vector3(0, 0, -6)]:
			if a.building_at(stage + off, 1.0) != null:
				return "ROUND THE HOUSES"
	var tr = game.get("trench")
	if tr != null and is_instance_valid(tr) and tr.contains_point(stage):
		return "DOWN THE TRENCH"
	if expo > 3.0 and cover_n < 5:
		return "ACROSS THE OPEN"
	if cover_n >= 8:
		return "USE THE WALLS"
	return "STAY LOW"




func _squad_key(who) -> int:
	var br = who.get("brain")
	if br != null and is_instance_valid(br) and br.squad != null and is_instance_valid(br.squad):
		return br.squad.get_instance_id()
	return 0


func _mem_of(key: int) -> Dictionary:
	var m: Dictionary = _sq.get(key, {})
	if m.is_empty():
		m = {"floor": - INF, "rests": {}, "vis_at": - INF, "had_vis": false, 
			"contact_at": - INF, "fix_at": - INF, "plan": -1, "last_pos": Vector3.INF}
		_sq[key] = m
	return m



func _rested(key: int, kind: StringName, now: float) -> bool:
	var m: = _mem_of(key)
	var rests: Dictionary = m["rests"]
	if now < float(rests.get(kind, - INF)):
		return false
	rests[kind] = now + float(REST.get(kind, 5.0))
	return true



func _watched(team: int) -> bool:
	if not enabled or game == null:
		return false


	var here: bool = game.get("command") != null
	if here and team == int(game.get("player_team")):
		return true
	var cfg = game.get("cfg")
	if here and cfg != null and bool(cfg.get("spectator")):
		return true
	if Net.is_host() and Net.session != null:
		var ng = game.get("net_game")
		if ng != null and is_instance_valid(ng) and ng.command != null:

			return team == ng.command.talk_team() or (Net.session.has_live_clients()
				and ng.command._joiner_teams().has(team))
	return false


func _alive(b) -> bool:
	return b != null and is_instance_valid(b) and b.body != null\
	and is_instance_valid(b.body) and not b.body.dead and not b.body.downed\
	and not b.body.surrendered


func _leader_of(sq):
	if sq == null or not is_instance_valid(sq):
		return null
	return sq.leader if _alive(sq.leader) else null




func _someone(sq, near: Vector3, not_him = null, salt: = 0):
	if sq == null or not is_instance_valid(sq):
		return null
	var best = null
	var best_k: = - INF
	var n: = 0
	for m in sq.members:
		if not _alive(m) or m == not_him or (not_him != null and m.body == not_him):
			continue
		var d: float = m.body.global_position.distance_to(near)
		if d > EARSHOT:
			continue
		n += 1
		var k: = - d * 0.05 + roll(m.body.get_instance_id(), said, salt) * 1.2
		if m.state == SoldierBrain.State.IN_COVER or m.state == SoldierBrain.State.PEEK:
			k += 0.8
		if k > best_k:
			best_k = k
			best = m
	return best






func contact(sq, spotter, enemy, pos: Vector3) -> void :


	if _watched(int(sq.team)):
		_events.append([_contact, [sq, spotter, enemy, pos, not sq.in_contact()]])


func _contact(sq, spotter, _enemy, pos: Vector3, fresh: bool) -> void :
	if not is_instance_valid(sq) or not _alive(spotter):
		return
	var key: int = sq.get_instance_id()
	var m: = _mem_of(key)
	var now: = _now()


	var from: Vector3 = spotter.body.global_position
	var bw: = bearing_words(sq._advance_bearing(), sq.centre(), pos)
	var place: = place_words(pos)
	var range_m: float = from.distance_to(pos)
	var fill: = {"DIR": bw[0], "CLOCK": bw[1], "PLACE": place, 
		"RANGE": str(maxi(5, int(round(range_m / 5.0)) * 5))}
	if not fresh:

		var lp: Vector3 = m["last_pos"]
		if lp == Vector3.INF or lp.distance_to(pos) < 12.0 or not _rested(key, &"more", now):
			return
		m["last_pos"] = pos
		_say(spotter.body, &"contact_more", fill, 0.0, P.ALARM)
		return
	if not _rested(key, &"contact", now):
		return
	m["contact_at"] = now
	m["last_pos"] = pos
	m["had_vis"] = false
	var end: = _say(spotter.body, &"contact_close" if range_m < CLOSE_CALL else &"contact", 
		fill, 0.0, P.ALARM)
	if end < 0.0:
		return
	var boss = _leader_of(sq)
	if boss == null or boss == spotter:
		boss = _someone(sq, from, spotter, 1)
	if boss == null:
		return
	var ack_at: = end - _now() + REPLY_GAP
	var ack_end: = _say(boss.body, &"contact_ack", {}, ack_at, P.ORDER)

	if ack_end > 0.0 and _last_text.begins_with("WHERE"):
		_say(spotter.body, &"contact_where", fill, ack_end - _now() + REPLY_GAP, P.ORDER)



func plan(sq, was: int, now_plan: int) -> void :
	if _watched(int(sq.team)):
		_events.append([_plan, [sq, was, now_plan]])


func _plan(sq, was: int, now_plan: int) -> void :
	if not is_instance_valid(sq):
		return
	var key: int = sq.get_instance_id()
	var m: = _mem_of(key)
	var now: = _now()
	m["plan"] = now_plan



	var ap = sq.get("assault")
	if now_plan != Squad.Plan.RECOVER and ap != null and ap.speaks():
		return
	var boss = _leader_of(sq)
	match now_plan:
		Squad.Plan.FIX:
			m["fix_at"] = now
			if boss == null:
				return

			if was == Squad.Plan.FLANK and now - float(sq._bound_end_t) < 2.0:
				_bound_set(sq)
				return
			if was == Squad.Plan.ASSAULT:
				if not _rested(key, &"regroup", now):
					return
				var e: = _say(boss.body, &"regroup", {}, 0.2, P.ORDER)
				if e > 0.0:
					_answer_regroup(sq, boss, e)
				return
			if not sq.in_contact() or not _rested(key, &"fix", now):
				return
			var place: = "POSITION"
			if sq.focus != null and is_instance_valid(sq.focus):
				place = place_short(place_words(sq.focus.global_position))
			var e2: = _say(boss.body, &"fix", {"PLACE": place}, 0.4, P.ORDER)
			if e2 > 0.0:
				var who = _someone(sq, boss.body.global_position, boss, 2)
				if who != null:
					_say(who.body, &"fix_ack", {}, e2 - now + REPLY_GAP, P.CHAT)
		Squad.Plan.FLANK:
			if sq.bounding:
				_bound_going(sq, boss)
			else:
				_flank_going(sq, boss)
		Squad.Plan.ASSAULT:
			var lead = _element_lead(sq)
			var t: = 0.0
			if lead != null and lead != boss:
				var e3: = _say(lead.body, &"in_position", {}, 0.0, P.ORDER)
				if e3 > 0.0:
					t = e3 - now + REPLY_GAP
			if boss != null:
				var e4: = _say(boss.body, &"assault", {}, t, P.ORDER)
				var base = _base_man(sq, boss)
				if base != null and e4 > 0.0:
					_say(base.body, &"assault_base", {}, e4 - now + REPLY_GAP, P.CHAT)
		Squad.Plan.RECOVER:
			if boss == null:
				return
			var cas = sq._first_casualty()
			if cas == null:
				return
			_say(boss.body, &"recover", {"NAME": name_of(cas.body)}, 0.6, P.ORDER)


func _answer_regroup(sq, boss, after_end: float) -> void :
	var now: = _now()
	var t: = after_end - now + REPLY_GAP
	var n: = 0
	for mb in sq.members:
		if n >= 2 or not _alive(mb) or mb == boss:
			continue
		if mb.body.global_position.distance_to(boss.body.global_position) > EARSHOT:
			continue
		var low: bool = mb.husbanding() if mb.has_method("husbanding") else false
		var e: = _say(mb.body, &"regroup_low" if low else &"regroup_ok", {}, t, P.CHAT)
		if e > 0.0:
			t = e - now + REPLY_GAP * 0.5
			n += 1





func _flank_going(sq, boss) -> void :
	var now: = _now()
	var lead = _element_lead(sq)
	if lead == null:
		return
	var mate = _element_mate(sq, lead)
	var fill: = {"FINAL": side_word(sq.flank_side), "SIDE": side_word(sq.flank_side), 
		"NAME": name_of(lead.body)}
	if mate != null:
		fill["MATE"] = name_of(mate.body)
	var t: = 0.0
	if sq.cmd != Squad.Cmd.NONE and boss != null and boss != lead:
		var e0: = _say(boss.body, &"order_flank", fill, 0.0, P.ORDER)
		if e0 > 0.0:
			t = e0 - now + REPLY_GAP
	var e: = _say(lead.body, &"c_ack", fill, t, P.ORDER)
	if e > 0.0 and mate != null\
	and roll(Interrogation.seed_of(game, mate.body), int(sq.councils), 21) < 0.22:
		_say(mate.body, &"c_grumble", {}, e - now + REPLY_GAP, P.CHAT)
	var base = _base_man(sq, lead)
	if base != null and e > 0.0:
		_say(base.body, &"base_cover", {}, e - now + REPLY_GAP * 0.5, P.CHAT)




func _bound_going(sq, boss) -> void :
	var now: = _now()
	var lead = _element_lead(sq)
	if lead == null:
		return
	var fill: = {"TEAM": team_word(sq, int(sq._bound_team), lead.body)}
	var t: = 0.0
	if boss != null and boss != lead and sq.order_of(boss) != Squad.Order.MANOEUVRE:
		var e0: = _say(boss.body, &"team_go", fill, 0.0, P.ORDER)
		if e0 > 0.0:
			t = e0 - now + REPLY_GAP
	var e: = _say(lead.body, &"team_moving", fill, t, P.ORDER)
	var base = _base_man(sq, lead)
	if base != null and e > 0.0:
		_say(base.body, &"base_cover", {}, e - now + REPLY_GAP * 0.5, P.CHAT)



func _bound_set(sq) -> void :
	var t: = int(sq._bound_team)
	var lead = null
	if t >= 0 and t < sq.team_leaders.size() and _alive(sq.team_leaders[t]):
		lead = sq.team_leaders[t]
	if lead == null:
		return
	_say(lead.body, &"team_set", {"TEAM": team_word(sq, t, lead.body)}, 0.1, P.ORDER)




const TEAM_WORD: = [["ALPHA", "BRAVO", "CHARLIE", "DELTA"], 
	["FIRST GROUP", "SECOND GROUP", "THIRD GROUP", "FOURTH GROUP"], 
	["FIRST TEAM", "SECOND TEAM", "THIRD TEAM", "FOURTH TEAM"]]


func team_word(_sq, t: int, who: Soldier) -> String:
	var words: Array = TEAM_WORD[clampi(_faction_of(who), 0, TEAM_WORD.size() - 1)]
	return String(words[clampi(t, 0, words.size() - 1)])


func _element_lead(sq):

	var boss = _leader_of(sq)
	if boss != null and sq.order_of(boss) == Squad.Order.MANOEUVRE and not boss.has_order():
		return boss
	var best = null
	var best_d: = INF
	for m in sq.members:
		if not _alive(m) or sq.order_of(m) != Squad.Order.MANOEUVRE or m.has_order():
			continue
		var d: float = m.body.global_position.distance_to(sq.flank_stage)
		if d < best_d:
			best_d = d
			best = m
	return best


func _element_mate(sq, lead):
	var best = null
	var best_d: = INF
	for m in sq.members:
		if not _alive(m) or m == lead or sq.order_of(m) != Squad.Order.MANOEUVRE\
		or m.has_order():
			continue
		var d: float = m.body.global_position.distance_to(lead.body.global_position)
		if d < best_d:
			best_d = d
			best = m
	return best


func _base_man(sq, not_him):
	for m in sq.members:
		if _alive(m) and m != not_him and sq.order_of(m) == Squad.Order.BASE_OF_FIRE:
			return m
	return null





func council(sq, rec: Dictionary) -> void :
	if _watched(int(sq.team)):
		_events.append([_council, [sq, rec]])


func _council(sq, rec: Dictionary) -> void :
	if not is_instance_valid(sq):
		return
	var boss = _leader_of(sq)
	if boss == null:
		return
	var now: = _now()
	var lead = rec.get("lead")
	var mate = rec.get("mate")
	if not _alive(lead):
		return
	var side: = float(rec["side"])
	var alt: = - side
	var fin: = float(rec["final"])
	var fill: = {"SIDE": side_word(side), "ALT": side_word(alt), "FINAL": side_word(fin), 
		"NAME": name_of(lead.body), 
		"ROUTE": route_words(rec["stage_p"], int(rec["cover_p"]), float(rec["expo_p"])), 
		"ALT_ROUTE": route_words(rec["stage_a"], int(rec["cover_a"]), float(rec["expo_a"]))}
	if _alive(mate):
		fill["MATE"] = name_of(mate.body)
	var beats: Dictionary = rec["beats"]
	var t0: = float(rec["at"]) - now
	var span: = float(rec["end"]) - float(rec["at"])

	var order: Array = []
	for k in ["propose", "object", "decide", "sayagain", "repeat"]:
		if beats.has(k):
			order.append([k, float(beats[k])])
	var beat_len: = {}
	for i in order.size():
		var nxt: float = float(order[i + 1][1]) if i + 1 < order.size() else span + 1.4
		beat_len[order[i][0]] = nxt - float(order[i][1])

	var propose: = &"c_propose"
	if boss == lead or boss == mate:
		var other = mate if boss == lead else lead
		propose = &"c_propose_self" if _alive(other) else &"c_propose_alone"
		if _alive(other):
			fill["NAME"] = name_of(other.body)
		fill.erase("MATE")
	elif not _alive(mate):
		propose = &"c_propose_solo"


	var mk: = _mem_of(sq.get_instance_id())
	mk["floor"] = minf(float(mk["floor"]), now)
	_say(boss.body, propose, fill, maxf(t0 + float(beats["propose"]), 0.0), P.ORDER, 
		float(beat_len["propose"]))
	var obj = rec.get("objector")
	if _alive(obj) and beats.has("object"):
		var why: StringName = rec.get("why", &"open")
		var bank: = &"c_object_open"
		match why:
			&"cover": bank = &"c_object_cover"
			&"near": bank = &"c_object_near"
			&"both": bank = &"c_object_both"
		_say(obj.body, bank, fill, maxf(t0 + float(beats["object"]), 0.0), P.ORDER, 
			float(beat_len["object"]))
		var verdict: = int(rec["verdict"])
		var vb: = &"c_overrule"
		if verdict == Squad.Verdict.SWITCH:
			vb = &"c_accept"
		elif verdict == Squad.Verdict.WAIT:
			vb = &"c_wait"
		_say(boss.body, vb, fill, maxf(t0 + float(beats["decide"]), 0.0), P.ORDER, 
			float(beat_len["decide"]))
	var lost = rec.get("confused")
	if _alive(lost) and beats.has("sayagain"):
		_say(lost.body, &"c_sayagain", fill, maxf(t0 + float(beats["sayagain"]), 0.0), P.ORDER, 
			float(beat_len["sayagain"]))
		_say(boss.body, &"c_repeat", fill, maxf(t0 + float(beats["repeat"]), 0.0), P.ORDER, 
			float(beat_len["repeat"]))
	councils_voiced += 1



func council_cut(sq, why: StringName) -> void :
	if _watched(int(sq.team)):
		_events.append([_council_cut, [sq, why]])


func _council_cut(sq, why: StringName) -> void :
	if not is_instance_valid(sq):
		return
	var boss = _leader_of(sq)
	if boss == null:
		return
	if why == &"casualty":
		_say(boss.body, &"c_cut", {}, 0.1, P.ALARM)
	elif why == &"lost":
		_say(boss.body, &"c_cut_lost", {}, 0.3, P.CHAT)





func _poll(now: float) -> bool:
	var did: = false
	var squads = game.get("squads")
	if squads == null:
		return false
	for sq in squads:
		if sq == null or not is_instance_valid(sq) or sq.medical or not _watched(int(sq.team)):
			continue
		if _poll_squad(sq, now):
			did = true

	for i in range(_hits.size() - 1, -1, -1):
		var h: Array = _hits[i]
		var shooter = h[0]
		var victim = h[1]
		if shooter == null or victim == null or not is_instance_valid(shooter)\
		or not is_instance_valid(victim):
			_hits.remove_at(i)
			continue
		if victim.dead or victim.downed:
			_hits.remove_at(i)
			_killed(shooter, now)
			did = true
		elif now - float(h[2]) > 0.6:
			_hits.remove_at(i)
	return did


func _poll_squad(sq, now: float) -> bool:
	var key: int = sq.get_instance_id()
	var m: = _mem_of(key)
	var contact: bool = sq.in_contact()
	var seen_any: = false
	var boss = _leader_of(sq)
	var did: = false
	for br in sq.members:
		if not is_instance_valid(br) or br.body == null or not is_instance_valid(br.body):
			continue
		var s: Soldier = br.body
		var id: = s.get_instance_id()
		if not _hooked.has(id):
			_hooked[id] = true
			s.fired.connect(_on_fired)
		var r: Dictionary = _men.get(id, {})
		if r.is_empty():
			r = {"state": br.state, "reloading": s.reloading, "bump": - INF, 
				"pinned_at": - INF, "spoke_pin": false}
			_men[id] = r
		if not _alive(br):

			if s.dead and not bool(r.get("dead", false)):
				r["dead"] = true
				if contact and _rested(key, &"dead", now):
					var near = _someone(sq, s.global_position, br, 13)
					if near != null and near.body.global_position.distance_to(s.global_position) < 18.0:
						_say(near.body, &"buddy_dead", {"NAME": name_of(s)}, 0.3, P.ALARM)
						did = true
			r["state"] = br.state
			continue

		var dv: int = int(s.dives)
		if dv > int(r.get("dives", dv)) and _rested(key, &"dive", now):
			var nade: = false
			var gs = game.get("grenades")
			if gs != null:
				for gr in gs:
					if gr != null and is_instance_valid(gr)\
					and (gr as Node3D).global_position.distance_to(s.global_position) < 9.0:
						nade = true
						break
			_say(s, &"dive_nade" if nade else &"dive_drone", {}, 0.0, P.ALARM)
			did = true
		r["dives"] = dv
		if br.target_visible():
			seen_any = true

		if s.reloading and not bool(r["reloading"]) and contact\
		and br.state in SoldierBrain.HOLD_STATES and _rested(key, &"reload", now):
			var e: = _say(s, &"reload", {}, 0.0, P.CHAT)
			if e > 0.0:
				var who = _someone(sq, s.global_position, br, 3)
				if who != null:
					_say(who.body, &"cover_reply", {}, e - now + REPLY_GAP, P.CHAT)
				did = true
		r["reloading"] = s.reloading

		var was: int = int(r["state"])
		if was != br.state:
			if contact and was in SoldierBrain.HOLD_STATES\
			and (br.state == SoldierBrain.State.MOVE_TO_COVER
						or br.state == SoldierBrain.State.REPOSITION)\
						and roll(id, int(br.cover_holds), 5) < 0.55 and _rested(key, &"moving", now):
				var e2: = _say(s, &"moving", {}, 0.0, P.CHAT)
				if e2 > 0.0:
					var who2 = _someone(sq, s.global_position, br, 4)
					if who2 != null:
						_say(who2.body, &"moving_reply", {}, e2 - now + REPLY_GAP, P.CHAT)
					did = true
			elif contact and was == SoldierBrain.State.MOVE_TO_COVER\
			and br.state == SoldierBrain.State.IN_COVER\
			and roll(id, int(br.cover_holds), 6) < 0.3 and _rested(key, &"set", now):
				_say(s, &"set", {}, 0.2, P.CHAT)
			r["state"] = br.state

		var bump: float = br._bump_at
		if bump > float(r["bump"]) + 0.5:
			r["bump"] = bump
			if _rested(key, &"bumped", now):
				_say(s, &"bumped", {}, 0.0, P.ALARM)
				did = true

		if br._pinned:
			if float(r["pinned_at"]) < 0.0:
				r["pinned_at"] = now
			elif not bool(r["spoke_pin"]) and now - float(r["pinned_at"]) > PINNED_SPOKEN\
			and boss != null and boss != br\
			and boss.body.global_position.distance_to(s.global_position) < EARSHOT\
			and _rested(key, &"pinned", now):
				r["spoke_pin"] = true
				_say(boss.body, &"pinned_reply", {"NAME": name_of(s)}, 0.0, P.ORDER)
				did = true
		else:
			r["pinned_at"] = - INF
			r["spoke_pin"] = false

		if not contact and s.suppression > WHO_SUPPRESSION and not br.has_target()\
		and _rested(key, &"who", now):
			var e3: = _say(s, &"who", {}, 0.0, P.ALARM)
			var who3 = _someone(sq, s.global_position, br, 7)
			if who3 != null and e3 > 0.0:
				var fill: = {"DIR": "OUT THERE"}
				var hb: Vector3 = br._threat_bearing() if br.has_method("_threat_bearing") else Vector3.INF
				if hb != Vector3.INF and hb.length_squared() > 0.001:
					fill["DIR"] = bearing_words(sq._advance_bearing(), Vector3.ZERO, hb)[0]
				_say(who3.body, &"who_reply", fill, e3 - now + REPLY_GAP, P.CHAT)
			did = true

		if contact and boss != null and boss != br and s.suppression > URGE_BACK_SUPPRESSION\
		and br.discipline < 0.45 and br.state in SoldierBrain.HOLD_STATES\
		and _rested(key, &"back", now):
			var e4: = _say(s, &"urge_back", {}, 0.0, P.CHAT)
			if e4 > 0.0:
				_say(boss.body, &"urge_back_reply", {}, e4 - now + REPLY_GAP, P.ORDER)
				did = true


	if sq.far_at > float(m.get("far_at", -1000000000.0)):
		m["far_at"] = sq.far_at
		if sq.far_dir != Vector3.ZERO and _rested(key, &"sniper", now):
			var caller = _someone(sq, sq.centre(), null, 10)
			if caller != null:
				var mid: Vector3 = sq.centre()
				var dir: String = bearing_words(sq._advance_bearing(), mid, 
					mid + sq.far_dir * 50.0)[0]
				var e8: = _say(caller.body, &"sniper", {"DIR": dir}, 0.0, P.ALARM)
				var who8 = _someone(sq, caller.body.global_position, caller, 11)
				if who8 != null and e8 > 0.0:
					_say(who8.body, &"sniper_reply", {"DIR": dir}, e8 - now + REPLY_GAP, P.ORDER)
				did = true

	if contact:
		if seen_any:
			m["vis_at"] = now
			m["had_vis"] = true
		elif bool(m["had_vis"]) and now - float(m["vis_at"]) > LOST_AFTER\
		and _rested(key, &"lost", now):
			m["had_vis"] = false
			var asker = _someone(sq, sq.centre(), null, 8)
			if asker != null:
				var e5: = _say(asker.body, &"lost", {}, 0.0, P.CHAT)
				var who5 = _someone(sq, asker.body.global_position, asker, 9)
				if who5 != null and e5 > 0.0:
					var lp: Vector3 = m["last_pos"]
					var place: = "OUT THERE"
					var fill5: = {"DIR": "SOMEWHERE", "PLACE": place, "PLACE_SHORT": "CORNER"}
					if lp != Vector3.INF:
						place = place_words(lp)
						fill5 = {"DIR": bearing_words(sq._advance_bearing(), sq.centre(), lp)[0], 
							"PLACE": place, "PLACE_SHORT": place_short(place)}
					_say(who5.body, &"lost_reply", fill5, e5 - now + REPLY_GAP, P.CHAT)
				did = true

		if int(m["plan"]) == Squad.Plan.FIX and float(m["fix_at"]) > - INF\
		and now - float(m["fix_at"]) > URGE_AFTER and boss != null:
			var hot = null
			for br in sq.members:
				if _alive(br) and br != boss and br.aggression > 0.72\
				and br.state in SoldierBrain.HOLD_STATES:
					hot = br
					break
			if hot != null and _rested(key, &"urge", now):
				var e6: = _say(hot.body, &"urge_push", {}, 0.0, P.CHAT)
				if e6 > 0.0:
					_say(boss.body, &"urge_hold_order" if sq.cmd == Squad.Cmd.HOLD
						else &"urge_hold", {}, e6 - now + REPLY_GAP, P.ORDER)
					did = true
	else:
		m["had_vis"] = false


		if bool(m.get("was_contact", false)) and now - float(m["contact_at"]) > 12.0\
		and boss != null and _rested(key, &"clear", now):
			var e7: = _say(boss.body, &"clear", {}, 0.5, P.CHAT)
			var who7 = _someone(sq, boss.body.global_position, boss, 14)
			if who7 != null and e7 > 0.0:
				_say(who7.body, &"clear_reply", {}, e7 - now + REPLY_GAP, P.CHAT)
			did = true
	m["was_contact"] = contact
	return did


func _on_fired(who, _from: Vector3, _to: Vector3, hit) -> void :
	if hit == null or not is_instance_valid(hit) or not (hit is Soldier):
		return
	if who == null or not is_instance_valid(who) or hit.team == who.team:
		return
	_hits.append([who, hit, _now()])


func _killed(who, now: float) -> void :
	if not is_instance_valid(who) or not _watched(int(who.team)):
		return
	var br = who.get("brain")
	if br == null or not is_instance_valid(br) or br.squad == null:
		return
	var key: int = br.squad.get_instance_id()
	if not _rested(key, &"kill", now):
		return
	var e: = _say(who, &"kill", {}, 0.1, P.CHAT)
	if e > 0.0:
		var mate = _someone(br.squad, who.global_position, br, 10)
		if mate != null and roll(who.get_instance_id(), said, 12) < 0.6:
			_say(mate.body, &"kill_reply", {}, e - now + REPLY_GAP, P.CHAT)
