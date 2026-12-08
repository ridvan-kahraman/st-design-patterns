# Design Sheet: 04_reusable_blocks/02_fn_scale_analog

## 1. Scenario

One stateless function scales raw analog values to engineering units with clamping, under and over range flags and a check of the raw range. It is used for four signals with different ranges: tank level, line pressure, a 4 - 20 mA tank temperature and a signed filter differential pressure that needs DINT to avoid an INT overflow.

The project shows one reusable function, so it stays a function with a caller.

## 2. Layers

```
 Coordination  PRG_Main: raw values in, scaled values and signal state out
                    |
 Device        FN_ScaleAnalog (stateless)
```

No field, alarm or simulation layer: the raw values are written by the test. Task: one cyclic task, 20 ms.

## 3. Object List

| Object | Layer | Job |
| --- | --- | --- |
| `FN_ScaleAnalog` | Device | Same function as in 06 (used inside `FB_AnalogInput` there) |
| `PRG_Main` | Coordination | Four scaled signals and their signal state |

## 4. Signals

| Raw | Range | Scaled | Signal Good |
| --- | --- | --- | --- |
| `iLevelRaw` | 0 - 27648 | `rLevel` 0 - 100 % | `xLevelValid` |
| `iPressureRaw` | 0 - 27648 | `rPressure` 0 - 10 bar | |
| `iTemperatureRaw` | 5530 - 27648 (4 - 20 mA) | `rTemperature` -20 - 120 C | `xTemperatureValid` |
| `iDiffPressureRaw` | -27648 - 27648 | `rDiffPressure` -50 - 50 mbar | |

The 4 - 20 mA temperature is the one signal where a wire break shows as a value below range (below 4 mA). `xTemperatureValid` reads the range flags, so a broken wire never shows -20 C as a good value.

## 5. State Machine

No state machine.

## 6. Faults

No faults inside the function; it reports `o_xCfgValid`, `o_xUnderRange` and `o_xOverRange`. Fault codes and latching on top of it are shown in 06 (`FB_AnalogInput`).

## 7. Simulation and Test Paths

No plant simulation needed: the test writes the raw values.

Test plan:

1. Each signal at range low, middle, high, one count below and one above.
2. Temperature raw 0 (wire break): -20 C, under range, `xTemperatureValid` FALSE.
3. Differential pressure at -27648 and 27648 (DINT path, no overflow).
4. Invalid raw range (max = min, max < min): EU min, `o_xCfgValid` FALSE, range flags FALSE.
5. Reverse EU range (EU max below EU min) scales the other way.

## 8. What Each Module Shows

| Module | Principle |
| --- | --- |
| `FN_ScaleAnalog` | Stateless function, defaults for the common range, configuration check against divide by zero |

## 9. Design Decisions

| No | Decision | Reason | Section |
| --- | --- | --- | --- |
| 1 | `xTemperatureValid` from the function flags, as for the level | A temperature wire break must be detected, not shown as -20 C | 4, 7 |

## 10. Design Checks

No faults, alarms or states, so the three checks do not apply.

## 11. Commissioning Checks on the Real PLC

Teaching example without a real plant. On a real input: 06 check 4 (range end points and open loop).

## 12. Implementation Notes

- `PRG_Main` has `xTemperatureValid` and the range flags of the temperature channel.
- A spare channel with its range in variables (`iSpareRaw`, `iSpareMin`, `iSpareMax`, `rSpareEuMin`, `rSpareEuMax`, `rSpare` and its flags), so invalid and reversed ranges can be tested at run time.
