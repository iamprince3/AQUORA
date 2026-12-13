# AQUORA · Engineering manual

**Intelligent Water Treatment & Process Control System**  
Documentation edition 1.0 · December 2026 · Project developer: Prince Kumar

AQUORA is a **software-only academic industrial automation prototype**. This manual describes virtual experiments, not physical commissioning, drinking-water treatment or a production plant.

**[Download the consolidated engineering manual (PDF)](AQUORA_Engineering_Manual.pdf)** · [Previous technical report (archive)](../docs/AQUORA_Technical_Report.pdf)

## Table of contents

| Chapter | Purpose |
| --- | --- |
| [01 · System architecture](01-architecture.md) | Physical boundary, process chain and separate data paths |
| [02 · Native PLC and Structured Text](02-native-plc.md) | Actual CODESYS task, scan, variables, states and source exports |
| [03 · Virtual instrumentation and native HMI](03-instrumentation-hmi.md) | Tag mapping, signal scaling, operator workflow and known bindings |
| [04 · Mathematical model and controller](04-model-controller.md) | Mass balance, transfer bounds, PI/PID, units and response |
| [05 · Python dashboard operation](05-scada-operator-manual.md) | Run, configure, observe, inject faults, acknowledge and export |
| [06 · SQLite historian and API](06-historian-api.md) | Exact schema, event semantics, local HTTP routes and CSV |
| [07 · Fault diagnostics](07-fault-diagnostics.md) | Mask, thresholds, acknowledgement and clearance |
| [08 · Engineering verification](08-validation.md) | Test cases, actual results, plots, logs and open checks |
| [09 · Install, configure and troubleshoot](09-install-config-troubleshoot.md) | Local setup for CODESYS and Python |
| [10 · Media and screenshot gallery](10-media-and-gallery.md) | Captioned authentic captures, animations and documentary preview |
| [11 · Limitations and roadmap](11-roadmap.md) | Open issues and concrete retest gates |

## Authoritative artifacts

- **Native:** [Original project](../plc/native/AQUORA.project), [PLCopen XML](../plc/structured_text/AQUORA.plcopen.xml), [ST extracted from export](../plc/structured_text/PLC_PRG.st), [offline build transcript](../plc/documentation/offline-build.txt). An ST/XML export is not a complete native HMI package.
- **Python:** [Source](../scada/), [genuine browser verification](../testing/browser-rerun.txt), and [fresh model results](08-validation.md). These do not validate a native runtime or physical device.
- **Media:** [Evidence guide](10-media-and-gallery.md) labels native development captures, verified Python runtime frames and editorial illustrations separately.

[Return to repository README](../README.md) · [Changelog](../CHANGELOG.md)
