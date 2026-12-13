# 04 · Mathematical model and controller

**AQUORA engineering documentation** · Source basis: [native Structured Text](../plc/structured_text/PLC_PRG.st), [Python model](../scada/model.py) and [executed validation](08-validation.md). The formulas describe a capacity-limited simulation, not a measured hydraulic plant.

## 4.1 Model boundary and notation

**Figure 4-1.** Virtual process direction. The controller changes only the inlet to TK-101.

![Tank process flow, from the inlet through TK-101, TK-102 and TK-103 to the outlet](../docs/architecture/02-process-flow.svg)

| Symbol | Meaning | SI unit / default |
|---|---|---|
| V₁, V₂, V₃ | Water volume stored in TK-101/102/103 | m³; initially 2 each |
| hᵢ = Vᵢ/A | Level in tank i | m; initially 1 |
| A, H, C = AH | Cross-section, full height, per-tank capacity | 2 m², 5 m, 10 m³ |
| u₀, u₁₂, u₂₃, u₃ | Requested inlet, internal transfers, outlet | m³/s; clamped to 0–0.20 |
| d₀, d₁₂, d₂₃, d₃ | Realized volume transfers during one model step | m³ |
| Δt | Model step | 0.10 simulated s |
| h* | TK-101 level target | 2.50 m default; active range 0.5–4.5 m |

**Table 4-1.** Geometry, requested flow and integration symbols.

One Python browser tick advances ten model substeps, or one simulated second. It is not a stopwatch. The native task schedule is configured for 100 ms; its time accumulator does not measure execution jitter. Neither implementation models actuator dynamics, pipe hydraulics, chemical treatment, environmental disturbances or calibrated instrument uncertainty.

## 4.2 Discrete tank balance

Compute every transfer from the same start-of-step state. With [x]₊ = max(0,x), the Python transfer limits are:

```text
d₀  = min(u₀ Δt, [C − V₁]₊)
d₁₂ = min(u₁₂ Δt, [V₁]₊, [C − V₂]₊)
d₂₃ = min(u₂₃ Δt, [V₂]₊, [C − V₃]₊)
d₃  = min(u₃ Δt, [V₃]₊)
V₁⁺ = V₁ + d₀  − d₁₂
V₂⁺ = V₂ + d₁₂ − d₂₃
V₃⁺ = V₃ + d₂₃ − d₃
hᵢ = Vᵢ/A,  fillᵢ = 100 Vᵢ/C,  realized flowⱼ = dⱼ/Δt
```

CODESYS uses the same balance but the raw available source/capacity terms in its MIN expressions. For in-range states, prior-stock and prior-room restrictions prevent negative source withdrawal and prevent exceeding receiving capacity. The algorithm is conservative: adding volume cannot authorize extra outflow until the following step. This discretization is not a hydraulic coupling law.

The internal transfers cancel. With cumulative admitted inlet D_in and discharged outlet D_out:

```text
R_V(k) = |V₁(k) + V₂(k) + V₃(k) − (6.0 + D_in(k) − D_out(k))|  [m³]
```

Nominal threshold: residual strictly below 10⁻⁶ m³. Python combines this with tank volume bounds (tolerance ±10⁻⁹ m³). Native Model_OK requires balance, instrument range and round-trip scaling checks. The status flags are not equivalent.

## 4.3 TK-101 feedback and anti-windup

At an enabled Python PI step, the process variable (PV) is the current true model level. Native PID_PV reads LT101_Scaled before current-scan scaling is updated, generally using the prior scan. Python validates the setpoint at configuration time; native code clamps it. Diagnostic-only injected LT101 signal is separate from this feedback.

```text
eₖ = h* − PVₖ
I* = Iₖ₋₁ + Kᵢ eₖ Δt
r* = b + Kₚ eₖ + I* + Dₖ
Iₖ = I* if 0 ≤ r* ≤ u_max, or if (r* > u_max and eₖ < 0),
     or if (r* < 0 and eₖ > 0); otherwise Iₖ = Iₖ₋₁.
u₀ = clip(b + Kₚ eₖ + Iₖ + Dₖ, 0, u_max)
IAEₖ = IAEₖ₋₁ + |eₖ| Δt
```

Kₚ = 0.16 (m³/s)/m; Kᵢ = 0.0032 (m³/s)/(m·s); IAE is in m·s. Python uses fixed bias b = 0.06 m³/s, u_max = 0.20 m³/s and zero derivative. Native bias is clamped Auto_Q_12, maximum is Flow_Range, and derivative-on-measurement is −K_d(PVₖ − PVₖ₋₁)/Δt, with K_d = 0 by default. Percent demand is not the same as realized flow when a bound is active.

**Figure 4-2.** Python feedback path and output clamp, not a native task timing diagram.

![TK-101 controller with setpoint, PI terms, output clamp and feedback](../docs/architecture/04-pi-control.svg)

| Mode | Python behavior | Native CODESYS behavior |
|---|---|---|
| Automatic, controller enabled | PI inlet; other requests 0.06 / 0.04 / 0.02 m³/s | Configurable PID (default PI); Auto_Q_12/23/Out set other requests |
| Automatic, controller disabled | Fixed 0.10 m³/s inlet | Clamped configurable Auto_Q_In |
| Manual | Four requests configured while stopped | Four clamped requests; state changes latch until stop |
| Stop/reset | Stops integration and zeroes flows/output/integral; reset clears state and IAE | Stop prevents integration; reset clears accumulators and requires stop-to-rearm |

**Table 4-2.** Implementation differences.

When neither tank bounds nor requested-flow bounds are active, dh₁/dt = (u₀ − q₁₂)/A for constant transfer q₁₂. Bias equal to this transfer matches the equilibrium demand. Default downstream net inflow is 0.02 m³/s in each tank, equivalent to 0.01 m/s, until capacity limits bind. This does not establish stability at every operating point.

## 4.4 Reading the result correctly

The default Python-only benchmark steps from 1.00 m to 2.50 m; TK-101 peaks at 2.617900 m, corresponding to 7.86% of the 1.50 m step, and settles within ±0.05 m after 107.2 simulated seconds through the 300 s observation window. TK-102 and TK-103 are unregulated, reach approximately 4 m at 300 s, and trigger the high-level alarm at 350 s in the extended test. No numeric CODESYS parity, physical control performance or water-treatment efficacy is inferred. See [the validation results and plots](08-validation.md).
