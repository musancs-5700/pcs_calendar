# Los Santos Advent – ESX resource

Egy 24 napos adventi naptár FiveM ESX Legacy szerverhez. A kezelőfelület az F7 billentyűvel vagy az /advent paranccsal (a /adventi alias is működik) nyitható meg.

## Telepítés

1. Másold a los_santos_advent mappát a szervered resources/[local]/ mappájába.
2. A server.cfg-ben az ensure es_extended után add hozzá: ensure los_santos_advent.
3. Indítsd újra a szervert, vagy futtasd a refresh és ensure los_santos_advent parancsokat.

Az fxmanifest kezeli az es_extended függőséget. Ha a mappát ls_advent névre nevezed át, a server.cfg sorban is ezt a nevet használd.

## Beállítás

- config.lua – az event éve, időzónája, parancsa, billentyűje és napi jutalmai.
- Config.SeasonYear = 0 az aktuális évet használja. Fix évhez adj meg egy évszámot.
- Config.UtcOffsetHours = 1 a magyarországi decemberi időhöz való. Más időzónához módosítsd az UTC-eltolást.
- Az alapjutalmak készpénzt vagy bankszámlára érkező pénzt adnak. Az összegeket igazítsd a szervered gazdaságához.
- Tárgyjutalomhoz állítsd a típust item értékre, majd adj meg item nevet és egész darabszámot. A beállított hot_chocolate, bandage, sandwich, repairkit és phone_green az ox_inventory itemlistájában megtalálható.

## Működés

A szerver december 1–24. között engedi az átvételt. A korábbi, még át nem vett napok az event végéig nyitva maradnak. Minden karakter a naptár egyes napjainak jutalmát egyszer veheti át.

A jogosultságot és a jutalom kiosztását a szerver ellenőrzi. Az átvételi állapotot a claims.json tárolja a resource mappájában, külön adatbázis-kiegészítő nélkül.
