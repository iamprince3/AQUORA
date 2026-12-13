# 08 · Engineering validation and results

**AQUORA engineering documentation** · Evidence date: 13 December 2026. “Pass” below is scoped to the stated implementation and procedure. Python model execution, native offline compilation and native HMI evidence are separate layers.

## 8.1 Repeatable Python execution

From [scada](../scada/), run the standard-library suite and model validation:

```powershell
python -B -m unittest discover -v
python -B validate_aquora.py
```

These commands were freshly run on Windows with Python 3.14.7 in an isolated source copy, without the original application database, CODESYS or equipment. The shared application, model, historian, dashboard and tests matched the local project after normalizing line endings. The script writes a CSV trace and JSON summary under its local validation output directory.

| Verification | Acceptance | Evidence and result |
|---|---|---|
| Ten model unit tests | Initialization, PI, bounds/balance, alarms/acknowledgement, stop/reset, manual and configuration guards | 10/10 pass, [console log](evidence/validation-unit-tests.txt) |
| Six historian unit tests | Sample cadence and nonduplication when paused, transition/acknowledgement order, reset retention, reopen and CSV | 6/6 pass, [console log](evidence/validation-unit-tests.txt) |
| Default PI reference | At 180 s within ±0.05 m, settles by 180 s through 300 s, downstream near 4 m, request bounded, residual < 10⁻⁶ m³ | Five checks pass; [reference CSV](evidence/validation-pi-reference.csv), [JSON summary](evidence/validation-summary.json) |
| Extended default automatic run | Alarm at 350.0 ± 0.11 s; bounded state and residual < 10⁻⁶ m³ through 1,000 s | Two pass; max residual 4.647 × 10⁻¹² m³ |
| Randomized manual flows | Finite bounded volumes, realized flows in range, residual < 10⁻⁶ m³ | Forty seeded trials × 1,000 steps; max residual 5.578 × 10⁻¹³ m³; fixed request per trial |
| Fault and acknowledgement | Combined mask 12; acknowledgement changes notification, not active condition; removal clears mask | Three checks pass; [advanced console log](evidence/validation-advanced-tests.txt) |

**Table 8-1.** Fresh run: 16/16 unit tests and 11/11 standalone checks. Overlapping suites do not imply 27 distinct requirements.

## 8.2 Measured Python reference trajectory

**Figure 8-1.** Regulated level, coincident downstream levels and PI inlet request from all 3,001 numeric rows (0–300 s, 0.1 s apart). The shaded band applies only to TK-101.

![TK-101 climbs from 1.0 to 2.618 m then settles near 2.50 m; unregulated downstream levels reach 4 m](figures/validation-pi-response.svg)

| Metric | Rerun value | Interpretation |
|---|---:|---|
| Peak TK-101 | 2.617900 m (58.8 simulated s) | Sampled maximum |
| Overshoot | 7.860% | (peak − 2.5) / (2.5 − 1.0) × 100; denominator is the step, not the target |
| Settling | 107.2 simulated s | First sample after last out-of-band sample, through 300 s only |
| TK-101 at 180 s | 2.505438 m | Absolute error about 0.005438 m |
| Maximum reference residual | 1.705 × 10⁻¹³ m³ | Compared with 10⁻⁶ m³ acceptance criterion |

**Table 8-2.** Independent Python values, not measured PLC or equipment performance. The extended run high-level alarm at 350.0 s is outside the graph's horizon.

**Figure 8-2.** Residual is on a 10⁻¹³ m³ scale. The much larger threshold is intentionally off-scale.

![Volume conservation residual near floating-point roundoff, peaking at 1.705e-13 cubic metres](figures/validation-mass-residual.svg)

## 8.3 Browser and native evidence

| Verification layer | Observed | Limit |
|---|---|---|
| Earlier isolated Chromium run | Automatic and normal tick; stop/configure/manual; fault injection, acknowledgement and clearance; history across reset/restart; both CSV exports; 390 px emulation | [Browser QA transcript](../testing/browser-rerun.txt). Not Firefox/Safari, physical phone, timed plant control or native HMI. |
| Native offline compiler | CODESYS V3.5 SP22 Patch 5: 0 errors, 2 duplicate write-action warnings; additional checks 0 errors | [Compiler transcript](../plc/documentation/offline-build.txt); offline build is not runtime testing. |
| Native development captures | [Automatic run](../assets/screenshots/17-hmi-automatic-run.webp), [PI monitor](../assets/screenshots/20-plc-pi-monitor-near-setpoint.webp), [high level](../assets/screenshots/21-plc-high-level-alarm.webp), [stop/reset](../assets/screenshots/22-hmi-stop-and-reset.webp) | Individual observed states, not a new integrated rerun or full native fault/transition test. |

**Table 8-3.** Evidence strength by execution surface. The [Python PI preview](../assets/runtime/automatic-pi-accelerated.webp) is accelerated; the [fault preview](../assets/runtime/fault-injection-and-acknowledgement.webp) holds frames for readability. Neither is a native PLC timing record.

## 8.4 Open engineering work

1. Record a matched CODESYS reference trajectory, including scan and clock basis, and compare level/effective flow with the Python CSV. Do not use the Python numbers as native acceptance limits without comparison.
2. Address the two duplicate write-action warnings and verify configuration inputs, navigation, fault transitions and acknowledgement end-to-end. Reconcile flow-indicator colors against numeric simulated flow.
3. Exercise time-varying requests, initial states, target tests and boundary conditions. The 40 fixed-request trials are not exhaustive controller or fault validation.
4. Physical instrumentation, treatment, safety PLC compliance and commissioning require separate supervised validation. None is claimed here.

See [the controller model](04-model-controller.md) for equations and implementation differences.
