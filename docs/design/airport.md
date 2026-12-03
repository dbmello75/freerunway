# Airport

## Decided

- **One airport** per game (for now).
- 3D, built on a tile grid with a free camera.

## Current rules (phase 1)

- 64 × 64 tile grid; each tile is 10 m.
- **Runway:** a straight line at least 8 tiles long. A bent or short runway shows up as invalid in the top bar.
- **Taxiway:** connects the runway and the stands. Taxiing aircraft do not cross a runway.
- **Stand:** must touch a taxiway; one aircraft at a time (reserved on arrival).
- **Costs:** runway $400/tile, taxiway $120, stand $1,500. Demolishing refunds 50%. Tiles an aircraft is going to use cannot be demolished.
- **Starting money:** $150,000. A small starter airport is given for free.

## Ideas for the historical version

- **1919 start:** a grass field. Grass runways are cheap but only small aircraft can use them; paved runways come later and cost more.
- Buildings unlocked by era: mail shed → small terminal → hangars → control tower → big terminals, jet bridges, security.
- Runway lighting, radio navigation, instrument landing appear with their eras (night and bad-weather flights).
- Old infrastructure becomes too small for new aircraft, pushing the player to modernize.

## Open questions

- Map size: is 64 × 64 (640 m) enough? Real jet runways are 2–4 km long, so later eras need a much bigger map.
- Runway direction: only straight lines in the grid, or also diagonals?
- Terrain: flat only, or hills, water and trees to clear?
