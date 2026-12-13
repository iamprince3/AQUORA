# 02 · Native PLC and Structured Text

**AQUORA · Engineering reference · Native CODESYS simulation**  
[Documentation contents](README.md) · [Instrumentation and HMI](03-instrumentation-hmi.md)

## 02.1 Sources, project structure and build baseline

The [native project](../plc/native/AQUORA.project) is authoritative for the visualization and device setup. The [PLCopen XML](../plc/structured_text/AQUORA.plcopen.xml) is the actual IDE export; [PLC_PRG.st](../plc/structured_text/PLC_PRG.st) is the complete extracted declaration and implementation, not re-created source. The current saved native project and GitHub binary had the same SHA-256 during review:

`965950ad8385dedf67aa995076396c8da15032f921a8c205b6c225fc0133cb50`

CODESYS Development System V3.5 SP22 Patch 5 (3.5.22.50) opened a copy for independent [offline compilation](../plc/documentation/offline-build.txt): **0 errors, 2 warnings** for duplicate write-variable input actions, and **0 additional-code-check errors**. This does not prove the associated buttons work in runtime.

**Table 02-1. Native project objects and their roles**

| Project object | Role / observed configuration |
| --- | --- |
| `Device → PLC Logic → Application → PLC_PRG` | Single Structured Text program containing state, model, instrumentation and diagnostics. |
| `Task Configuration → MainTask` | Cyclic, 100 ms; calls `PLC_PRG`. Keep model step `Delta_Time = 0.1 s` consistent with this setting. |
| `Task Configuration → VISU_TASK` | Configured 100 ms; visualization remains separate from control scan logic. |
| `AQUORA_HMI`, `AQUORA_CONTROL` | Main operator view and configuration view. |
| `Visualization Manager` | Project has WebVisu and TargetVisu entries; no external endpoint or deployment is claimed. |

## 02.2 Declarations and initialization

**Table 02-2. Program-local variable groups in the complete ST export**

| ST lines | Group | Key variables and initialization |
| --- | --- | --- |
| 1–19 | Command, state and clock | Booleans `Sim_Run=FALSE`, `Sim_Reset=FALSE`, `Auto_Mode=TRUE`, `Run_Armed=TRUE`; INT `State=0`; LREAL `Delta_Time=0.1`, `Simulation_Time=0`. |
| 21–69 | Tanks, flow and indicators | LREAL area 2 m², height 5 m, capacity 10 m³; each tank starts at 2 m³, 1 m and 20%; automatic requests 0.10/0.06/0.04/0.02 m³/s; manual commands and transferred volumes initially zero. |
| 71–129 | Mass balance and virtual instrument chain | LREAL `Total_Volume` and `Expected_Volume` start at 6 m³; measured flow, current, scaled engineering value and range are separate; `Scaling_Tolerance=1e-6`. |
| 131–170 | Controller and HMI | PID enabled by default but active only in Auto; setpoint 2.5 m; gains 0.16/0.0032/0, 0.20 m³/s initial maximum and ±0.05 m tracking tolerance; HMI status strings are derived outputs. |
| 171–212 | Diagnostics and management | Injection booleans false; thresholds 90% high, 10% low, flow error >0.01 m³/s, PID error >0.20 m after ≥180 simulated seconds; UDINT event count, WORD masks, LREAL event time. |

Physical ranges are retained as model parameters, not claims of actual field instrumentation. The source has no physical I/O addresses in these declarations.

## 02.3 Scan sequence

![Native execution sequence from input state to model, virtual sensors and alarms](../docs/architecture/03-plc-task-sequence.svg)

*Figure 02-1. Native cyclic execution. The extracted ST is the authority for the detailed order below.*

**Table 02-3. Complete execution map**

| ST lines | Block | Data flow / execution result |
| --- | --- | --- |
| 217–268 | Recompute capacity; state machine | Reset has priority. STOP (run request false) puts the plant in IDLE and re-arms entry. A rising/reasserted run request enters Auto or Manual only if armed. |
| 271–397 | Controller | Clamp setpoint 0.5–4.5 m; sample previous-scan `LT101_Scaled`; calculate P, I, D, anti-windup, output clamp and active-controller IAE. |
| 400–447 | Command selection | Auto uses controller output if enabled and fixed inlet otherwise. Clamp automatic and manual flow commands; zero all commands in IDLE. |
| 450–511 | Digital twin | Evaluate requested transfer volumes from pre-update volumes; enforce available source volume and receiving capacity, then update three stored volumes and running clock. Reset restores 2 m³ in each tank and zeroes accumulated inlet/outlet/clock. |
| 514–553 | Indicators, levels and conservation | Derive four equipment/transfer states from nonzero realized transfers. Recalculate levels and percentages; compare actual versus expected total volume. |
| 555–623 | Virtual instruments | Derive real transferred volume per step divided by step time; encode levels, flows and synthetic pressure/pH as currents. Check all normal currents are within 4–20 mA inclusive. |
| 626–695 | Scaling, performance and model validity | Decode currents; compare round trips with model values. Track current-scan setpoint proximity. Set `Model_OK = Balance_OK AND Instruments_OK AND Scaling_OK`. |
| 697–724 | Status text | Publish RUNNING/STOPPED, AUTOMATIC/MANUAL/IDLE and VALIDATED/CHECK REQUIRED labels. These are engineering checks, not safety approval. |
| 731–804 | Diagnostic acquisition and conditions | Inject failure into separate diagnostic taps, evaluate level/sensor/flow/model/tracking conditions, and accumulate active controller time. |
| 807–897 | Bitmask, event memory and annunciation | Assemble `Alarm_Mask`; find newly set bits; handle reset/acknowledge; retain last alarm time/count and derive status. |

**State behavior.** State `0` is stopped, `10` automatic and `20` manual. A mode request during operation raises `Mode_Change_Pending` without changing the live state; stop, select, restart. A reset clears `Run_Armed`, so removing reset with `Sim_Run` still true does not restart; the program must see run false before the next start. A normal stop zeroes transfers and leaves stored volumes and elapsed time unchanged. A reset restores initial volumes and clears totals/counters; it does not overwrite operator-entered setpoint, gains or the injection booleans in this ST file. Check those values explicitly before a reference run.

## 02.4 Native controller and alarm logic

The virtual inlet controller is PID-capable but behaves as **PI at the default derivative gain of zero**. The error uses the previous scan's scaled level because the controller executes before the current scan's tank and measurement updates. Its bias is the clamped automatic first-transfer request. Derivative, if enabled, is on measurement, not error; conditional integration prevents integrator growth against saturation. Output command and realized inlet can differ at a tank boundary. The setpoint flag instead compares the *current* scaled measurement with the active setpoint. Reaching that band once does not establish settling. PID inactive clears P/I/D and output but leaves cumulative IAE until reset.

**Table 02-4. Native diagnostic map by bit position**

| Bit (decimal value) | Set condition |
| --- | --- |
| 0 (1) | Any tank is at or above 90%. |
| 1 (2) | Any tank is at or below 10%. |
| 2 (4) | Diagnostic LT101 current is below 3.8 mA or above 20.5 mA. |
| 3 (8) | System running and `abs(FT101_Scaled − Diag_FT101_PV) > 0.01 m³/s`. |
| 4 (16) | `Model_OK` is false. |
| 5 (32) | PID active for at least 180 simulated seconds and current-scan absolute level error exceeds 0.20 m. |

The LT101 injection supplies 0 mA to `Diag_LT101_mA`, and the flow injection supplies 0 to `Diag_FT101_PV`. The normal signals, feedback controller and plant are not directly overwritten by these injected values. `Alarm_New_Mask = Alarm_Mask AND NOT Alarm_Previous_Mask`; the event counter increases once per scan containing one or more new bits. Acknowledge clears the unacknowledged latch, not the alarm condition; if a new bit arrives in the same scan, it reasserts the latch. This logic does not trip pumps or implement an equipment safety system. Reset clears counter/history fields and the previous-mask baseline but an active condition can still appear again. No non-volatile native event historian is documented.

## 02.5 Evidence limits and open items

- Historical captures show native Automatic, stop/reset, instrumentation near normal, and one high-level alarm. They are **snapshots**, not full trace or timing validation. Do not transfer quantitative benchmark results from Python to the native controller.
- Two HMI input-action warnings remain. Repeat the click-through, numeric-input and mode/rearm tests before calling the visualization fully verified. Color-state consistency requires correction or re-verification.
- Do not infer fail-safe behavior, loop tuning robustness with nonzero derivative, equipment control, operational cybersecurity or industrial deployment from the compiler or screenshots. The project is software-only; use the [native HMI operation guide](03-instrumentation-hmi.md) rather than a real controller.

