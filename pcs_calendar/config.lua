Config = {}

-- A 0 az aktualis evet jelenti. Teszteleshez vagy fix eventhez allitsd be az evet.
Config.SeasonYear = 0

-- A naptar a szerverora helyett ezt az UTC-eltolast hasznalja.
-- Magyar decemberi idoszamitas: UTC+1.
Config.UtcOffsetHours = 1

Config.Command = 'calendar'
Config.Key = 'F7'
Config.StorageFile = 'claims.json'

-- A szerkesztői előnézetet csak az owner ESX-csoport használhatja.
Config.EditorGroups = {
    owner = true
}

-- A penzosszegek peldaertekek, a sajat szervered gazdasagahoz allitsd oket.
-- Tipusok: cash, bank, black_money, item, vehicle.
-- Item jutalomnal adj meg item mezot is; jarmunel model mezot.
Config.Rewards = {
[1]  = { label = 'Kezdő Pénz', type = 'cash', amount = 4000 },
[2]  = { label = 'Manók Karácsonyi Ajándéka', type = 'bank', amount = 2000 },
[3]  = { label = 'Forró csokoládé', type = 'item', item = 'hot_chocolate', amount = 2 },
[4]  = { label = 'Télapó Titkos Jutalma', type = 'bank', amount = 300000 },
[5]  = { label = 'Karácsonyi Zsebpénz', type = 'cash', amount = 35000 },
[6]  = { label = 'Mikulás Szánja', type = 'vehicle', model = 'dc_snowmobil' },
[7]  = { label = 'Elsősegélycsomag', type = 'item', item = 'bandage', amount = 2 },
[8]  = { label = 'Karácsonyi Pénzes Boríték', type = 'bank', amount = 50000 },
[9]  = { label = 'Rénszarvas Jutalma', type = 'cash', amount = 400000 },
[10] = { label = 'Éjféli Karácsonyi Meglepetés', type = 'bank', amount = 60000 },
[11] = { label = 'Mikulás Pénzes Zsákja', type = 'bank', amount = 1000000 },
[12] = { label = 'Szendvicscsomag', type = 'item', item = 'sandwich', amount = 10 },
[13] = { label = 'Karácsonyi Ajándékcsomag', type = 'cash', amount = 7500 },
[14] = { label = 'Hóesés Napi Bónusz', type = 'bank', amount = 8000 },
[15] = { label = 'Téli Csoda Jutalma', type = 'cash', amount = 8500 },
[16] = { label = 'Manók Extra Jutalma', type = 'bank', amount = 9000 },
[17] = { label = 'Karácsonyi Aranytallérok', type = 'cash', amount = 10000 },
[18] = { label = 'Javítókészlet', type = 'item', item = 'repairkit', amount = 1 },
[19] = { label = 'Rénszarvasok Ajándéka', type = 'cash', amount = 12000 },
[20] = { label = 'Karácsonyi Főnyeremény', type = 'bank', amount = 13000 },
[21] = { label = 'Szentestei Bónusz', type = 'cash', amount = 14000 },
[22] = { label = 'Mikulás Kincsesládája', type = 'bank', amount = 15000 },
[23] = { label = 'Karácsony Legnagyobb Ajándéka', type = 'cash', amount = 1100000 },
[24] = { label = 'Karácsonyi Luxusajándék', type = 'vehicle', model = 'nrw_majestic' }
}


-- Szezonalis naptarak. Az aktiv idoszak alatt minden nap kulon nyithato.
-- A penzjutalmak peldaertekek, a szervergazdasaghoz igazithatok.
Config.Events = {
    newyear = {
        label = 'ÚJÉVI ESEMÉNY', theme = 'newyear', days = 7, startMonth = 1, startDay = 1,
        title = 'ÚJÉVI', accent = 'DROP', tag = 'REVERSE ROLEPLAY / ÚJÉV',
        subtitle = 'Hét nap, hét újévi ajándék Los Santosban.', footer = 'ÚJÉVI NAPTÁR'
    },
    valentine = {
        label = 'VALENTIN-NAPI ESEMÉNY', theme = 'valentine', days = 7, startMonth = 2, startDay = 8,
        title = 'SZÍVEK', accent = 'LOS SANTOSBAN', tag = 'REVERSE ROLEPLAY / VALENTIN-NAP',
        subtitle = 'Hét napnyi meglepetés a szeretet ünnepére.', footer = 'VALENTIN-NAPI NAPTÁR'
    },
    easter = {
        label = 'HÚSVÉTI ESEMÉNY', theme = 'easter', days = 7, easterOffset = -6,
        title = 'TAVASZI', accent = 'DROP', tag = 'REVERSE ROLEPLAY / HÚSVÉT',
        subtitle = 'Hét tavaszi ajtó húsvét vasárnapjáig.', footer = 'HÚSVÉTI NAPTÁR'
    },
    summer = {
        label = 'NYÁRI FESZTIVÁL', theme = 'summer', days = 7, startMonth = 6, startDay = 28,
        title = 'NYÁRI', accent = 'FESZTIVÁL', tag = 'REVERSE ROLEPLAY / NYÁR',
        subtitle = 'Hét napos fesztivál, napi nyári ajándékkal.', footer = 'NYÁRI NAPTÁR'
    },
    halloween = {
        label = 'HALLOWEEN EVENT', theme = 'halloween', days = 7, startMonth = 10, startDay = 25,
        title = 'HALLOWEEN', accent = 'LOS SANTOSBAN', tag = 'REVERSE ROLEPLAY / HALLOWEEN',
        subtitle = 'Hét éjszaka, hét napi drop október végén.', footer = 'HALLOWEEN NAPTÁR'
    },
    christmas = {
        label = 'KARÁCSONYI ESEMÉNY', theme = 'christmas', days = 24, startMonth = 12, startDay = 1,
        title = 'ADVENT', accent = 'LOS SANTOSBAN', tag = 'REVERSE ROLEPLAY / KARÁCSONY',
        subtitle = 'Huszonnégy nap. Huszonnégy drop. Nyisd ki a napi ajtót, és vedd át a jutalmad.',
        footer = 'TÉLI NAPTÁR'
    }
}

Config.EventRewards = {
    newyear = {
        [1] = { label = 'Újévi kezdő bónusz', type = 'cash', amount = 1000 },
        [2] = { label = 'Évnyitó utalás', type = 'bank', amount = 1500 },
        [3] = { label = 'Los Santos szerencsepénz', type = 'cash', amount = 2000 },
        [4] = { label = 'Vinewood évindító', type = 'bank', amount = 2500 },
        [5] = { label = 'Újévi kassza', type = 'cash', amount = 3000 },
        [6] = { label = 'Városi bónusz', type = 'bank', amount = 4000 },
        [7] = { label = 'Újévi főnyeremény', type = 'cash', amount = 6000 }
    },
    valentine = {
        [1] = { label = 'Rózsaszín bónusz', type = 'cash', amount = 1000 },
        [2] = { label = 'Vinewood ajándék', type = 'bank', amount = 1500 },
        [3] = { label = 'Vespucci meglepetés', type = 'cash', amount = 2000 },
        [4] = { label = 'Szívek napi utalás', type = 'bank', amount = 2500 },
        [5] = { label = 'Városi randipénz', type = 'cash', amount = 3000 },
        [6] = { label = 'Del Perro bónusz', type = 'bank', amount = 4000 },
        [7] = { label = 'Valentin-napi főjutalom', type = 'cash', amount = 6000 }
    },
    easter = {
        [1] = { label = 'Tavaszi kezdő bónusz', type = 'cash', amount = 1000 },
        [2] = { label = 'Paleto tavaszi utalás', type = 'bank', amount = 1500 },
        [3] = { label = 'Húsvéti kassza', type = 'cash', amount = 2000 },
        [4] = { label = 'Vinewood tojáskereső bónusz', type = 'bank', amount = 2500 },
        [5] = { label = 'Tavaszi városi drop', type = 'cash', amount = 3000 },
        [6] = { label = 'Húsvéti utalás', type = 'bank', amount = 4000 },
        [7] = { label = 'Húsvéti főjutalom', type = 'cash', amount = 6000 }
    },
    summer = {
        [1] = { label = 'Fesztivál belépő bónusz', type = 'cash', amount = 1000 },
        [2] = { label = 'Vespucci parti utalás', type = 'bank', amount = 1500 },
        [3] = { label = 'Nyári kassza', type = 'cash', amount = 2000 },
        [4] = { label = 'Del Perro fesztivál drop', type = 'bank', amount = 2500 },
        [5] = { label = 'Vinewood nyári bónusz', type = 'cash', amount = 3000 },
        [6] = { label = 'Függetlenség napi utalás', type = 'bank', amount = 4000 },
        [7] = { label = 'Nyári fesztivál főjutalom', type = 'cash', amount = 6000 }
    },
    halloween = {
        [1] = { label = 'Éjszakai kezdő drop', type = 'cash', amount = 1000 },
        [2] = { label = 'Davis sötét utalás', type = 'bank', amount = 1500 },
        [3] = { label = 'Jelmezes kassza', type = 'cash', amount = 2000 },
        [4] = { label = 'Vinewood éjféli bónusz', type = 'bank', amount = 2500 },
        [5] = { label = 'Sandy Shores-i drop', type = 'cash', amount = 3000 },
        [6] = { label = 'Halloween utalás', type = 'bank', amount = 4000 },
        [7] = { label = 'Halloween főjutalom', type = 'cash', amount = 6000 }
    }
}
Config.EventRewards.christmas = Config.Rewards
