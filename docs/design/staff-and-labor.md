# Staff and labor

## Decided

- The airport's staff produce **labor**: a pool of work capacity per day. Staff are paid through salaries (see [economy.md](economy.md)).
- **Labor is shared** between automated tasks and research:
  - **Tasks the player does by hand cost no labor.** Example: when the player places a fuel order manually, it does not use labor.
  - **Automated tasks use labor.** Example: if the player sets fuel ordering to automatic, it uses part of the labor every day.
  - **Whatever labor is left goes to research** (the upgrade line, see [technology.md](technology.md)).
- So the player chooses between **comfort** (automate more, research slower) and **progress** (do more by hand, research faster).
- **More labor = hiring more staff.** Staff need a place to work: each staff building (e.g. office) has a **staff limit**. To hire more, the player must build more staff buildings.

## Operational work is implicit

The game is about **management**, not micromanagement. Day-to-day operational work is **implicit** and is **not** part of labor:

- Example: a baggage truck parks at the aircraft to load bags. The driver and the people loading are **implied**; the player never hires or manages them one by one.
- Mail, baggage and similar handling are not simulated in detail.
- Their cost shows up as **daily operating costs**: each vehicle has a daily operating cost, each building has a daily operating cost (see [economy.md](economy.md)).
- **Labor** (staff in staff buildings) is only for **automation and research**.

## Examples of tasks that can be manual or automated (ideas)

| Task | By hand | Automated |
|---|---|---|
| Fuel orders | Player orders fuel when stock is low | Ordered automatically, uses labor |
| Runway/taxiway maintenance | Player schedules repairs | Repaired automatically, uses labor |
| Stand assignment | Player assigns stands to flights | Assigned automatically, uses labor |

## Open questions

- How many staff per building, and how much labor per staff member?

- How is labor shown to the player (a number, a bar, a percentage)?
- Does each automated task have a fixed labor cost, or does it grow with airport size?
