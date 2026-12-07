# Aircraft

## Decided

- Aircraft types are **data** (`data/aircraft.json`), so new ones and mods don't need code changes.
- Each type is based on a real aircraft of its era (year, size, capacity, speed, runway need), with a **fictional name** (see [names-and-mods.md](names-and-mods.md)).
- Each type has an **entry date** (when it was really introduced) and a **retirement date** (when it stops showing up). No separate "eras": dates come from real history.
- Each type lists the **technologies the airport needs** to receive it (e.g. paved runway, minimum runway length, a fuel type). These requirements are defined together with the upgrade line ([technology.md](technology.md)).
- **Fuel is kept simple** for now (e.g. jets need the "jet fuel" technology, nothing more). A more detailed fuel system may be considered later, only if it makes the game more fun.

## Data per aircraft type (current and planned)

| Field | Status | Meaning |
|---|---|---|
| `id`, `name` | exists | Identifier and displayed name |
| `manufacturer` | exists | Fictional manufacturer |
| `engine` | exists | `prop` or `jet` (later: `turboprop`) |
| `length`, `wingspan` | exists | Size in meters (affects stands) |
| `approach_speed`, `taxi_speed`, `takeoff_speed` | exists | Speeds in m/s |
| `fee`, `boarding_time` | exists | Payment and time at the stand |
| `body_color`, `tail_color` | exists | Placeholder visuals |
| `year_from`, `year_to` | exists | Years in service, both inclusive (`year_to` 0 = no end date yet). Arrivals only use types in service |
| `requires` | planned | Technologies the airport needs for this type |
| `min_runway_length` | planned | Shortest runway it can use |
| `runway_surface` | planned | Grass is OK, or needs paved runway |
| `packages`, `passengers` | exists (not used yet) | What it carries (mail/parcels/freight in packages of ~0.2 m³) |
| `size_class` | planned | Which stands fit it (small / medium / large / very large) |
| `noise` | planned | For neighbours/complaints later |
| `based_on` | exists | Real aircraft it represents (for documentation and mods) |

## Flight cycle (current, phase 1)

1. **Approach:** spawns in the air, aligned with the runway, always from the same side, ~420 m away and 70 m high. Only spawns if there is a free runway and a free stand reachable by taxiway.
2. **Landing:** touches down at the threshold and brakes until the chosen exit (preferably after 45% of the runway).
3. **Taxi to the stand.**
4. **Boarding:** waits `boarding_time` seconds. Pays the `fee` when parking.
5. **Taxi to the runway**, stopping at the last taxiway tile (holding point).
6. **Waits for the runway to be free** (one aircraft per runway at a time; waiting departures have priority over new arrivals).
7. **Lines up** at the start of the runway (backtracking along it if needed), **takes off** and **climbs** until it disappears. Pays half the fee on takeoff. All landings and takeoffs use the runway in the same direction (from its first tile); choosing the direction (wind) may come later.

## Not now (backlog)

- Seaplanes / flying boats: postponed (need water on the map). See the GitHub backlog.

## Open questions

- How many aircraft types for the first eras? (Suggestion: 3–5 per era to start.) The real reference list is in [aircraft-list.md](aircraft-list.md).
- Helicopters: ever?
