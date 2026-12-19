# AQUORA: development and evidence

## From process model to documented operation

| Step | Decision | Evidence |
|---|---|---|
| Define the process | Split inlet, two intertank transfers and outlet across three virtual storage states; test the volume balance before tuning. | [System architecture](../../docs/architecture/01-system-architecture.svg) |
| Implement native control | Map simulated signals into the cyclic CODESYS task and develop the native operator view. | [Native automatic-run snapshot](../../assets/screenshots/17-hmi-automatic-run.webp) |
| Run repeatable comparisons | Use an independent Python model for setpoint tracking, bounds, stress tests and alarm experiments; retain results with scope. | [Validation](../../documentation/08-validation.md) |
| Make the run inspectable | Record operator states in browser captures, drive events into SQLite, and explain numeric evidence in the technical manual. | [Media and gallery](../../documentation/10-media-and-gallery.md) |

The published 107.2 simulated-second settling result is a Python experiment at a 2.5 m target, not a live PLC test. No new PLC or deployment validation was run for this presentation.
