![AQUORA | Engineering case study](assets/showcase/cover.png)

[Watch the demo](documentation/media/aquora-engineering-documentary-preview.mp4) · [Read the technical report](documentation/AQUORA_Engineering_Manual.pdf) · [Browse source screenshots](documentation/10-media-and-gallery.md) · [Inspect validation](documentation/08-validation.md) · [Development process](assets/showcase/PROCESS.md)

[![Open the AQUORA demo](documentation/media/aquora-preview-poster.webp)](documentation/media/aquora-engineering-documentary-preview.mp4)

The MP4 is a silent edited preview with original editorial illustrations and an actual browser recording of the independent Python simulator. It is not native PLC footage.

[Restore the native project and verify checksums](RESTORE.md)

### Evidence at a glance

- Native CODESYS and independent Python branches.
- 2.5 m reference step; 107.2 simulated seconds to settle.
- No live connection between simulator and PLC.

<h1 align="center">AQUORA | Intelligent Water Treatment &amp; Process Control System</h1>

<p align="center">A three-tank control simulation that makes the process visible, from the first inlet command to the final historian record.</p>

<p align="center"><strong>CODESYS · Structured Text · Python · SQLite · Virtual HMI</strong></p>

[Engineering manual](documentation/README.md) · [Download consolidated PDF](documentation/AQUORA_Engineering_Manual.pdf) · [Start the simulator](#run-locally) · [Validation results](#engineering-validation) · [Screenshot gallery](documentation/10-media-and-gallery.md)

The [engineering documentation](documentation/README.md) includes annotated CODESYS Structured Text, virtual instrumentation and a native HMI guide, equations and controller validation, Python operator instructions, SQLite/API reference, fault diagnostics, and a development roadmap. The earlier [technical report](docs/AQUORA_Technical_Report.pdf) remains available as a baseline archive.

## What AQUORA demonstrates

AQUORA is Prince Kumar's **software-only academic industrial automation project**. It addresses a basic process-control problem: regulate the upstream tank level, account for water transferred between three virtual tanks, and give an operator enough evidence to explain a response or alarm. It includes a CODESYS Structured Text and native visualization track, and a separate Python simulator with a browser HMI and a local SQLite historian. **There is no live connection between the Python dashboard and CODESYS.**

| Part | Purpose |
| --- | --- |
| CODESYS PLC/HMI | Cyclic Structured Text execution, a three-tank visualization, mode and stop/reset views, PI monitoring, and development diagnostics. |
| Virtual process | Discrete volume balance, bounded flow and storage, and a setpoint for TK-101. The downstream tanks are not independently regulated. |
| Python SCADA-style dashboard | Simulated automatic/manual operation, virtual signal readings, histories, alarms, acknowledgement, and CSV exports. |
| SQLite historian | Separate experiments, timestamped samples and events, per-run trend data, and CSV exports. |

## Architecture and control

![AQUORA system architecture: CODESYS and Python run independently](docs/architecture/01-system-architecture.svg)

The process chain is inlet → TK-101 → TK-102 → TK-103 → outlet. The independent Python model updates each tank from its incoming minus outgoing volume at a **0.10 s simulated step**, with a **2 m²** area, **10 m³** capacity and **1 m** initial level per tank. Step transfers are constrained by available volume and receiving capacity. The balance check compares total tank storage with initial storage plus cumulative admitted inlet minus cumulative discharged outlet.

In automatic mode the Python model regulates **TK-101 only**. Its PI controller uses a 0.06 m³/s bias, Kp = 0.16, Ki = 0.0032 and conditional integration to avoid winding up against the request clamp (0–0.20 m³/s). Python auto mode without PI uses a fixed 0.10 m³/s inlet request; manual mode accepts four configured flow requests while stopped. The diagnostic mask separates level limits, injected sensor and flow faults, balance error and sustained PI tracking error. Acknowledgement marks the alarm as seen; it does **not** remove the active fault.

Virtual level and flow signals are scaled to **4–20 mA**. pH and pressure are synthetic fixed readings, not measurements or a chemistry model. The historian records each run's simulated time independently of the wall clock and exports samples or events as CSV.

See [all eight technical plates and modelling notes](docs/architecture/README.md) for process flow, PLC execution, controller feedback, signal scaling, alarms, and the local dashboard and historian.

## Screenshots and runtime evidence

### Native CODESYS

The screenshots below are original development captures. They show individual simulated states, not a continuous hardware or commissioning test.

| HMI automatic run | PLC high-level alarm |
| --- | --- |
| [![CODESYS HMI during an automatic run](assets/screenshots/17-hmi-automatic-run.webp)](assets/screenshots/17-hmi-automatic-run.webp) | [![CODESYS diagnostic display with a high-level alarm](assets/screenshots/21-plc-high-level-alarm.webp)](assets/screenshots/21-plc-high-level-alarm.webp) |
| Native visualization at 83.3 simulated seconds. | Diagnostic snapshot showing the high-level flag. |

### Independent Python dashboard

[![Accelerated recording of the AQUORA automatic PI dashboard](assets/runtime/automatic-pi-accelerated.webp)](assets/runtime/automatic-pi-accelerated.webp)

*Genuine browser frames from the running Python simulator. Time steps were accelerated for the preview; this is not real-time footage or a recording of the native PLC.*

[![Actual dashboard animation of two virtual faults and their acknowledgement](assets/runtime/fault-injection-and-acknowledgement.webp)](assets/runtime/fault-injection-and-acknowledgement.webp)

*The operator acknowledges the injected alarms without clearing their active fault bits.*

[Automatic dashboard still](assets/runtime/01-automatic-pi-dashboard.png) · [Manual mode](assets/runtime/02-manual-mode.png) · [Fault injection](assets/runtime/03-injected-alarms.png) · [Alarm acknowledged](assets/runtime/04-alarm-acknowledged.png) · [Historian](assets/runtime/05-historian-archive.png) · [Mobile view](assets/runtime/06-mobile-dashboard.png)

[Complete gallery: 24 development screenshots](assets/screenshots/README.md) · [Technical report (PDF)](docs/AQUORA_Technical_Report.pdf)

### Documentary and preview scope

See the [media and documentary notes](documentation/10-media-and-gallery.md) for reviewed footage, publication scope, captions and the full gallery. The embedded animations are genuine Python runtime excerpts. The native CODESYS evidence includes selected historical screenshots and an offline build, not a newly verified continuous native recording.

## Engineering validation

| Independent Python check | Release result |
| --- | --- |
| Automated model and historian tests | **16/16 passed** (10 model, 6 historian) |
| Advanced validation | **11/11 passed**, including **40** seeded scenarios and **40,000** simulated steps |
| TK-101, 1.0 m → 2.5 m reference | **2.617900 m** peak, **7.86%** overshoot relative to the 1.5 m change |
| Observed settling | **107.2 simulated seconds**, inside ±0.05 m for the rest of the 300 s observation |
| Level at 180 simulated seconds | **2.505438 m** |
| Extended automatic run | High-level alarm at **350 simulated seconds** while downstream tanks continue to fill |

These are **Python simulation measurements**, not timing measurements from a physical plant or a live PLC. See the [fresh validation runs, case table and response graphs](documentation/08-validation.md) and earlier [browser evidence](testing/browser-rerun.txt). The GitHub workflow tests Python only, not CODESYS.

## Run locally

The local dashboard uses Python 3 and its standard library. The release was verified on Windows with Python 3.14.7.

```powershell
Set-Location scada
python -m unittest discover -v
python validate_aquora.py
python app.py
```

Open **http://127.0.0.1:8765/** in one browser tab. Click **Start** to advance the virtual process. Use **Stop** before changing modes or setpoint, and use **Reset** for a new experiment. The UI advances simulated time; it is not a real-time clock. A fresh database is created under `scada/data/` on first start. Use Ctrl+C to stop the local service. Do not expose it to a network or connect it to equipment.

### Open the native CODESYS project

[Download AQUORA.project](plc/native/AQUORA.project) · [Read the CODESYS setup notes](plc/README.md) · [PLCopen XML](plc/structured_text/AQUORA.plcopen.xml) · [Extracted Structured Text](plc/structured_text/PLC_PRG.st)

The untouched project file was recovered from the author's Windows checkout. An isolated build using **CODESYS V3.5 SP22 Patch 5** returned **0 errors and 2 warnings** for duplicate HMI write-variable actions. Additional code checks returned **0 errors**. See the [offline build transcript](plc/documentation/offline-build.txt) and [native/Python comparison](plc/documentation/model-parity.md). No new native runtime or hardware test was performed.

## Known limitations and next steps

- Academic software prototype. No physical plant, water-quality process, hardware I/O, safety function, or industrial commissioning was validated.
- The Python and PLC implementations must not be treated as interchangeable. PLC evidence includes open warnings, an early model-check warning, and inverted flow-indicator colors in the captured HMI. Configuration input/navigation and individual native fault cases need a clean, repeatable retest.
- Future work: document the exact CODESYS device/library versions, capture native automatic/manual fault-and-acknowledgement tests, verify indicator mapping, and compare matched PLC/Python traces. A live bridge, water chemistry and production safety remain outside this release.

**Developer:** Prince Kumar · Electrical Engineering
**License:** [MIT for original software](LICENSE); [scope and third-party rights](LICENSE-SCOPE.md).
