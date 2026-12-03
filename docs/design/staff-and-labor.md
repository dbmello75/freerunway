# Staff and labor

## Decided

- The airport's staff produce **labor**: a pool of work capacity per day. Staff are paid through salaries (see [economy.md](economy.md)).
- **Labor is shared** between automated tasks and research:
  - **Tasks the player does by hand cost no labor.** Example: when the player places a fuel order manually, it does not use labor.
  - **Automated tasks use labor.** Example: if the player sets fuel ordering to automatic, it uses part of the labor every day.
  - **Whatever labor is left goes to research** (the upgrade line, see [technology.md](technology.md)).
- So the player chooses between **comfort** (automate more, research slower) and **progress** (do more by hand, research faster).

## Examples of tasks that can be manual or automated (ideas)

| Task | By hand | Automated |
|---|---|---|
| Fuel orders | Player orders fuel when stock is low | Ordered automatically, uses labor |
| Runway/taxiway maintenance | Player schedules repairs | Repaired automatically, uses labor |
| Stand assignment | Player assigns stands to flights | Assigned automatically, uses labor |
| Mail sorting | — | Always uses labor? |

## Open questions

- How is labor shown to the player (a number, a bar, a percentage)?
- How does the player get more labor: hiring more staff (more salary)? Training? Buildings (e.g. offices)?
- Do some tasks always need labor (e.g. handling mail and baggage), or is everything a manual/automated choice?
- Does each automated task have a fixed labor cost, or does it grow with airport size?
