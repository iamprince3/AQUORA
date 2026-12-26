# AQUORA screenshot evidence

24 unique development captures, grouped by the feature or milestone shown. Browser chrome or pixels outside the development window were trimmed from three captures. Static captures document observed states, not end-to-end verification.

[Return to the project README](../../README.md)

## PLC development

| Evidence | Observation |
| --- | --- |
| [01 · Plc structured text workspace](01-plc-structured-text-workspace.webp) | Initial CODESYS Structured Text workspace; empty program. |
| [02 · Plc watchdog initial configuration](02-plc-watchdog-initial-configuration.webp) | Watchdog time rejected during initial task configuration. |
| [03 · Plc watchdog troubleshooting](03-plc-watchdog-troubleshooting.webp) | Watchdog error persisted after a second attempted setting. |
| [04 · Plc single tank running](04-plc-single-tank-running.webp) | Single tank running: approximately 1.309 m and 0.03 m/s level rate. |
| [05 · Plc three tank mass balance](05-plc-three-tank-mass-balance.webp) | Three-tank calculation: Balance_OK TRUE; time mismatch requires reset. |

## HMI development

| Evidence | Observation |
| --- | --- |
| [06 · Hmi initial bar displays](06-hmi-initial-bar-displays.webp) | Initial HMI: horizontal fill direction and duplicate third title. |
| [07 · Hmi bar resizing trial](07-hmi-bar-resizing-trial.webp) | Bar resizing trial: height and width had been interchanged. |
| [08 · Hmi bar variable mapping](08-hmi-bar-variable-mapping.webp) | Properties view shows horizontal orientation and TK101 variable mapping. |
| [09 · Hmi first vertical display](09-hmi-first-vertical-display.webp) | First vertical bar working; second remains horizontal. |
| [10 · Hmi three vertical displays](10-hmi-three-vertical-displays.webp) | Three vertical displays in editor; title/alignment refinements remain. |
| [11 · Hmi pipeline layout](11-hmi-pipeline-layout.webp) | Pipeline layout iteration, before flow indicators. |
| [12 · Hmi flow indicators download required](12-hmi-flow-indicators-download-required.webp) | Four flow indicators and numeric boxes; C0184 requires full download. |
| [13 · Hmi simulation after download](13-hmi-simulation-after-download.webp) | Simulation RUN after download; 0 errors and warnings at this stage. |
| [14 · Hmi configuration first column](14-hmi-configuration-first-column.webp) | Configuration page with the left PID column under construction. |
| [15 · Hmi configuration parameter layout](15-hmi-configuration-parameter-layout.webp) | Configuration layout with both parameter columns; input actions not verified. |

## Simulation evidence

| Evidence | Observation |
| --- | --- |
| [16 · Hmi automatic startup](16-hmi-automatic-startup.webp) | Automatic run at 4.4 s, saturated output, model check required; 3 warnings. |
| [17 · Hmi automatic run](17-hmi-automatic-run.webp) | Native HMI automatic simulation: 83.3 simulated s; TK-101 at 2.59 m; model check green. |
| [18 · Plc high tank levels](18-plc-high-tank-levels.webp) | 353.6 s watch snapshot: TK-102 and TK-103 exceed 90%; automatic state 10. |
| [19 · Plc flow and instrumentation](19-plc-flow-and-instrumentation.webp) | Flow and volume monitoring: Balance_OK and Instruments_OK TRUE. |
| [20 · Plc pi monitor near setpoint](20-plc-pi-monitor-near-setpoint.webp) | PI monitor: process value near 2.50 m, PID_At_Setpoint TRUE. |
| [21 · Plc high level alarm](21-plc-high-level-alarm.webp) | High-level alarm bit 1; last event near 350 s; count 1. |
| [22 · Hmi stop and reset](22-hmi-stop-and-reset.webp) | Stopped/reset view at 0 s; levels 1.00 m, flows zero; indicator colour issue. |

## Python dashboard

| Evidence | Observation |
| --- | --- |
| [23 · Scada browser process overview](23-scada-browser-process-overview.webp) | Independent Python dashboard running locally at 49 s. |
| [24 · Scada browser trends and diagnostics](24-scada-browser-trends-and-diagnostics.webp) | Python trend graph, diagnostic lab and virtual instrumentation at 67 s. |


## Additional historical Python SCADA capture sequence

[Eight genuine Windows-local browser captures](historical-python-scada/README.md): idle, running, trends, virtual instrumentation, configuration, active virtual faults, acknowledgement and historical archive. These supplement the original 24 development captures and the separate six runtime images.
