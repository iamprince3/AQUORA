# AQUORA engineering plates

These diagrams describe the release. The CODESYS sequence is interpreted from supplied IDE evidence and is not an exported project tree. The Python plates follow the shipped source code.

| Plate | What to read |
| --- | --- |
| [01 · Overall architecture](01-system-architecture.svg) | CODESYS and Python are independent tracks; there is no live field link. |
| [02 · Three-tank process flow](02-process-flow.svg) | Four virtual flow requests drive three bounded storage balances. |
| [03 · CODESYS scan sequence](03-plc-task-sequence.svg) | A conceptual reading of cyclic execution and the native HMI feedback path. |
| [04 · Closed-loop PI](04-pi-control.svg) | TK-101 feedback drives inlet flow; clamping and conditional integration bound the response. |
| [05 · Virtual instruments](05-virtual-instrumentation.svg) | Scaled 4–20 mA values come from model quantities, not physical transmitters. |
| [06 · Alarm bitmask](06-alarm-bitmask.svg) | Bits 0–5 encode diagnostic conditions in the Python implementation. |
| [07 · Historian](07-historian.svg) | A reset starts a new run. Samples and event rows retain simulated and UTC timestamps. |
| [08 · Python application](08-python-dashboard.svg) | Browser → local JSON → model and historian; run browsing and CSV use the same local service. |

## Volume balance

For tank \(i\), its next volume is current volume plus effective inflow minus effective outflow over the 0.1 s step. Internal transfers cancel when the three balances are summed. The simulator compares the stored aggregate to 6 m³ plus cumulative admitted inlet minus cumulative discharged outlet. Level follows from volume divided by 2 m². This is a capacity-constrained storage model, not a hydraulic-pressure or water-purification simulation.

## Virtual instrumentation and diagnostics

Level current is 4 + 16 × (volume / 10 m³); flow current is 4 + 16 × (flow / 0.20 m³/s). In the Python model pressure and pH channels use fixed synthetic readings. The alarm mask can contain several active conditions at once. Acknowledging an alarm changes its notification state, not the bitmask. The historian logs both alarm changes and acknowledgement events.
