# 07 · Fault diagnostics and alarm management

These alarms monitor the **virtual** process. They are informational, not safety interlocks or hardware protection. Each implementation calculates its own active mask.

| Bit | Value | Condition | Native CODESYS | Independent Python |
| --- | ---: | --- | --- | --- |
| 0 | 1 | High level | Any tank ≥90% at default settings. | Same default threshold. |
| 1 | 2 | Low level | Any tank ≤10% at default settings. | Same default threshold. |
| 2 | 4 | Level signal fault | Diagnostic LT101 <3.8 mA or >20.5 mA. Injection sets the diagnostic signal to 0 mA. | Explicit Boolean injection; it does not force displayed instrument current outside range. |
| 3 | 8 | Flow feedback fault | Running and absolute FT101 mismatch >0.01 m³/s. Fault injection makes diagnostic feedback zero. | Running, injection enabled and effective inlet >0.01 m³/s. |
| 4 | 16 | Model fault | Native NOT Model_OK. | Volume balance residual ≥10⁻⁶ m³. The Python storage-bounds check also contributes to the separate overall model flag. |
| 5 | 32 | Controller deviation | Controller active ≥180 simulated seconds and absolute error >0.20 m. | Automatic PI active ≥1,800 steps and absolute error >0.20 m. |

*Table 7.1 — Default diagnostic masks. Active bits combine by bitwise OR.*

![Alarm sequence from detection through acknowledgement and clearance.](figures/07-alarm-lifecycle.svg)

*Figure 7.1 — For both synthetic faults in Python, the mask stays at 12 after acknowledgement.*

## 7.1 · Detect, acknowledge and clear

The active mask represents currently present conditions. A new mask is current bits AND NOT previous bits. A nonzero new mask counts one rising-alarm event or scan, including when multiple bits rise together. Acknowledge marks a notification as seen and does not clear its condition. Resolve the virtual state or disable the test injection to clear active bits. Python records alarm mask changes and acknowledgement in SQLite; the native diagnostic variables and counters are not that historian.

For a Python exercise, start Automatic and wait for a positive inlet. Enable both synthetic faults: expect mask 12 if no other bits are active. Acknowledge: the unacknowledged indicator clears while mask remains 12. Turn off both injections and confirm those two bits disappear, even if another condition leaves the total mask nonzero. Compare with the [genuine animated sequence](../assets/runtime/fault-injection-and-acknowledgement.webp) and [browser evidence](../testing/browser-rerun.txt).

## 7.2 · Native evidence limits

The [native alarm screenshot](../assets/screenshots/21-plc-high-level-alarm.webp) documents a historical high-level event. It does not prove a full native fault-inject/acknowledge/clear sequence. Source checks establish the thresholds; the offline compiler reported two HMI input-action warnings. See [the native operator guide](03-instrumentation-hmi.md) and [validation](08-validation.md) for the tests still open.
