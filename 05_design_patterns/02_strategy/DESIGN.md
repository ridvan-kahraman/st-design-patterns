# Design Sheet: 05_design_patterns/02_strategy

Status: approved 2026-12-06 (all six open choices answered yes); implemented 2026-12-07.
Template: `06_integration_example/DESIGN.md`, sections 1 to 11.

## 1. Scenario

The tank T100 heater is driven by a temperature controller that does not contain a control algorithm. It receives one through `I_ControlStrategy`: on off with hysteresis or proportional, swapped at runtime by the operator. Without a strategy, or with a bad temperature signal, the heater stays off. A plant simulation heats and cools the tank.

The project shows the strategy pattern; it has no station or sequence.

## 2. Layers

```
 HMI           PRG_Main operator variables (strategy selection, setpoint)
                    |
 Coordination  PRG_Main: maps the selection to a strategy instance, calls the controller
                    |
 Device        FB_TemperatureController  <-- I_ControlStrategy:  FB_OnOffStrategy, FB_ProportionalStrategy
                    |
 Field         GVL_Io (temperature and its signal state in, heater power out)
                    ^
 Simulation    PRG_Plant: tank temperature model, fault injection; on / off by GVL_Sim.g_xEnable
```

Task: one cyclic task, 20 ms, call order `PRG_Plant`, then `PRG_Main`.

## 3. Object List

| Object | Layer | State | Job |
| --- | --- | --- | --- |
| `I_ControlStrategy` | Device | keep | Contract |
| `FB_OnOffStrategy`, `FB_ProportionalStrategy` | Device | keep | Algorithms |
| `FB_TemperatureController` | Device | change | Latching fault code, `i_xReset`; heater off on a bad signal |
| `EN_ControlStrategy` | Coordination | new | None, OnOff, Proportional: operator selection; replaces `xUseProportional` |
| `EN_ControllerFault` | Device | new | None, NoStrategy, SignalBad; replaces `o_xNoStrategy` |
| `GVL_Io` | Field | new | Field signals |
| `GVL_Sim` | Simulation | new | `g_xEnable`, ambient temperature, injection flags |
| `PRG_Plant` | Simulation | new | Tank model, moves out of `PRG_Main` |
| `PRG_Main` | Coordination | change | Selection and call only |

## 4. IO List

| Signal | Dir | Device | Meaning | Fail Safe |
| --- | --- | --- | --- | --- |
| `g_rTankTemp` | In | TT101 | Tank temperature (C), already scaled | |
| `g_xTankTempOk` | In | TT101 | TRUE = signal in range | Broken wire = heater off |
| `g_rHeaterPower` | Out | E101 | Heater power 0 - 100 % | 0 = off |

## 5. State Machine

No state machine: the controller computes one output per cycle.

## 6. Faults

| Source | Fault (`EN_ControllerFault`) | Safe State |
| --- | --- | --- |
| Selection | NoStrategy | Heater power 0 |
| TT101 | SignalBad | Heater power 0 |

The faults latch (approved 2026-12-06): the heater stays off until a Reset (rising edge of `xReset`) while a strategy is assigned and the signal is good. A heater must not switch on again by itself after a sensor fault without the operator seeing it.

Known behaviour, kept and tested: swapping back to on off keeps the on off block's last switching state.

## 7. Simulation and Test Paths

The tank warms with heater power and loses heat towards `GVL_Sim.g_rAmbient` (20 C), per second, not per cycle as today.

| Flag | Effect | Path Reached |
| --- | --- | --- |
| `g_xInjectSignalBad` | `g_xTankTempOk` FALSE | SignalBad, heater off |
| `g_xInjectHeaterLoss` | Heater power has no effect | Temperature falls with full power; shows the limit of a controller without supervision |

NoStrategy: the test selects `EN_ControlStrategy.None`.

Test plan for Phase 2:

1. Each strategy brings the tank from 20 C to the 60 C setpoint: on off stays in the band, proportional settles below the setpoint (offset of a P controller).
2. Swap strategy at runtime in both directions, while heating and while cooling.
3. Selection None and signal bad: power 0 in the same cycle; stays 0 after the cause is gone until Reset; Reset with the cause present changes nothing.
4. Hysteresis edges: actual at setpoint - band / 2 and + band / 2.
5. Simulation off: `PRG_Plant` writes nothing.

## 8. What Each Module Shows

| Module | Principle |
| --- | --- |
| `I_ControlStrategy`, the two strategies | Algorithm behind an interface, swapped at runtime |
| `FB_TemperatureController` | Works against the interface only; safe output without a strategy; latching fault with reset |
| `PRG_Plant`, `GVL_Sim` | Separate simulation layer |

## 9. Gaps in the Current Code

| No | Gap Today | Fix | Section |
| --- | --- | --- | --- |
| 1 | Plant model inside `PRG_Main`, speed per cycle | `PRG_Plant`, `GVL_Sim`, rates per second | 2, 7 |
| 2 | Selection is a BOOL, so the no strategy path cannot be reached from the operator side | `EN_ControlStrategy` with None | 3, 7 |
| 3 | `o_xNoStrategy` is named for the bad case | `o_eFault` with `EN_ControllerFault` | 3, 6 |
| 4 | No temperature signal check: a broken sensor reading low keeps the heater at full power | `g_xTankTempOk`, fault SignalBad, heater off | 4, 6 |

## 10. Cross-Check Before Review

| Fault | Shown In | Trigger |
| --- | --- | --- |
| NoStrategy | `fbController.o_eFault` | Selection None |
| SignalBad | `fbController.o_eFault` | `g_xInjectSignalBad` |

No alarms and no states.

## 11. Commissioning Checks on the Real PLC

Teaching example without a real plant. If this code is wired to real devices, these IO checks are done on site and each result is written down with its measured value. The full list for a whole station is in `06_integration_example/DESIGN.md`, section 11.

| No | Check | How | Pass When |
| --- | --- | --- | --- |
| 1 | IO mapping and polarity | Force or operate each signal of section 4 in the field and watch `GVL_Io` | Every signal reaches the right variable, nothing swapped; every BOOL input reads TRUE in its healthy state |
| 2 | Temperature input | Compare TT101 with a reference thermometer at two temperatures; open the loop | Reading within tolerance; the open loop sets SignalBad and the heater power goes to 0 |
| 3 | Heater output | Give 0, 50 and 100 % heater power | The power controller follows; 0 % = heater off |
| 4 | Each fault on site | Open loop at TT101; select no strategy | SignalBad and NoStrategy appear, heater power 0, the fault latches until Reset with the cause gone |
| 5 | Over temperature cut out | Test the independent hardware cut out | It switches the heater off by itself; the PLC controller is not the safety function |
| 6 | Simulation off | Check `GVL_Sim.g_xEnable` and that `PRG_Plant` writes nothing | FALSE on the real controller |
