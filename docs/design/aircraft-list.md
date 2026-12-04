# Aircraft list (real-world reference)

Real aircraft that will be the basis for the game's aircraft types. **The official game will use fictional names** (see [names-and-mods.md](names-and-mods.md)); this list records the real references so the history stays accurate.

Values were checked against public sources (December 2026). Sources often disagree (different variants, max vs cruise speed), and that is fine: **close to history is enough** (a year or a few percent off makes no difference to the game). Values marked with `?` are rough estimates.

## 1918–1936: first mail and passenger aircraft

| Real aircraft | Entry year | Type | Carries | Wingspan | Length | Cruise speed | Notes |
|---|---|---|---|---|---|---|---|
| Curtiss JN-4H "Jenny" | 1918 | biplane, 1 engine | mail only (~65 kg) | 13.3 m | 8.3 m | ~120 km/h | First regular US airmail (Washington–Philadelphia–New York) |
| de Havilland DH-4B (mail) | 1919 | biplane, 1 engine | mail only | 12.9 m | 9.35 m | ~180 km/h? (max ~200) | Workhorse of the US Air Mail Service 1919–1927 |
| Breguet 14 (mail) | 1919 | biplane, 1 engine | mail only | 14.4 m | 8.9 m | ~125 km/h | French mail lines (Latécoère), mail containers under the wings |
| Junkers F 13 | 1919 | all-metal monoplane, 1 engine | 4 passengers | 17.75 m | 9.6 m | ~140–160 km/h | First all-metal airliner; first flight 25 June 1919 |
| Farman F.60 Goliath | 1919 | biplane, 2 engines | 12–14 passengers | 26.5 m | ~14.3–14.8 m | ~120 km/h | One of the first large airliners |
| Fokker F.VIIa-3m | 1925 | monoplane, 3 engines | 8 passengers | ~19.3 m? | ~14.6 m? | ~170 km/h? | Popular in Europe; values need better sources |
| Ford Trimotor (5-AT) | 1926 (4-AT) / 1928 (5-AT) | all-metal monoplane, 3 engines | 13–15 passengers | 23.7 m | 15.2 m | ~185 km/h | Did not need a paved runway |
| Boeing 40A | 1927 | biplane, 1 engine | ~540 kg mail + 2 passengers | ~13.5 m? | ~10.1 m? | ? | Mail plane with a small passenger cabin |
| Latécoère 28 | 1929 | monoplane, 1 engine | 8 passengers (or mail) | 19.25 m | 13.6 m | ~200 km/h | Aéropostale: mail between France and South America |
| Junkers Ju 52/3m | 1932 | all-metal monoplane, 3 engines | 17 passengers | 29.2 m | 18.9 m | ~245 km/h? | Used worldwide, including Brazil |
| Boeing 247 | 1933 | all-metal monoplane, 2 engines | 10 passengers + mail | 22.6 m | 15.7 m | ~300 km/h | First "modern" airliner (retractable gear) |
| Douglas DC-2 | 1934 | all-metal monoplane, 2 engines | 14 passengers | 25.9 m | ~18.9 m | ~250–310 km/h | |
| Lockheed Model 10 Electra | 1934 | all-metal monoplane, 2 engines | 10 passengers | 16.8 m | 11.8 m | ~305 km/h | |
| Douglas DC-3 | 1936 | all-metal monoplane, 2 engines | 21–32 passengers | 29.0 m | 19.7 m | ~270–330 km/h | Made passenger flying profitable |

## Fictional names (official game)

Approved by the owner (2026-12-03). Each fictional manufacturer has the same country as the real one. Model numbers are new (real designations like "DC-3" are also trademarks); for passenger aircraft, **the number is the passenger count**.

Names were searched online (December 2026) to avoid **active aviation companies**. Rejected after the search: Hawthorne (active aviation services company), Aubert (Aubert & Duval, active aerospace supplier), Sierra (active aviation companies), Cardinal (a known light-aircraft model name), Pacific (Pacific Aerospace, active manufacturer).

### Manufacturers

| Real | Country | Fictional |
|---|---|---|
| Curtiss | USA | Oriole Aeroplane Co. |
| Airco / de Havilland | UK | Thornfield Aircraft |
| Breguet | France | Valmont Aviation |
| Junkers | Germany | Kessler Werke |
| Farman | France | Delaunay Frères |
| Fokker | Netherlands | Van Dijk Vliegtuigen |
| Ford | USA | Hartford Motor Works |
| Boeing | USA | Rainier Aircraft |
| Latécoère | France | Lacombe & Cie |
| Douglas | USA | Seabright Aircraft |
| Lockheed | USA | Redwood Aircraft |

### Aircraft

| Real | Fictional | Mail packages | Passengers |
|---|---|---|---|
| Curtiss JN-4H "Jenny" | Oriole O-4 "Robin" | 1 | — |
| de Havilland DH-4B | Thornfield T.4 Mailer | 4 | — |
| Breguet 14 (mail) | Valmont V.14 Postal | 3 | — |
| Junkers F 13 | Kessler K 4 | — | 4 |
| Farman Goliath | Delaunay D.12 Titan | — | 12 |
| Fokker F.VIIa-3m | Van Dijk VD.8 Trimotor | — | 8 |
| Ford Trimotor | Hartford 15-T "Tin Swan" | — | 15 |
| Boeing 40A | Rainier R-2 Mailwing | 11 | 2 |
| Latécoère 28 | Lacombe L.8 Courrier | — | 8 |
| Junkers Ju 52/3m | Kessler K 17 | — | 17 |
| Boeing 247 | Rainier R-10 Skyliner | 4 | 10 |
| Douglas DC-2 | Seabright SB-14 | — | 14 |
| Lockheed Electra | Redwood RW-10 Spark | — | 10 |
| Douglas DC-3 | Seabright SB-21 | — | 21 |

Mail packages use the unit defined in [passengers-and-cargo.md](passengers-and-cargo.md) (1 package ≈ 0.2 m³, about 50 kg of mail), roughly estimated from the real mail loads: JN-4H ~65 kg, DH-4B ~180–225 kg, Breguet 14 ~175 kg (estimate), Boeing 40A ~540 kg, Boeing 247 ~180 kg. Packages on passenger aircraft are **rough game estimates** (a few packages each, see `data/aircraft.json`); they will be tuned by playing.

## What this means for the game

- **1919–1925:** small aircraft, almost only mail, short grass strips.
- **1925–1932:** trimotors with 8–17 passengers; a passenger building starts to make sense.
- **1933 onwards:** faster modern aircraft; longer runways, paved preferred.
- **Runway needs:** no reliable takeoff/landing distances were found for these aircraft. Grass fields were normal until World War II (the Ford Trimotor did not need paved runways). Runway requirements will be **estimated for gameplay** and tuned by playing.
- **Map size:** our map is 640 m wide today; later eras will need a much larger map (see [airport.md](airport.md)).

## Not included (backlog)

- Seaplanes / flying boats (e.g. Dornier Wal, the first Varig aircraft, 1927): need water on the map. Tracked in the GitHub backlog.

## Sources

- Mail loads: [Smithsonian Postal Museum](https://postalmuseum.si.edu/research-article/airmail-to-airlines/comparing-aircraft), [Centennial of Flight](https://centennialofflight.net/essay/Government_Role/1918-1924/POL3.htm), [Latécoère 14 (Wikipedia)](https://en.wikipedia.com/wiki/Lat%C3%A9co%C3%A8re_14)
- Curtiss JN-4H: [Old Rhinebeck](https://oldrhinebeck.org/?p=6969), [Smithsonian](https://airandspace.si.edu/multimedia-gallery/si-2008-362hjpg), [Google Arts & Culture](https://artsandculture.google.com/asset/model-static-curtiss-jn-4h-mailplane/kQG5yrJAiMqtfg?hl=en)
- DH-4: [Wikipedia](https://en.wikipedia.com/wiki/DH.4), [Smithsonian Postal Museum](https://postalmuseum.si.edu/de-havilland-dh-4)
- Breguet 14: [Wikipedia](https://en.wikipedia.org/wiki/Breguet_14), [flyingmachines.ru](https://flyingmachines.ru/Site2/Crafts/Craft30149.htm)
- Junkers F 13: [Wikipedia](https://en.wikipedia.org/wiki/Junkers_F_13)
- Farman Goliath: [Wikipedia](https://en.wikipedia.org/wiki/Farman_F.60_Goliath)
- Fokker F.VII: [Wikipedia](https://en.wikipedia.org/wiki/Fokker_F.VII), [fokker-history.com](https://fokker-history.com/en-gb/f-viia-3m)
- Ford Trimotor: [Smithsonian](https://www.si.edu/object/nasm_A19740489000), [FAA](https://www.faa.gov/sites/faa.gov/files/about/history/people/Ford_Trimotor.pdf), [The Henry Ford](https://www.thehenryford.org/collections/explore/artifact/371605)
- Boeing 40: [Wikipedia](https://en.wikipedia.org/wiki/Boeing_Model_40), [Museum of Flight](https://museumofflight.org/aircraft/boeing-model-40b-reproduction)
- Latécoère 28: [Wikipedia](https://en.wikipedia.org/wiki/Lat%C3%A9co%C3%A8re_28)
- Junkers Ju 52: [Wikipedia](https://en.wikipedia.org/wiki/Junkers_Ju_52)
- Boeing 247: [Smithsonian](https://si.edu/object/boeing-247-d%3Anasm_A19540069000), [aero-web](https://aero-web.org/specs/boeing/bng-247d.htm)
- Douglas DC-2: [Museum of Flight](https://museumofflight.org/aircraft/douglas-dc-2), [Wikipedia](https://www.wikipedia.org/wiki/DC-2)
- Lockheed Electra: [US Navy museum](https://www.history.navy.mil/content/history/museums/nnam/explore/collections/aircraft/l/l-10-electra.html), [Plane & Pilot](https://planeandpilotmag.com/lockheed-model-10-electra-model-18-lodestar/)
- Douglas DC-3: [Smithsonian](https://si.edu/object/douglas-dc-3%3Anasm_A19530075000), [Britannica](https://britannica.com/technology/DC-3)
