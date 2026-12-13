# 01 · System architecture

AQUORA models water transferred between three virtual tanks. It demonstrates discrete volume balance, upstream level control, operator visualization, virtual instruments, alarm handling and experiment archives. **CODESYS and Python are separate implementations.** They share the process concept, not a network connection, signal, database or time base.

![Two independent data paths: native CODESYS cyclic program and HMI; local browser, Python model and SQLite.](figures/01-system-boundaries.svg)

*Figure 1.1 — The dashed middle line marks a separation, not a live communication link.*

## 1.1 · Process chain and source of truth

The common topology is **inlet → TK-101 → TK-102 → TK-103 → outlet**. TK-101 is the controlled process variable; downstream tanks respond to flow transfers without independent level regulation. Default experiments start at 1 m per tank. Flow requests are bounded by source volume and receiving capacity. Control commands and realized model transfers are separate quantities.

| ID | Subsystem | Authoritative evidence |
| --- | --- | --- |
| P1 | Flow, volume and level calculations | [Native ST](../plc/structured_text/PLC_PRG.st), [Python model](../scada/model.py) |
| P2 | Run, modes, reset and controller | Native ST, [Python action handler](../scada/app.py) |
| P3 | CODESYS visualization | [Native project](../plc/native/AQUORA.project), selected [development captures](../assets/screenshots/README.md) |
| P4 | Browser controls and trends | [Local dashboard](../scada/dashboard.html) served by Python |
| P5 | Experiment history and CSV | [Python historian](../scada/historian.py); not part of CODESYS |

*Table 1.1 — Architectural components and evidence sources.*

## 1.2 · Native CODESYS path

MainTask invokes PLC_PRG at 100 ms; a separate visualization task is also set to 100 ms. Within a scan, mode and controller calculations precede bounded tank updates, scaling, display state and diagnostics. The native controller reads the previously scaled value at its source-order point. WebVisu and TargetVisu entries prove the visualization configuration exists, not that a remote HMI is deployed. The project source, PLCopen XML and extracted ST were reconciled; offline compilation never substitutes for a native runtime test.

## 1.3 · Independent Python path

A single browser tab calls an HTTP service bound to loopback. While the virtual model is running, one tick request advances ten 0.10 s model steps. Responses return current state as JSON; the page draws tank, status and trend views. LoggedTwin writes samples and events to a local SQLite file. Archived runs and CSV exports are served by Python, never read from the native PLC. Browser tick timing is not a wall-clock or real-time control guarantee; the service has no multi-user authentication.

## 1.4 · Evaluable boundaries

The native source is supported by a documented offline compile and selected historical screen evidence. Python has its own numerical, unit and browser verification. Neither track establishes physical I/O, hydraulics or water chemistry, plant commissioning, certified alarms, treatment performance or safety.

See [native PLC](02-native-plc.md), [mathematical model](04-model-controller.md) and [validation](08-validation.md).
