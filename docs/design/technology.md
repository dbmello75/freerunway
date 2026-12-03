# Technology and upgrades

## Decided

- There is an **upgrade line**: the player has to do upgrades to get access to new technologies.
- Technologies follow **real history**: each one belongs to the year it appeared in the real world (e.g. paved runways, runway lights, radio, control tower, instrument landing, jet bridges, security screening).
- Technologies are **data** (a file in `data/`), like aircraft, so they can be changed and modded.
- Upgrades cost **research time only, not money** (staff are already paid through salaries). Research is done with the airport's **labor** (see [staff-and-labor.md](staff-and-labor.md)): the more free labor, the faster the research.

## How it could work (proposal)

1. When the calendar reaches the real-world year of a technology, it becomes **available**.
2. The player **unlocks** it by researching it, which takes time and uses free labor.
3. Some technologies **need others first** (e.g. instrument landing needs radio and runway lights).
4. Some aircraft **need certain technologies** at the airport to come (e.g. big jets need long paved runways; night flights need runway lights).

## First draft of the line

| Technology (generic name) | Real reference year | Unlocks |
|---|---|---|
| Grass airstrip | 1919 (start) | Basic runway for small aircraft |
| Mail shed | 1919 (start) | Handling airmail |
| Windsock and signal flags | 1919 (start) | Basic operations |
| Paved runway | 1920s–1930s | Heavier aircraft, operations in rain |
| Rotating beacon and runway lights | 1920s–1930s | Night flights (unlocks operating hours beyond daylight) |
| Radio | 1930s | Contact with aircraft, more flights |
| Passenger terminal | 1920s–1930s | Passenger flights |
| Control tower | 1930s | Several aircraft at once, more traffic |
| Hangar and maintenance | 1930s | Aircraft based at the airport |
| Instrument landing (ILS) | late 1940s | Bad-weather landings |
| Long runways for jets | 1950s | Jet aircraft |
| Jet bridges | 1950s–1960s | Faster boarding, higher passenger fees |
| Baggage systems | 1960s+ | More passengers per hour |
| Security screening | 1970s | Required for passengers from then on |

Years are rough references; they will be checked against history before going into the data file.

## Open questions

- Is there a separate "research" building, or are upgrades bought from a menu?
- Can the player skip technologies, or is the line strictly in order?
