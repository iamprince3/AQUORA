# 09 · Installation, configuration and troubleshooting

The native CODESYS and Python paths are independent. Neither requires the other to run.

## 9.1 · Python dashboard

Use a writable local clone or extracted source archive and Python 3. The release was checked on Windows with Python 3.14.7, using only the Python standard library.

```powershell
Set-Location scada
python -m unittest discover -v
python validate_aquora.py
python app.py
```

Open **http://127.0.0.1:8765/** in one browser tab. The process creates `scada/data/aquora.sqlite3` if absent. Stop it with Ctrl+C. The [operator guide](05-scada-operator-manual.md) describes setup and exports. Compare cases by resetting before applying each configuration and then starting from the same initial state; reset does not resume old process data.

## 9.2 · Native CODESYS simulation

1. Open a writable working copy of [AQUORA.project](../plc/native/AQUORA.project) using CODESYS V3.5 SP22 Patch 5 (3.5.22.50), with compatible device and visualization packages.
2. Inspect the tasks and program in the [native reference](02-native-plc.md). Build offline and check messages. The isolated reference build returned zero errors and two duplicate HMI write-action warnings.
3. Choose **Online → Simulation** before any login and confirm the virtual target. Do not use a gateway to real equipment. If changes require a full download, use only the virtual target and keep the result as new evidence.
4. Use the [native HMI and tag map](03-instrumentation-hmi.md). Unverified HMI bindings and navigation still need a controlled native retest.

| Symptom | Safe local check |
| --- | --- |
| Browser cannot connect | Confirm app.py is running and use loopback port 8765. If the port is occupied, identify its process before making changes. |
| Time advances unexpectedly | Close duplicate dashboard tabs. Virtual ticks are not real-time seconds. |
| Python settings rejected | Stop first, then apply. Setpoint 0.5–4.5 m; four finite manual flows each 0–0.20 m³/s. |
| Database cannot be written | Use a writable copy. Stop the app and back up existing data before moving or repairing it. |
| Archive view seems stale | Refresh experiment IDs and choose the run you want. Reset starts a new experiment without deleting archives. |
| CODESYS reports repeated input actions | Inspect the HMI object's input actions for duplicate writes; do not claim a clean UI test until resolved. |
| Native flow color appears wrong | Prefer numeric readouts and monitored tags. Historical captures include a known color-mapping issue. |
| Alarm remains active after ACK | Expected. Acknowledge marks the notification as seen; the underlying condition must clear separately. |

*Table 9.1 — Troubleshooting for the local simulators, not for plant equipment.*
