# Release verification

These are separate evidence streams:

| Scope | Evidence |
| --- | --- |
| Python model and historian units | [Windows rerun output](unit-test-rerun.txt) |
| Numerical process and PI checks | [Windows rerun output](advanced-validation-rerun.txt) · [machine-readable summary](validation-summary.json) |
| Browser controls, historian and CSV | [Chromium/Playwright verification](browser-rerun.txt) |
| CODESYS tooling | See the native project notes under [plc/](../plc/). Build verification is not runtime verification. |

The Python validation script regenerates the complete reference trace for 0–300 simulated seconds and its summary in `scada/validation/`. Unit tests and numerical validation do not require external hardware or a running service.
