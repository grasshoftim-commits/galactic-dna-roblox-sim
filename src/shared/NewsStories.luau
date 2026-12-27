--!strict
-- The stories of the news show on the monitor above the leaderboards, and which one runs when.
-- Everything depends on the server time only, so that all players see the same.

export type Story = {
	headline: string, -- short, stands above the red bar
	place: string, -- where the reporter is
	lines: { string }, -- what she says, one after the other
	ticker: { string }, -- short words that run through the red bar
	scene: string, -- one of SCENES
	creature: string, -- id in Creatures
	extra: string?, -- second creature
	prop: string?, -- some scenes know several things
}
export type Slot = {
	index: number, -- in LIST
	time: number, -- seconds since the story started
	number: number, -- counts all slots
}

local NewsStories = {}

NewsStories.SHOW = "GALAXIE-SCHAU"
NewsStories.REPORTER = "Rita Raketa"
NewsStories.TAG_SCREEN = "NewsScreen"
NewsStories.STORY_SECONDS = 180
NewsStories.INTRO_SECONDS = 7
NewsStories.LINE_SECONDS = 9

NewsStories.SCENES = {
	"Treadmill",
	"Rocket",
	"Machine",
	"Giant",
	"Tesla",
	"Ufo",
	"Shop",
	"Race",
	"Disco",
	"Rebirth",
	"Volcano",
	"Chase",
}

NewsStories.LIST = {
	{
		headline = "Funkenigel sprengt Laufband",
		place = "Labor 3",
		scene = "Treadmill",
		creature = "spark_hedgehog",
		prop = "Donut",
		lines = {
			"Guten Abend! Ein Funkenigel rennt seit Stunden einem Donut hinterher.",
			"Der Donut hängt an einer Angel. Das hat dem Igel bisher niemand gesagt.",
			"Experten messen Tempo 9000. Das Laufband misst gar nichts mehr, es weint.",
			"Immer wieder fliegt der Igel hinten vom Band. Er nennt das Flugtraining.",
			"Der Donut möchte sich zu den Vorwürfen nicht äußern.",
		},
		ticker = {
			"Funkenigel jagt Donut",
			"Laufband bittet um Urlaub",
			"Donut weiterhin auf der Flucht",
		},
	},
	{
		headline = "Rakete fliegt rückwärts",
		place = "Startrampe 1",
		scene = "Rocket",
		creature = "chrome_fox",
		lines = {
			"Aufregung an der Startrampe: Eine Rakete fliegt heute nur rückwärts!",
			"Am Steuer sitzt ein Chromfuchs. Den Führerschein hat er selbst gemalt.",
			"Er hielt den Rückspiegel für die Frontscheibe. Das kann ja mal passieren.",
			"Das Gute daran: Er kommt an, bevor er losgeflogen ist.",
			"Der Planet Lava bittet alle Raketen, bitte vorwärts einzuparken.",
		},
		ticker = {
			"Rakete rast rückwärts durchs All",
			"Fuchs am Steuer: „Alles Absicht!“",
			"Rückspiegel ausverkauft",
		},
	},
	{
		headline = "Fusionsmaschine spuckt Konfetti",
		place = "Labor 5",
		scene = "Machine",
		creature = "lava_toad",
		lines = {
			"In Labor 5 ist eine Fusionsmaschine explodiert. Zum Glück nur mit Konfetti!",
			"Ein Forscher hatte aus Versehen einen Luftballon hineingeworfen.",
			"Heraus kommt jetzt alle paar Sekunden eine Lavakröte mit Partyhut.",
			"Die Kröte sagt: Quak. Unser Übersetzer sagt: Wo ist die Torte?",
			"Die Aufräumarbeiten dauern noch ungefähr siebenhundert Jahre.",
		},
		ticker = {
			"Konfetti-Alarm in Labor 5",
			"Lavakröte verlangt Torte",
			"Staubsauger gibt auf",
		},
	},
	{
		headline = "Riesenkröte hinter Berg entdeckt",
		place = "Planet Lava",
		scene = "Giant",
		creature = "lava_toad",
		lines = {
			"Schauen Sie bitte ganz unauffällig hinter mich. Da ist etwas Großes!",
			"Eine riesige Lavakröte spielt seit heute früh Verstecken hinter dem Berg.",
			"Sie glaubt, dass niemand sie sieht. Bitte verraten Sie es ihr nicht.",
			"Der Berg beschwert sich über Rückenschmerzen und kalte Krötenfüße.",
			"Wer sie findet, muss als Nächstes zählen. Bis eine Million.",
		},
		ticker = {
			"Riesenkröte spielt Verstecken",
			"Berg klagt über Rückenschmerzen",
			"Experten: „Welche Kröte?“",
		},
	},
	{
		headline = "Zitteraal lädt Handys kostenlos",
		place = "Teslatürme",
		scene = "Tesla",
		creature = "shock_eel",
		prop = "Phone",
		lines = {
			"Schlechte Nachrichten für Steckdosen: Der Zitteraal macht ihnen Konkurrenz.",
			"Zwischen zwei Teslatürmen lädt er Handys in nur einer Sekunde auf.",
			"Danach können die Handys allerdings fliegen und sprechen Aalisch.",
			"Der Aal nimmt kein Geld. Er möchte nur einmal gestreichelt werden.",
			"Unser Kameramann hat es versucht. Seine Frisur ist jetzt sehr modern.",
		},
		ticker = {
			"Zitteraal ersetzt Steckdose",
			"Handy fliegt davon",
			"Neue Trendfrisur: „Blitz“",
		},
	},
	{
		headline = "UFO klaut Würstchenbude",
		place = "Hauptallee",
		scene = "Ufo",
		creature = "coal_wolf",
		lines = {
			"Eilmeldung: Ein UFO hat soeben eine ganze Würstchenbude entführt!",
			"Der Kohlenwolf war als Nächster dran. Er wartete seit drei Stunden.",
			"Die Außerirdischen hinterließen einen Zettel: Mit extra Senf, bitte.",
			"Der Wolf nimmt jetzt die Verfolgung auf. Ohne Plan, aber mit Hunger.",
			"Zeugen berichten, das UFO habe ganz leise gerülpst.",
		},
		ticker = {
			"UFO stiehlt Würstchenbude",
			"Kohlenwolf hungrig und sauer",
			"Senf-Vorräte in Gefahr",
		},
	},
	{
		headline = "Zorp verkauft nur noch Quietscheenten",
		place = "Zorps Laden",
		scene = "Shop",
		creature = "spark_mouse",
		prop = "Duck",
		lines = {
			"Beim Waffenhändler Zorp gibt es ab heute nur noch Quietscheenten.",
			"Zorp hat sich bei der Bestellung vertippt: 40.000 Enten statt 4 Gewehre.",
			"Die Funkenmaus hat schon zwölf gekauft. Sie badet aber gar nicht.",
			"Zorp behauptet, die Ente mache jeden Gegner sofort sehr sauber.",
			"Er trägt trotzdem weiter Sonnenbrille. Wegen der vielen gelben Enten.",
		},
		ticker = {
			"Zorp sitzt auf 40.000 Enten",
			"Ente kostet 1 $ und ein Quietschen",
			"Badewannen werden knapp",
		},
	},
	{
		headline = "Schildkröte gewinnt Turbo-Rennen",
		place = "Turbobahn",
		scene = "Race",
		creature = "volcano_turtle",
		extra = "thunder_panther",
		lines = {
			"Sensation auf der Turbobahn! Die Vulkanschildkröte schlägt den Donnerpanther.",
			"Der Panther war so schnell, dass er das Ziel dreimal verpasst hat.",
			"Die Schildkröte zündete im letzten Moment den Vulkan auf ihrem Rücken.",
			"Ihr Trainer sagt: Wir haben jahrelang sehr langsam dafür geübt.",
			"Der Panther verlangt eine Wiederholung. Und einen Kompass.",
		},
		ticker = {
			"Schildkröte schneller als Blitz",
			"Panther sucht noch das Ziel",
			"Doping-Test: Salat gefunden",
		},
	},
	{
		headline = "Mecha-Gorilla eröffnet Disco",
		place = "DNA-Turm",
		scene = "Disco",
		creature = "mecha_gorilla",
		extra = "plasma_jelly",
		lines = {
			"Unter dem DNA-Turm bebt der Boden. Der Mecha-Gorilla hat eine Disco eröffnet!",
			"Der Eintritt kostet eine Banane oder zwei Schrauben.",
			"Die Plasmaqualle ist gleichzeitig Tänzerin, Lampe und Nebelmaschine.",
			"Wegen der Lautstärke hat der Mond schon zweimal an die Wand geklopft.",
			"Ich darf leider nicht tanzen, ich bin im Dienst. Naja. Ein bisschen.",
		},
		ticker = {
			"Gorilla tanzt, Boden wackelt",
			"Mond beschwert sich über Lärm",
			"Banane gilt als Eintrittskarte",
		},
	},
	{
		headline = "Dämon wird 100-mal wiedergeboren",
		place = "Portal der Wiedergeburt",
		scene = "Rebirth",
		creature = "inferno_demon",
		lines = {
			"Ein Infernodämon hat heute seine hundertste Wiedergeburt gefeiert.",
			"Jedes Mal wird er kleiner. Dafür passt er jetzt in eine Butterbrotdose.",
			"Er sagt, er wollte nur kurz den Mengenrabatt mitnehmen.",
			"Zum Geburtstag bekam er hundert Torten und hundertmal dieselben Socken.",
			"Seine Mutter fragt, ob er wenigstens jetzt sein Zimmer aufräumt.",
		},
		ticker = {
			"Dämon passt in Brotdose",
			"100 Geburtstage an einem Tag",
			"Torten-Lager restlos leer",
		},
	},
	{
		headline = "Vulkan spuckt Popcorn",
		place = "Planet Lava",
		scene = "Volcano",
		creature = "volcano_dragon",
		prop = "Popcorn",
		lines = {
			"Ungewöhnlicher Ausbruch auf dem Planeten Lava: Der Vulkan spuckt Popcorn!",
			"Der Vulkandrache hatte seinen Maisvorrat im Krater versteckt.",
			"Forscher streiten jetzt über die wichtigste Frage: süß oder salzig?",
			"Der Drache frisst seit Stunden. Er sieht sehr, sehr zufrieden aus.",
			"Kinosessel auf dem Nachbarplaneten sind bereits ausgebucht.",
		},
		ticker = {
			"Vulkan spuckt warmes Popcorn",
			"Drache platzt fast",
			"Streit: süß oder salzig?",
		},
	},
	{
		headline = "Nashorn jagt DNA-Dieb seit Montag",
		place = "Planet Elektro",
		scene = "Chase",
		creature = "cyber_rhino",
		lines = {
			"Ein Cyber-Nashorn verfolgt seit Montag denselben DNA-Dieb. Immer im Kreis.",
			"Der Dieb hat vergessen, wo seine Rakete steht. Das Nashorn weiß es auch nicht.",
			"Inzwischen haben sich die beiden gut kennengelernt und machen Pausen.",
			"Um zwölf Uhr gibt es Suppe, um eins wird weitergejagt.",
			"Die Rakete steht übrigens direkt hinter unserer Kamera. Psst!",
		},
		ticker = {
			"Verfolgungsjagd in Runde 8.412",
			"Nashorn und Dieb teilen Suppe",
			"Rakete verlegt, Finder bitte melden",
		},
	},
	{
		headline = "Mammut will ein Hamster sein",
		place = "Labor 1",
		scene = "Treadmill",
		creature = "storm_mammoth",
		prop = "Carrot",
		lines = {
			"Ein Blitzmammut hält sich seit gestern für einen Hamster.",
			"Es rennt auf dem Laufband und stopft sich Karotten in die Backen.",
			"Das Laufband war für höchstens ein Mammut pro Jahr gebaut.",
			"Der Besitzer sucht nun ein Hamsterrad mit zwölf Metern Durchmesser.",
			"Der echte Hamster von nebenan fühlt sich kopiert.",
		},
		ticker = {
			"Mammut in Hamster-Krise",
			"Karottenpreis verdoppelt",
			"Echter Hamster klagt",
		},
	},
	{
		headline = "Maschine mixt Hai mit Toaster",
		place = "Labor 2",
		scene = "Machine",
		creature = "inferno_shark",
		lines = {
			"In Labor 2 wurde ein Infernohai versehentlich mit einem Toaster gemischt.",
			"Das Ergebnis springt nach drei Minuten hoch und riecht nach Frühstück.",
			"Der Hai beißt jetzt nur noch in Toastbrot. Mit Marmelade.",
			"Die Maschine lacht noch immer. Man hört es bis zur Startrampe.",
			"Morgen testet das Labor einen Stier mit Waschmaschine. Wir sind gespannt.",
		},
		ticker = {
			"Toaster-Hai springt aus Maschine",
			"Marmelade wird knapp",
			"Nächster Test: Wasch-Stier",
		},
	},
	{
		headline = "Titan verwechselt Rakete mit Zahnstocher",
		place = "Rand der Galaxie",
		scene = "Giant",
		creature = "magma_titan",
		lines = {
			"Hinter diesen Bergen steht ein Magmatitan. Er hat Spinat zwischen den Zähnen.",
			"Leider hält er unsere Raketen für besonders spitze Zahnstocher.",
			"Drei Piloten berichten: Von innen ist es warm, aber die Aussicht ist mies.",
			"Die Regierung wirft jetzt eine Zahnbürste von der Größe eines Hochhauses ab.",
			"Bitte winken Sie freundlich, falls er zu Ihnen herüberschaut.",
		},
		ticker = {
			"Titan hat Spinat im Zahn",
			"Riesen-Zahnbürste unterwegs",
			"Zahnarzt nimmt Reißaus",
		},
	},
	{
		headline = "Blitz grillt 3000 Würstchen",
		place = "Teslatürme",
		scene = "Tesla",
		creature = "thunder_ram",
		prop = "Sausage",
		lines = {
			"Ein Blitz aus dem Teslaturm hat aus Versehen 3000 Würstchen gegrillt.",
			"Der Donnerwidder passt auf, dass keines anbrennt. Er trägt keine Schürze.",
			"Garzeit: null Komma eins Sekunden. Knusprigkeit: elf von zehn.",
			"Die Feuerwehr kam sofort. Sie brachte Kartoffelsalat mit.",
			"Ab morgen heißt der Turm offiziell Grillmeister Tesla.",
		},
		ticker = {
			"Teslaturm wird Grillmeister",
			"Feuerwehr bringt Kartoffelsalat",
			"Knusprigkeit: 11 von 10",
		},
	},
	{
		headline = "UFO bringt Geier das Fliegen bei",
		place = "Mülldeponie Süd",
		scene = "Ufo",
		creature = "smoke_vulture",
		prop = "Cow",
		lines = {
			"Ein UFO entführt heute eine Kuh nach der anderen. Die Kühe finden es super.",
			"Der Rauchgeier läuft hinterher. Er hat nämlich Höhenangst.",
			"Der UFO-Pilot ruft ihm Tipps zu: Einfach oben bleiben!",
			"Die Kühe geben dem Flug fünf von fünf Sternen. Milch gab es gratis.",
			"Der Geier möchte es morgen noch einmal mit einem Kissen versuchen.",
		},
		ticker = {
			"Kühe buchen UFO-Rundflug",
			"Geier mit Höhenangst",
			"Milchstraße jetzt mit echter Milch",
		},
	},
	{
		headline = "Zorp verkauft Bananen als Laser",
		place = "Zorps Laden",
		scene = "Shop",
		creature = "magma_bull",
		prop = "Banana",
		lines = {
			"Vorsicht beim Einkauf! Zorp verkauft Bananen als neueste Laserpistolen.",
			"Der Magmastier hat gleich zehn gekauft. Neun hat er schon gegessen.",
			"Zorp sagt, die Banane betäubt jeden, der darauf ausrutscht.",
			"Technisch gesehen stimmt das. Unsere Redaktion hat es dreimal getestet.",
			"Umtausch ist möglich, solange die Pistole noch nicht braun ist.",
		},
		ticker = {
			"Bananen-Laser im Sonderangebot",
			"Magmastier isst Beweismittel",
			"Redaktion dreimal ausgerutscht",
		},
	},
	{
		headline = "Phönix verschläft Weltrekord",
		place = "Turbobahn",
		scene = "Race",
		creature = "slag_golem",
		extra = "fire_phoenix",
		lines = {
			"Der Feuerphönix wollte heute den Weltrekord brechen. Er bog leider falsch ab.",
			"Gewonnen hat ein Schlackengolem, der nur zum Briefkasten wollte.",
			"Der Golem wusste gar nichts von dem Rennen. Er freut sich über den Pokal.",
			"Der Phönix flog dreimal um die Welt und kam als Vorletzter an.",
			"Letzter wurde der Schiedsrichter. Er sucht noch seine Pfeife.",
		},
		ticker = {
			"Golem gewinnt aus Versehen",
			"Phönix biegt falsch ab",
			"Pfeife verschwunden",
		},
	},
	{
		headline = "Sturmkraken tanzt mit acht Partnern",
		place = "Elektro-Ballsaal",
		scene = "Disco",
		creature = "storm_kraken",
		extra = "neon_viper",
		lines = {
			"Der Sturmkraken hat das Tanzturnier gewonnen. Gegen sich selbst.",
			"Er tanzt mit acht Armen acht verschiedene Tänze gleichzeitig.",
			"Die Neonviper wurde Zweite. Sie kann nur einen Tanz: den Schlangentanz.",
			"Die Jury ist verwirrt und leicht verknotet.",
			"Der Hausmeister entwirrt die Tanzfläche voraussichtlich bis Donnerstag.",
		},
		ticker = {
			"Kraken gewinnt gegen Kraken",
			"Jury verknotet",
			"Viper fordert Beine",
		},
	},
	{
		headline = "Vulkan spuckt nur noch Socken",
		place = "Planet Lava",
		scene = "Volcano",
		creature = "magma_crab",
		prop = "Sock",
		lines = {
			"Endlich geklärt: Hierhin verschwinden alle Socken aus der Waschmaschine!",
			"Der Vulkan auf dem Planeten Lava spuckt seit heute einzelne Socken aus.",
			"Die Magmakrabbe sucht verzweifelt nach passenden Paaren. Bisher: null.",
			"Forscher raten allen Bewohnern zu Sandalen.",
			"Und nein, wir wissen nicht, warum die Socken so riechen.",
		},
		ticker = {
			"Verschwundene Socken gefunden",
			"Krabbe sortiert seit Stunden",
			"Forscher raten zu Sandalen",
		},
	},
	{
		headline = "Robo-Rex will nur kuscheln",
		place = "Planet Elektro",
		scene = "Chase",
		creature = "robo_rex",
		lines = {
			"Seit Stunden rennt ein Robo-Rex hinter einem Forscher her. Der Grund: Liebe.",
			"Der Rex möchte nur kuscheln. Seine Arme sind dafür leider zu kurz.",
			"Der Forscher rennt trotzdem. Kuscheln mit fünf Tonnen will geübt sein.",
			"Ein Kissen in Lastwagengröße ist bereits bestellt.",
			"Falls Sie den Rex sehen: Bitte nur mit ausgestreckten Armen grüßen.",
		},
		ticker = {
			"Robo-Rex sucht Kuschelpartner",
			"Forscher rennt Bestzeit",
			"Riesenkissen bestellt",
		},
	},
} :: { Story }

-- Runs between the news of the story.
NewsStories.GENERAL = {
	"Wetter: Meteoriten, später heiter",
	"Verkehr: Stau auf der Milchstraße, 12 Lichtjahre",
	"Lava weiterhin heiß",
	"Waffenhändler Zorp nimmt Sonnenbrille nicht ab",
	"Börse: Bananen steigen, Enten sinken",
	"Suche: linker Schuh, Größe 412",
	"Teslatürme jetzt noch größer",
	"Mond wieder gesund",
}

-- The order of one round through all stories. Everybody computes the same one.
local function orderOf(round: number): { number }
	local random = Random.new(round * 7919 + 13)
	local order: { number } = {}
	for index in NewsStories.LIST do
		table.insert(order, index)
	end
	random:Shuffle(order)
	return order
end

function NewsStories.at(serverTime: number): Slot
	local number = serverTime // NewsStories.STORY_SECONDS
	local count = #NewsStories.LIST
	local round, place = number // count, number % count + 1
	local order = orderOf(round)
	-- Never the same story twice in a row when a new round starts.
	local before = orderOf(round - 1)
	if order[1] == before[count] then
		order[1], order[2] = order[2], order[1]
	end
	return {
		index = order[place],
		time = serverTime % NewsStories.STORY_SECONDS,
		number = number,
	}
end

-- Which line she says now, and for how long already. nil during the intro. After the last line
-- she starts again, with one short pause.
function NewsStories.lineAt(story: Story, time: number): (number?, number)
	local running = time - NewsStories.INTRO_SECONDS
	if running < 0 then
		return nil, 0
	end
	local step = running // NewsStories.LINE_SECONDS
	return step % #story.lines + 1, running % NewsStories.LINE_SECONDS
end

function NewsStories.tickerText(story: Story, number: number): string
	local parts: { string } = {}
	for index, text in story.ticker do
		table.insert(parts, text)
		local general = (number * 3 + index) % #NewsStories.GENERAL + 1
		table.insert(parts, NewsStories.GENERAL[general])
	end
	return table.concat(parts, "   +++   ")
end

return NewsStories
