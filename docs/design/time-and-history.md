# Time and history

## Decided

- The game **starts in 1919**, right after World War I, when regular commercial flights begin. Early on, **mail** is the main business; passengers come slowly.
- The calendar moves forward and **eras change the game**: which aircraft exist, what they need, what is carried.
- History is followed as faithfully as possible (dates, technology, aircraft sizes), with fictional names (see [names-and-mods.md](names-and-mods.md)).
- New technologies are reached through an **upgrade line** (see [technology.md](technology.md)).

## Two clocks: the day and the calendar

The game has **two separate clocks**:

1. **The day clock:** the game plays in **daily cycles** (00:00 → 24:00). Flights arrive and leave during the day. How fast a day passes at 1x is **not decided yet**: it will be tuned by playing (examples: 1 game hour = 1 real second, or 15 game minutes = 1 real second). The game currently uses **15 game minutes = 1 real second** (`Simulation.GAME_MINUTES_PER_SECOND`, a 96-second day at 1x).
2. **The historical calendar:** each game day that passes moves history forward by a **fixed period**, chosen by the player when starting a new game: 1 month, 3 months, 6 months, 1 year, 2 years or 4 years. **The period is fixed for the whole game**: it cannot be changed after the game starts.

**Target:** going from 1919 to today should take somewhere between **~10 and ~200 hours** of play, depending on the player's choice. The game must feel **dynamic**, never slow.

Examples (1919 → 2026, ~107 years, at 1x):

| Each game day = | Days | If 1 day = 96 s (15 game min/s) | If 1 day = 24 s (1 game hour/s) |
|---|---|---|---|
| 1 month | ~1,284 | ~34 h | ~8.6 h |
| 3 months | ~428 | ~11 h | ~2.9 h |
| 6 months | ~214 | ~5.7 h | ~1.4 h |
| 1 year | ~107 | ~2.9 h | ~43 min |
| 2 years | ~54 | ~1.4 h | ~22 min |
| 4 years | ~27 | ~43 min | ~11 min |

These numbers only count watching time at 1x; players also pause and build, so real play time is longer. Final values will come from playtesting.

So the player sees a normal day of airport life, and between one day and the next, history jumps forward.

- The date changes **all at once at midnight**: the whole day happens on one date. A short **news of the period** summary is shown at midnight (new aircraft, new technologies to research, historical events).

## Start date

- **Decided:** the player chooses the start date when creating a game. **1919 is the earliest** possible start.
- **Decided (2026-12-03):** eras are **named chapters and start points**, not rules. Aircraft and technologies still appear on their real dates; the era only gives a name to the period, a "you entered the Jet Age" news moment, and a list of start options:

| Era | Starts | Starting airport (idea) |
|---|---|---|
| Airmail pioneers | 1919 | Grass field, mail shed |
| Golden age of propliners | 1933 | Small paved runway, small terminal |
| Post-war boom | 1946 | Paved runways, terminal, tower |
| Jet age | 1958 | Long runway, bigger terminal |
| Wide-body era | 1970 | Large airport |
| Modern era | 1990 | Large airport with security |

- When starting in a later era, the player gets the airport and technologies that fit that year (everything before it already researched).
- Eras live in `data/eras.json`. **For now only 1919 and 1933 are offered as start options** (`start_option`), because the aircraft data only goes up to 1936. More start options are turned on as aircraft are added. All starts use the same starter airport for now.

## Time of day matters

- Flights follow a **realistic daily pattern**: more flights in the morning (and later also in the evening peak), fewer at midday, none or few at night.
- **Night flights are locked at the start.** Around 1920 there was no night flying, so the airport only operates in daylight (**operating hours**). Implemented: new arrivals only come between **06:00 and 20:00**; aircraft already at the airport still finish their visit.
- Night operations are **unlocked** through the upgrade line (rotating beacon, runway lights, radio; see [technology.md](technology.md)), as happened historically.
- Visual day/night cycle (sky, lights) goes together with this.

## Historical eras (reference only)

Eras do not lock anything: each aircraft and technology simply appears on its **real historical date**. Eras are only chapters and start points (see "Start date" below). The table below is only a reference to help us build the data and explain the history.

| Era | Years | What happens in real history | What it means in the game |
|---|---|---|---|
| Airmail pioneers | 1919–1926 | Post-war surplus biplanes, first regular mail routes and the first small passenger services (1919). First all-metal airliner (1919). | Grass field, short strips, tiny aircraft, mostly mail. |
| Early airliners | 1926–1933 | Trimotors (wood and metal), government airmail contracts help airlines grow, a few passengers per flight. | First small passenger buildings; more flights. |
| Modern propliners | 1933–1939 | All-metal twin-engine monoplanes with retractable gear (1933–1936) make passenger flying profitable. Large flying boats cross oceans. | Paved runways become important; passengers grow. |
| World War II | 1939–1945 | Civil aviation largely stops or is taken over by the military. Big advances in technology; many new airfields. | Fewer civil flights (event); new tech unlocks afterwards. |
| Post-war propliners | 1945–1958 | Four-engine pressurized propliners, many surplus wartime transports, fast growth of air travel. First turboprops (1953) and first jet airliner (1952). | Longer runways, bigger terminals, more stands. |
| Jet age | 1958–1970 | Long-range jets enter service (1958), short-haul jets in the 1960s. Air travel becomes common. | Jets need long paved runways; noise; much bigger demand. |
| Wide-bodies | 1970–1990 | Jumbo jets (1970), supersonic airliner (1976). Oil crises (1973, 1979), airline deregulation (1978). | Very large aircraft, big terminals, fuel price events. |
| Modern era | 1990–today | Efficient twin-engine wide-bodies, low-cost airlines, hub airports, tighter security, very large aircraft (2007). | Low-cost demand, security systems, efficiency. |

## Open questions

- With 2 or 4 years per day, a whole era can pass in a few days: is that OK, or should big events (e.g. a war) be stretched?
- Should historical events (war, oil crisis, pandemic) be on by default, optional, or only some of them?
- Does the game end at "today", or keep going with fictional future aircraft?
