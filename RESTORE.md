# Restore AQUORA from GitHub

The complete saved native CODESYS project is present in this public repository.
No CODESYS installation, vendor library binaries or licensing material are
distributed here. A `.projectarchive` is not currently supplied; the original
editable `.project` is the recovery file, and an archive restore has not been
tested. Keep a copy of the recovered file before making changes.

## Download and check the files

Use a new directory on your Windows PC. Do not overwrite an existing working
copy if it contains changes.

```powershell
git clone https://github.com/iamprince3/AQUORA.git
Set-Location AQUORA
Get-FileHash -Algorithm SHA256 'plc/native/AQUORA.project'
Get-FileHash -Algorithm SHA256 'documentation/AQUORA_Engineering_Manual.pdf'
```

Alternatively, use GitHub's **Code > Download ZIP** and extract the source before
opening the project. Verify the same two checksums in the extracted folder.
Do not use them to validate any locally modified copy.

| Artifact | SHA-256 |
| --- | --- |
| [AQUORA.project](plc/native/AQUORA.project) | `965950ad8385dedf67aa995076396c8da15032f921a8c205b6c225fc0133cb50` |
| [AQUORA_Engineering_Manual.pdf](documentation/AQUORA_Engineering_Manual.pdf) | `07c259cd850a00bfcddb83a53c5b146c01c38258f7035f3e6b76501332131aba` |

## Open and test in simulation only

On 2026-12-25 the checked-out public native project matched the known
historical SHA-256 documented in the [original native notes](plc/README.md).
The locally available D: project folder contains independent SCADA material,
not a loose native .project; the native file was not independently compared
to a separate local original again during this audit. The public source is
the restore source. The surviving local Python/HTML/CMD files overlap with the
public SCADA source; the newer public guide has the current documentation.

1. Open a writable local copy in CODESYS Development System V3.5 SP22
   Patch 5 (3.5.22.50), using compatible device and visualization packages.
   The native .project is authoritative for the program, task configuration
   and HMI. The PLCopen XML and extracted ST in [plc/structured_text](plc/structured_text/)
   support inspection, but are not replacements for the complete project.
2. Build offline. The preserved [offline transcript](plc/documentation/offline-build.txt)
   reports 0 errors and 2 repeated write-variable HMI action warnings;
   additional code checks returned 0 errors. These findings are still open.
3. If running the project, select Online > Simulation and verify the virtual
   target before login; never select a real PLC or attach equipment. Use
   [the native HMI guide](documentation/03-instrumentation-hmi.md) to inspect
   AQUORA_HMI / AQUORA_CONTROL and the program's virtual process tags.
4. The original [native gallery](assets/screenshots/README.md) records individual
   CODESYS development states. It is not evidence of a continuous newly
   verified native run, full fault case matrix or physical commissioning.
5. To run the independent Python SCADA simulation, use Python 3 (publication
   used 3.14.7, standard-library only), not the PLC runtime:

   ```powershell
   Set-Location scada
   python -m unittest discover -v
   python validate_aquora.py
   python app.py
   ```

   Open http://127.0.0.1:8765/ locally; Stop before changing configuration,
   Reset for a new experiment, Start to advance. The app generates its own
   SQLite database, which is not included. Ctrl+C exits. See the [operator manual](documentation/05-scada-operator-manual.md).
   The dashboard and CODESYS execute independently, not through a live bridge.
   Earlier independent validation recorded 16/16 unit tests and 11/11 advanced
   validations; those are Python results, not native PLC test counts.

## Verification boundary and license

Repository audit verified the checked-out GitHub native project bytes and
artifacts. No new CODESYS runtime or archive-restoration test was performed.
The original project and previous evidence are unchanged. CODESYS libraries,
device definitions, matching visualization packages and runtime are separate
prerequisites and must be obtained from authorized sources. This repository
is a software-only academic project, not a deployment or safety validation.

[MIT License](LICENSE) applies to original software; see
[scope and third-party rights](LICENSE-SCOPE.md).
