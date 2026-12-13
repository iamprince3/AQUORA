# 03 · Virtual Instrumentation and Native HMI

**AQUORA · Operator reference · CODESYS simulation only**  
[Documentation contents](README.md) · [Native Structured Text](02-native-plc.md)

## 03.1 Signal dictionary

The engineering tags below follow the actual [Structured Text export](../plc/structured_text/PLC_PRG.st). Requested flow is a command, `DV` is realized volume during a scan, and FT process value is the corresponding realized average flow. Capacity or source limits can make these differ.

**Table 03-1. Native signal map**

| Tag / display | Source and variable chain | Range and interpretation |
| --- | --- | --- |
| LT101 · TK-101 / raw water | `TK101_Volume → TK101_Level → LT101_mA → LT101_Scaled` | 0–5 m (4–20 mA). `TK101_Percent` is the percent-height bar. `LT101_Scaled` feeds the controller on the next scan. |
| LT102 · TK-102 / treatment | `TK102_Volume → TK102_Level → LT102_mA → LT102_Scaled` | 0–5 m (4–20 mA); `TK102_Percent` is the percent-height bar. |
| LT103 · TK-103 / treated water | `TK103_Volume → TK103_Level → LT103_mA → LT103_Scaled` | 0–5 m (4–20 mA); `TK103_Percent` is the percent-height bar. |
| FT101 · P-101 / inlet | `Q_In → DV_In → FT101_PV → FT101_mA → FT101_Scaled`; `P101_Active = DV_In > 0` | 0–0.20 m³/s (4–20 mA). |
| FT102 · P-102 / first transfer | `Q_12 → DV_12 → FT102_PV → FT102_mA → FT102_Scaled`; `P102_Active = DV_12 > 0` | TK-101 to TK-102; 0–0.20 m³/s (4–20 mA). |
| FT104 · Transfer / second transfer | `Q_23 → DV_23 → FT104_PV → FT104_mA → FT104_Scaled`; `Transfer23_Active = DV_23 > 0` | TK-102 to TK-103; 0–0.20 m³/s (4–20 mA). **Tag is FT104, not FT103.** |
| FT103 · P-103 / outlet | `Q_Out → DV_Out → FT103_PV → FT103_mA → FT103_Scaled`; `P103_Active = DV_Out > 0` | TK-103 to outlet; 0–0.20 m³/s (4–20 mA). |
| PT101 · pressure | `PT101_PV → PT101_mA → PT101_Scaled` | 0–5 model pressure units; default 1.0 gives 7.2 mA. Synthetic, not computed from hydraulics; ST does not declare a pressure-unit string. |
| AIT101 · pH | `AIT101_PV → AIT101_mA → AIT101_Scaled` | 0–14 pH; default 7.0 gives 12.0 mA. Synthetic, not water chemistry. |
| Diagnostic feedback | `Diag_LT101_mA`, `Diag_FT101_PV` | Parallel diagnostic taps. Injection deliberately changes these only; the normal scaling and controller retain valid model signals. |

![Signal path from virtual process values through current encoding to validation and display](../docs/architecture/05-virtual-instrumentation.svg)

*Figure 03-1. Virtual current encoding and interpretation are in software. No transmitter, analog module or loop calibration was used.*

For a zero-based engineering span **Xmax** and process value **X**, encode **I = 4 + 16 × X/Xmax** mA and decode **Xscaled = Xmax × (I − 4)/16**. Examples: 1.00 m of a 5 m tank produces 7.20 mA; 0.060 m³/s of a 0.20 m³/s span produces 8.80 mA. The code tests each current against 4–20 mA and each round-trip difference against a strict 10⁻⁶ threshold. These are mathematical consistency checks, not proof of sensor calibration or accuracy. Pressure, pH, current and warning thresholds are model quantities.

## 03.2 Main native operator view

![Native Automatic simulation at 83.3 simulated seconds: TK-101 2.59 m, TK-102/TK-103 1.83 m](../assets/screenshots/17-hmi-automatic-run.webp)

*Figure 03-2. Actual AQUORA_HMI automatic-run screenshot. TK-101 reads 2.59 m near a 2.50 m setpoint at 83.3 simulated s. This is not a settling measurement. The running screenshot shows nonzero flows while pipe markers appear pale red.*

The top row displays system state, active mode, simulation clock and model-check status. Tanks show percentage fill, with separate engineering level readouts. Each pipe has a flow readout and colored marker. The controller row shows setpoint, process value, control error, output percent, integral and integral absolute error (IAE). The alarm mask and component flags can be inspected in a `PLC_PRG` watch; a full native alarm user interface is not established by the reviewed screenshots.

**Table 03-2. Visible control labels, intended result and evidence boundary**

| Visible control | Corresponding ST intent | What is known |
| --- | --- | --- |
| START / STOP | `Sim_Run := TRUE/FALSE` | RUNNING and STOPPED states appear in historical captures. Re-test the control wiring on the current native build. |
| RESET | Set `Sim_Reset` momentarily; reset takes precedence. | Reset capture shows 0.0 s, 1.00 m per tank and zero flow. A persistent reset blocks motion; make sure it returns false before restart. |
| AUTO MODE / MANUAL MODE | Set `Auto_Mode` true/false. | Auto active was captured; the ST state machine preserves the active state until stop. A full native manual click-through is not evidenced. |
| PID ON/OFF | Toggle `PID_Enable`. | PI activity is visible during Auto; explicit toggle transitions are not covered by the provided runtime evidence. |
| CONFIGURATION | Intended navigation to `AQUORA_CONTROL`. | The layout exists. End-to-end navigation and numeric writes were not confirmed; do not assume the buttons are validated. |

The control intent above refers to program behavior; verification of the native project's exact input-action wiring is pending where noted. Do not use the colors alone: a [stopped/reset capture](../assets/screenshots/22-hmi-stop-and-reset.webp) shows green pipe markers with zero flow. Until the display mapping is checked, use measured flow, state text and the corresponding `P*_Active`/transfer watch signals.

## 03.3 Configuration view and supervised simulation procedure

![Native AQUORA_CONTROL editor layout showing controller and manual flow fields](../assets/screenshots/15-hmi-configuration-parameter-layout.webp)

*Figure 03-3. Observed configuration editor layout, not a successful numeric-write test.*

**Table 03-3. Configuration fields and model defaults**

| UI label or parameter | ST variable | Default / behavior |
| --- | --- | --- |
| Setpoint | `PID_Setpoint` | 2.50 m; active value limited to 0.50–4.50 m. |
| Proportional, integral, derivative gains | `PID_Kp`, `PID_Ki`, `PID_Kd` | 0.16, 0.0032, 0.0. These are research settings; HMI write validation and independent gain-sensitivity tests are not established. |
| Inlet, Transfer 1, Transfer 2, Outlet | `Manual_Q_In`, `Manual_Q_12`, `Manual_Q_23`, `Manual_Q_Out` | Each starts at 0, with applied command limited to 0–0.20 m³/s. |
| Automatic profile (program variables) | `Auto_Q_In`, `Auto_Q_12`, `Auto_Q_23`, `Auto_Q_Out` | Nominal 0.10/0.06/0.04/0.02 m³/s; 0.10 m³/s inlet applies only when PID is off. |

1. Open a writable copy of the [native project](../plc/native/AQUORA.project) in the matching CODESYS release. Inspect the task interval and simulation target, then build. If the IDE offers a gateway or hardware target, do not select it.
2. Select **Online → Simulation** and confirm the simulator indicator **before** login. Open the native visualization and keep the `PLC_PRG` watch visible to confirm command writes. Run the simulated application; its PLC task can be RUN while AQUORA's simulated process is still STOPPED.
3. Establish a repeatable baseline using STOP and RESET, verify three 1.00 m levels, zero flow and zero elapsed time. Explicitly clear both diagnostic injection booleans before comparing runs. Confirm `Sim_Run=FALSE` so the start interlock re-arms.
4. For nominal Auto, select Auto and verify the mode request in the watch, use a 2.50 m setpoint with nominal gains and enable PID. Start the simulated plant and check active mode, measured flows, levels and model status. Record native evidence rather than substituting results from the Python graph.
5. For switching, STOP before requesting Manual. Confirm the selected mode and four chosen commands while stopped; start and observe realized PLC watch values. Mode requests during a run should be treated as pending, not immediate. If a configuration field does not write, log it as a failed HMI check; validate ST intent separately in Simulation using watch values without overriding the physical-output model.
6. For diagnostics, use `Inject_LT101_Fault` or `Inject_Flow_Fault` only in the simulator. Use sufficient measured inlet flow for the flow mismatch criterion. Observe the individual condition and mask, write a momentary `Alarm_Acknowledge` in the simulation watch if needed, and verify acknowledgment does not clear an active condition. Remove the injection and verify clearance. These are **reproduction steps**, not a claim that native injected transitions were already tested.
7. Stop AQUORA, stop the simulated application when done, and log out. Do not expose the visualization to a real controller, physical pumps or a public network.

### Troubleshooting native behavior

- **Controller output is 0 or simulation time is not advancing:** verify STOP/RESET interlock, state, `PID_Enable` and that the CODESYS simulation application itself is RUN.
- **Mode change does not take effect:** check `Mode_Change_Pending`, stop, verify `Auto_Mode`, then restart.
- **Color disagrees with flow:** trust measurement and the ST watch; the current screenshot states disagree with the intended operator color convention.
- **Configuration navigation or edited value does not take effect:** record the input action and the watch value. The [offline build](../plc/documentation/offline-build.txt) reports two duplicate write-variable warnings; the repository does not claim they were fixed.
- **C0184 after visualization changes:** a historical capture shows that an online change required a full download. If reproducing, only allow a full download when the confirmed target is the local CODESYS simulator, never physical equipment.
- **Later high-level alarm:** only TK-101 is regulated. Positive downstream net flows can fill TK-102 or TK-103 even while TK-101 tracks target. Check fractions and identifiers rather than assuming a control failure.

The [original screenshot gallery](../assets/screenshots/README.md) retains both successful states and unresolved development observations.

