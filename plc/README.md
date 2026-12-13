# Native CODESYS implementation

AQUORA is an academic, software-only process-control simulation. Do not deploy to physical PLCs, pumps, valves, or treatment equipment.

- [AQUORA.project](native/AQUORA.project) is the original native project, verified byte-for-byte against the developer's saved project; SHA-256: `965950ad8385dedf67aa995076396c8da15032f921a8c205b6c225fc0133cb50`.
- [AQUORA.plcopen.xml](structured_text/AQUORA.plcopen.xml) is a fresh CODESYS PLCopen XML export with plain-text declarations; PLCopen exports are supplementary, not the authoritative complete visualization source.
- [PLC_PRG.st](structured_text/PLC_PRG.st) is the declaration and implementation extracted directly from that CODESYS export, not a rewrite.
- [Offline build evidence](documentation/offline-build.txt): CODESYS V3.5 SP22 Patch 5, 0 errors and 2 HMI warnings for repeated write-variable actions in an input event. Additional code checks: 0 errors. These are offline compiler results, not a fresh native HMI- or PLC-runtime acceptance test.

## Open and inspect

1. Open `plc/native/AQUORA.project` in CODESYS Development System V3.5 SP22 Patch 5 (3.5.22.50). Use a writable local copy, with the matching visualization/device packages installed.
2. Inspect `Application > PLC_PRG`, `Task Configuration`, and `AQUORA_HMI` / `AQUORA_CONTROL`. MainTask invokes PLC_PRG at 100 ms; VISU_TASK is also configured for 100 ms.
3. Build offline. If you choose to run it, enable **Online > Simulation** before any login, and use the visualization only against the virtual application. Do not select a gateway or device for real equipment.

## Implementation and verification boundary

The native project has a cyclic Structured Text process model and virtual instruments, simulated analog scaling, a configurable PID block operated with derivative gain zero by default (PI), and a diagnostic alarm word. The Visualization Manager defines WebVisu and TargetVisu entries; this is not evidence of a remotely deployed interface. The Python dashboard runs its own independent simulator and SQLite historian; live communication between it and the native project is not established. Historical CODESYS screenshots show individual operating states; they are not a complete record of fault transitions or HMI button verification.
