# 11 · Known limitations and development roadmap

| Priority | Work | Acceptance evidence |
| --- | --- | --- |
| P0 | Correct repeated native HMI write actions and reversed flow colors. | Clean offline build, map each visual indicator to its numeric flow tag, and capture the native result. |
| P0 | Test native configuration inputs, navigation and diagnostic actions. | Repeatable software-only matrix from reset, including fault injection, acknowledgement and clearance. |
| P1 | Compare synchronized CODESYS and Python experiments. | Same geometry, time basis, reset and disturbances; quantify differences and retain raw traces. Check prior-scan feedback, flow clamps and simplified Python faults separately. |
| P1 | Document and test historian retention and long-run recovery. | Reproduce export, restart and archive recovery on bounded synthetic runs. |
| P2 | Explore a separately scoped read-only laboratory bridge. | Define time synchronization, data contracts and disconnect behavior before building. No such bridge is present now. |
| Outside this release | Chemical treatment efficacy, physical equipment control and safety certification. | No claim made; requires different data, hardware and independent evaluation. |

*Table 11.1 — Prospective work and evidence gates.*

Two native HMI warnings remain. Native development screenshots verify selected observed states, not fresh end-to-end runtime behavior. Python benchmarks and Chromium checks are not physical device, multi-browser or industrial results. See [the validation record](08-validation.md) and [repository changelog](../CHANGELOG.md).
