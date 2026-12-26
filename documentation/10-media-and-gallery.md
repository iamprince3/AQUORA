# 10 · Documentary, motion demos and screenshot evidence

[Engineering documentation index](README.md)

The visuals document an **academic, software-only prototype**. Native CODESYS development captures are separate from the independent Python runtime. An image of a screen, a reconstructed graphic, a moving preview, an offline compiler transcript and an end-to-end runtime test are different kinds of evidence. Do not infer a physical deployment, PLC connection or an unshown operator action from any of them.

## 10.1 Documentary preview and accessible guide

[Download the 45-second AQUORA engineering documentary preview (MP4)](media/aquora-engineering-documentary-preview.mp4) · [Read the scene guide](media/aquora-preview-scene-guide.md)

[![AQUORA documentary preview poster: the independent Python dashboard running in Automatic mode](media/aquora-preview-poster.webp)](media/aquora-engineering-documentary-preview.mp4)

**Figure 10-13.** Still from the documentary preview's genuine dashboard segment. Select the image to open the MP4.

The public preview is a reviewed, **silent edited excerpt**, not the full narrated documentary. It combines the original cinematic tank concept (labeled editorial), a genuine browser-only recording of the independent Python dashboard, and a scope card. The recording is a running single-user software experiment, not a video of a native PLC session. The preview shows the tank trends, an applied setpoint change, virtual fault indications, and the historian panel; it does not by itself prove a CSV export completed. See the separately recorded [browser verification](../testing/browser-rerun.txt) for that check.

The local **5:40 narrated master**, 50-second teaser, and 30-second vertical reel are **not included as release evidence**. The master needs corrections before public distribution:

- **02:25–03:00:** The measured 7.86% overshoot and 107.2 s settling results came from the Python `Twin` experiment. The narration and diagram do not sufficiently separate that benchmark from the native scaled-transmitter feedback path.
- **04:15–04:45:** A recreated timeline is labeled as an event-table view even though it is not an actual query result and shows an `EXPORT_CSV` event the current API does not persist. The same segment places native fault criteria next to the independent Python historian. Use the [historian/API reference](06-historian-api.md) and verified CSV evidence instead.
- The native PLC/HMI illustrations in the master are schematic reconstructions based on export evidence, not live IDE footage. They should stay clearly labeled if reused.

The edited preview omits those segments and their audio. It does not show source-path overlays, browser chrome, account details or personal documents. No narration, capture environment, intermediate audio, or rendering scripts are included in GitHub documentation. The MP4 is 1280×768 at 30 fps (H.264, 45.0 s, 1,350 frames); a complete decoder pass and representative-frame visual and OCR checks passed.

## 10.2 Genuine browser animations

| Figure | Verified source and meaning |
| --- | --- |
| 10-1 · [Automatic PI process capture (animated WebP)](../assets/runtime/automatic-pi-accelerated.webp) | Actual browser frames from the Python simulator. The documentation capture accelerated virtual ticks. Image playback time is not process or wall-clock time. |
| 10-2 · [Fault injection and acknowledgement (animated WebP)](../assets/runtime/fault-injection-and-acknowledgement.webp) | Actual dashboard states: raise both virtual fault conditions, acknowledge, then clear fault conditions. Acknowledgement is not clearance. Frame holds are edited for readability. |

![Figure 10-1. Accelerated Python dashboard record showing tank states changing and the trend growing.](../assets/runtime/automatic-pi-accelerated.webp)

**Figure 10-1.** Genuine Python browser capture; simulation steps were accelerated for the preview. [View a still instead](../assets/runtime/01-automatic-pi-dashboard.png).

![Figure 10-2. Dashboard fault states in sequence, with acknowledgement separate from clearance.](../assets/runtime/fault-injection-and-acknowledgement.webp)

**Figure 10-2.** Software fault-injection demonstration. [View the active-fault still](../assets/runtime/03-injected-alarms.png) or [acknowledged still](../assets/runtime/04-alarm-acknowledged.png).

## 10.3 Original capture gallery

The [development screenshot catalog](../assets/screenshots/README.md) records all **24 unique original development captures**, with historical scope and privacy crops noted. These include intermediate errors and warnings, not just successful screens.

| Figure | Capture | What it establishes |
| --- | --- | --- |
| 10-3 | [PLC volume and flow watch](../assets/screenshots/19-plc-flow-and-instrumentation.webp) | A native monitor view showing balance and instrumentation status at that captured scan. |
| 10-4 | [Native HMI at 83.3 simulated seconds](../assets/screenshots/17-hmi-automatic-run.webp) | Automatic state and TK-101 near 2.59 m in that native capture; not a measured settling-time claim. |
| 10-5 | [Native high-level alarm](../assets/screenshots/21-plc-high-level-alarm.webp) | Diagnostic snapshot showing a high-level alarm event near 350 simulated seconds. |
| 10-6 | [Native stopped/reset view](../assets/screenshots/22-hmi-stop-and-reset.webp) | Captured zero elapsed time and zero flow; the indicator color issue is documented rather than retouched. |
| 10-7 | [Independent dashboard automatic PI view](../assets/runtime/01-automatic-pi-dashboard.png) | The independent Python runtime dashboard during automatic control. |
| 10-8 | [Manual mode](../assets/runtime/02-manual-mode.png) | Python mode switched to Manual for the captured experiment. |
| 10-9 | [Injected faults](../assets/runtime/03-injected-alarms.png) | Virtual sensor and flow conditions as shown in the diagnostic display. |
| 10-10 | [Acknowledged alarm](../assets/runtime/04-alarm-acknowledged.png) | Notification acknowledged while active bits remain present. |
| 10-11 | [SQLite historian view](../assets/runtime/05-historian-archive.png) | Selected archived data displayed in the independent browser dashboard. |
| 10-12 | [Mobile emulation](../assets/runtime/06-mobile-dashboard.png) | Chromium narrow viewport capture; not a physical device test. |

## 10.4 Reproduction and interpretation

1. Follow the [Python dashboard operator manual](05-scada-operator-manual.md) in one browser tab against an isolated local database.
2. For research captures, include mode, simulated seconds, the alarm mask and the evidence file's provenance. Omit workspaces, file paths, and account details.
3. Check copied media for decode errors, visually inspect representative frames before release, and pair motion with stills and readable engineering notes.
4. For native verification, reopen the [actual project and offline evidence](../plc/README.md). Record a clean native runtime separately before treating an operator sequence as newly tested.

## 10.5 Additional saved Windows-local browser evidence

[Eight original captures and SHA-256 provenance](../assets/screenshots/historical-python-scada/README.md). These static Python simulator views are not native PLC screenshots or a new runtime test.
