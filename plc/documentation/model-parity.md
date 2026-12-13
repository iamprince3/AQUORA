# CODESYS and Python comparison

The two implementations are independent and are not numerically interchangeable. The numerical results in the release README describe Python, not the CODESYS runtime.

| Behavior | CODESYS | Python |
| --- | --- | --- |
| Feedback source | Prior-scan scaled LT101 reading in the native task order | Current model TK-101 level |
| Controller | Configurable PID with derivative gain zero by default | Fixed PI gains |
| Sensor fault | Out-of-range injected transmitter current | Explicit boolean fault injection |
| Flow fault | Measured mismatch above 0.01 m³/s while running | Simplified injected condition gated by inlet flow |
| Balance/model diagnostic | Native check uses the model status condition | Python balance residual check and separate bounded-storage status |

In the native display, FT103 tags the outlet and FT104 tags the TK-102 → TK-103 transfer. The result of matching equivalent time histories across both implementations has not been verified.
