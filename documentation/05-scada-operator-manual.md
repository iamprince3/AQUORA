# 05 · Python SCADA-style dashboard operator manual

[Documentation contents](README.md) · [Historian and API](06-historian-api.md) · [Python dashboard source](../scada/dashboard.html)

This browser dashboard runs an **independent Python simulation**. It does not connect to, read, write, or supervise the native CODESYS application. All operator actions affect virtual data only. TK-101, TK-102 and TK-103 represent raw, treatment and treated-water stages in the UI; they are not a water chemistry model.

## 05.1 Start an experiment

1. Open a terminal in the repository’s `scada` directory and run `python app.py`. Open `http://127.0.0.1:8765/` in a single browser tab. Leave the server terminal running and use **Ctrl+C** there to stop the process.
2. Confirm the header reads **INDEPENDENT PYTHON MODEL · NO PLC CONNECTION**. A fresh experiment is stopped, with all three levels at **1.00 m**, zero flows, **Automatic** selected, **2.5 m** setpoint, and PI feedback selected. The top Mode card says **Idle** while stopped even though the configured mode is retained.
3. For the default experiment, click **Start**. Observe the three tank level bars, actual constrained flows, simulated seconds, numerical-check indication, PI output and alarm mask. The green flow dot denotes realized flow above zero, not a command or hardware confirmation.
4. Click **Stop** to freeze simulated time and levels, zero realized flows and clear the PI output/integral counters. This is not a reset: the same experiment and stored history remain. A later start continues from the retained tank volumes.
5. Use **Reset experiment** to create a new run and restore default configuration, process state and live trend. Previously stored experiments remain selectable. Read [06 · Historian and API](06-historian-api.md) for data lifecycle.

![Automatic simulation with the three tanks, flow values and PI dashboard](../assets/runtime/01-automatic-pi-dashboard.png)

*Figure 05-1. Genuine isolated-browser capture of Automatic mode. A changing level or flow is virtual, not sensor or actuator feedback from equipment.*

## 05.2 Configure operating mode

Stop before changing settings. Select the mode, enter all requested values, click **Apply settings**, then click **Start**. The configuration section and the status cards display different concepts: the form shows setup; the cards show the active runtime state.

| Control | Input / expected behavior |
| --- | --- |
| Mode | Exactly **Automatic** or **Manual**. |
| Setpoint | **0.5–4.5 m**, inclusive. The interface offers **0.1 m** increments. |
| Enable PI feedback | Used only in Automatic. Fixed gains: Kp = 0.16, Ki = 0.0032, Kd = 0. |
| Automatic with PI enabled | Closed-loop inlet for TK-101 only, clamped to 0–0.20 m³/s. Transfer 1, Transfer 2 and outlet requests are 0.06, 0.04 and 0.02 m³/s. |
| Automatic with PI disabled | Open-loop requests for inlet, Transfer 1, Transfer 2 and outlet are respectively 0.10, 0.06, 0.04 and 0.02 m³/s. |
| Manual | Provide all four flow requests in order: **Inlet**, **Transfer 1**, **Transfer 2**, **Outlet**. Each must be **0–0.20 m³/s**, inclusive. The form offers **0.01 m³/s** increments. The PI checkbox does not regulate Manual mode. |

*Table 05-1. Browser input limits and commanded flow conventions. Server validation enforces ranges, not the form increment.*

The tank model restricts realized flow by source inventory and destination headroom. A smaller displayed flow than the request can therefore be expected near a tank limit. For a simple manual exercise, stop, set Manual, enter **0.08, 0.05, 0.04, 0.02 m³/s**, apply, and then start. Record the elapsed **simulated** time and actual flow values. This is an example configuration, not an independently measured benchmark.

![Running dashboard in Manual mode](../assets/runtime/02-manual-mode.png)

*Figure 05-2. Genuine browser capture showing Manual operation with a nonzero inlet.*

## 05.3 Read trends, indicators and synthetic instruments

- **Process overview:** tank bars are labelled TK-101 through TK-103. Full scale is 5 m; 1 m corresponds to 20% level. All pipe values show realized flow in m³/s.
- **Live simulated level trends:** traces show the three levels and a dashed setpoint, up to the most recent 600 one-second snapshots. While running, each accepted dashboard tick advances ten 0.1 s model steps. The browser normally submits a tick about once per wall-clock second, but throttling, network/CPU delays and overlapping requests can change that cadence. Keep one active tab; another tab can advance the same process.
- **Numerical instrumentation:** volume residual (m³), setpoint error (m), IAE (m·s), three synthetic LT currents, four synthetic FT currents, and fixed PT101/AIT101 values. The rendered FT order is FT101, FT102, **FT104**, **FT103**. FT104 is Transfer 2, FT103 is outlet; the label order is the flow-path order. PT101 = 7.2 mA and AIT101 = 12.0 mA are illustrative constants. Numerical PASS concerns storage bounds and volume balance; it is not a safety/plant approval.
- **PI output:** percent of the 0.20 m³/s PI inlet-request limit. It is not pump speed or measured flow. Outside active PI operation, the card shows zero even when a manual or open-loop inlet request is nonzero.

[Animated Automatic PI run (WebP)](../assets/runtime/automatic-pi-accelerated.webp) · [Mobile-width browser capture](../assets/runtime/06-mobile-dashboard.png)

*Figure 05-3. The animation uses genuine browser frames with accelerated simulation stepping. It is not a wall-clock playback or a native CODESYS recording.*

## 05.4 Run a fault and acknowledgement exercise

1. Start an experiment with a positive realized inlet above **0.01 m³/s** to exercise flow feedback. In **04 / Diagnostic laboratory**, select **Inject synthetic level signal fault**, then **Inject synthetic flow-feedback fault**. Wait for the first request to update the page before clicking again.
2. Look for both corresponding rows to become **ACTIVE**. Their masks are 4 and 8; combined, they contribute **12**, possibly alongside independent level alarms. Low-level detection is inclusive at 10%, and high-level detection is inclusive at 90%.
3. Click **Acknowledge alarms**. The UI switches the acknowledgement state to **Acknowledged / none**, but active conditions and their bits remain. The live **New-alarm scans** count is a count of evaluations with newly raised bits, not a cumulative tally of individual alarms. Acknowledgement is not an interlock, reset or clearance.
4. Uncheck the injected conditions separately. Their active bits should clear; any other genuinely active model alarms remain. Find the corresponding ALARM_CHANGE and ACK records in the historian. In this Python version fault injection changes diagnostics, not a physical device or signal calibration.

![Two injected faults are active in the dashboard](../assets/runtime/03-injected-alarms.png)

*Figure 05-4. Genuine browser capture with both virtual injections active; see [acknowledged alarm screenshot](../assets/runtime/04-alarm-acknowledged.png) and [fault and acknowledgement animation](../assets/runtime/fault-injection-and-acknowledgement.webp).*

## 05.5 Review and export an experiment

1. In **06 / Persistent experiment historian**, select **Refresh experiments** or choose a saved **Experiment ID · UTC creation time** in the list.
2. Review total sample/event counts and the archived trends. The chart shows up to **600 latest samples** in time order, while the archive list shows up to **12 latest events**; these are display limits, not CSV export limits.
3. Click **Download samples CSV** or **Download events CSV**. The browser suggests `AQUORA_<run>_samples.csv` or `AQUORA_<run>_events.csv`. CSV rows include both simulated time and recorded UTC timestamps. Confirm the chosen run before sharing data; local history is not part of the source release.

![Persistent experiment archive showing stored trends](../assets/runtime/05-historian-archive.png)

*Figure 05-5. Genuine archived trend and event-list capture. The active browser trend and selected archive can display different experiments.*

## 05.6 Operator troubleshooting

| Symptom | Check |
| --- | --- |
| Page does not open | Keep the Python process running and use the exact loopback address and port. Inspect the server terminal for bind failures or missing permissions. Do not expose this server to the network. |
| Controls are accepted but time stays still | The model has to be RUNNING; return to the one active browser tab and watch simulated time. Starting the API alone does not start simulation or create a periodic model clock. |
| Settings have no effect | Stop before applying; confirm all four flows and the setpoint are in range; look for validation text beneath the process chart. Confirm Apply settings completed before Start. |
| Flow feedback fault will not appear | Confirm the model is running and realized inlet exceeds 0.01 m³/s. An active checkbox alone does not set that alarm bit. |
| An alarm stays active after acknowledgement | This is intentional. Clear the virtual cause separately; acknowledgement only clears the notification flag. |
| History appears stale | Refresh the experiment list and verify that the intended run is selected. Archive content refreshes approximately every five seconds; flow settings and archive choice are independent. |

*Table 05-2. Local troubleshooting; no industrial deployment or safety instructions are implied.*

No authenticated multi-user operation, background simulation clock, calibrated signals, live PLC link, or internet deployment support is implemented. See [source-level endpoint behavior](06-historian-api.md) and [browser test evidence](../testing/browser-rerun.txt).
