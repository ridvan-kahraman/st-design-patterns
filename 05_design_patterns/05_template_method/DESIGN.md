# Design Sheet: 05_design_patterns/05_template_method

## 1. Scenario

Tank T100 and the fill line are cleaned with the same fixed order: pre rinse, wash, final rinse. An abstract base block owns that order and everything around it (start, hold, resume, stop, step timeouts, fault and reset); tank cleaning (spray ball, detergent pump, drain) and pipe cleaning (circulation, heater, flush) only fill in the three steps and the "all off" action. A plant simulation heats the cleaning liquid, so the heater fault and every timeout can be reached.

The project shows the template method pattern. The base block's step order is a state machine, so it follows the state machine rules (Hold, Stop, Fault, a timeout per step).

## 2. Layers

```
 HMI           PRG_Main operator variables (start tank, start pipe, hold, resume, stop, reset)
                    |
 Coordination  PRG_Main: commands to both cycles, nothing else
                    |
 Station       FB_TankCleaning, FB_PipeCleaning  (EXTENDS FB_CleaningCycle, the template)
                    |
 Field         GVL_Io (liquid temperature in, six outputs)
                    ^
 Simulation    PRG_Plant: liquid temperature, fault injection; on / off by GVL_Sim.g_xEnable
```

Device layer: none (outputs are plain coils). Alarm layer: none; each cycle reports its fault in `o_eFault`.

Task: one cyclic task, 20 ms, call order `PRG_Plant`, then `PRG_Main`.

## 3. Object List

| Object | Layer | Job |
| --- | --- | --- |
| `FB_CleaningCycle` | Station | Template: step order, Held, Stopped, Fault, Reset; unknown state to Fault |
| `FB_CleaningCycle.PreRinse`, `.Wash`, `.FinalRinse`, `.StopAll` | Station | Abstract steps |
| `FB_CleaningCycle.StepTimeout` | Station | Hook method: not abstract, returns `i_tStepTimeout`; a derived block may override it |
| `FB_TankCleaning` and its methods | Station | Every step sets every output it needs |
| `FB_PipeCleaning` and its methods | Station | Overrides `StepTimeout`: Wash gets `i_tWashTimeout` for the heat up |
| `EN_CleaningState` | Station | Cleaning states (`EN_<Station>State`) |
| `EN_CleaningFault` | Station | None, StepTimeout |
| `GVL_Io` | Field | Field signals of both cleaners |
| `GVL_Sim` | Simulation | `g_xEnable`, injection flag |
| `PRG_Plant` | Simulation | Liquid temperature model |
| `PRG_Main` | Coordination | Commands and calls only |

The hook method shows the second half of the pattern: abstract methods must be filled in, a hook may be.

## 4. IO List

| Signal | Dir | Device | Meaning | Fail Safe |
| --- | --- | --- | --- | --- |
| `g_xT100WaterValve` | Out | Tank | Water to the spray ball | Off = closed |
| `g_xT100DetergentPump` | Out | Tank | Detergent dosing pump | Off = stopped |
| `g_xT100DrainValve` | Out | Tank | Tank drain | Off = closed |
| `g_xLineCirculationPump` | Out | Fill line | Circulation pump | Off = stopped |
| `g_xLineHeater` | Out | Fill line | Liquid heater | Off = no heat |
| `g_xLineFlushValve` | Out | Fill line | Fresh water flush | Off = closed |
| `g_rLineLiquidTemp` | In | TT201 | Cleaning liquid temperature (C) | |

## 5. State Machine: FB_CleaningCycle

`EN_CleaningState`, qualified and strict, the same for both cleaners:

| Value | State | Outputs | Leaves When | Timeout |
| --- | --- | --- | --- | --- |
| 0 | Idle | all off | Start -> PreRinse | none (waiting) |
| 10 | PreRinse | from `PreRinse()` | `PreRinse()` TRUE -> Wash | `StepTimeout(PreRinse)`, default 30 s |
| 20 | Wash | from `Wash()` | `Wash()` TRUE -> FinalRinse | `StepTimeout(Wash)`, default 30 s, pipe 60 s |
| 30 | FinalRinse | from `FinalRinse()` | `FinalRinse()` TRUE -> Done | `StepTimeout(FinalRinse)`, default 30 s |
| 50 | Done | all off | Start -> PreRinse | none (waiting) |
| 60 | Held | all off | Resume -> held step; Stop -> Stopped | none (waiting) |
| 70 | Stopped | all off | Start -> PreRinse | none (waiting) |
| 90 | Fault | all off | Reset -> Idle | none (waiting) |

Transitions for every state, highest first:

1. Step timeout -> Fault (`o_eTimeoutState` keeps the step).
2. Stop -> Stopped, from the three steps and Held.
3. Hold -> Held, from the three steps.
4. Unknown state value (`ELSE`) -> Fault.

`StopAll()` runs on Stop, Hold, Fault and at the end of the cycle (FinalRinse -> Done). A normal step change does not call it: the next step sets its own outputs, so an output used by both steps (the circulation pump from Wash to FinalRinse, the tank water valve through all three steps) never drops. The derived block restarts its step timer on the first cycle of every step (`l_xStateEntry` of the base). Resume therefore runs the held step from its beginning; for the pipe wash that means the 2 s hold at temperature starts again, which is the safe reading.

Reset is a rising edge. The only fault is a timeout, a past event, so one Reset clears it.

## 6. Faults

| Source | Fault (`EN_CleaningFault`) | Safe State |
| --- | --- | --- |
| Either cycle | StepTimeout (step in `o_eTimeoutState`) | `StopAll()`: every output of that cleaner off |

No alarm manager in this project.

## 7. Simulation and Test Paths

`PRG_Plant` heats the liquid at 10 C/s while the heater is on and the circulation pump runs, and cools it at 0.5 C/s towards 20 C. The rates are per second, so the model does not depend on the task cycle.

| Flag | Effect | Path Reached |
| --- | --- | --- |
| `g_xInjectHeaterBroken` | Heater has no effect | Pipe Wash timeout, Fault |

The tank steps and the pipe rinses are pure timers (1 s and 2 s), so their timeouts are reached by the test writing `i_tStepTimeout := T#500MS`, as 06 reaches its valve step timeouts with a longer stroke.

Test plan:

1. Full cycle of each cleaner; output pattern per step.
2. State x command: Start, Hold, Resume, Stop, Reset in every state (8 states x 5 commands), each cleaner.
3. Timeout in every step of each cleaner (heater flag for the pipe wash, short timeout for the rest).
4. Hold and Resume in every step: outputs off while held, step runs again from its start.
5. Combined: both cleaners running, one held and one faulted; the other is not disturbed.
6. Unknown state value written: Fault, all off.
7. Restart: warm and cold reset of the simulation during Wash: Idle, all off.

## 8. What Each Module Shows

| Module | Principle |
| --- | --- |
| `FB_CleaningCycle` | Template method: the base fixes the order and the mode handling; abstract steps and a hook method with a default |
| `FB_TankCleaning`, `FB_PipeCleaning` | Derived blocks fill in steps only; no copy of the sequence |
| `PRG_Plant`, `GVL_Sim` | Separate simulation layer |

## 9. Design Decisions

| No | Decision | Reason | Section |
| --- | --- | --- | --- |
| 1 | State Held; Resume runs the held step again | The operator can pause a cycle without losing it | 5 |
| 2 | Stopped for the operator, Fault for timeouts | An operator stop and a fault need different exits | 5 |
| 3 | Fault is left only by Reset | Start must not skip a timeout | 5 |
| 4 | Hook `StepTimeout`; the pipe cleaner overrides it for Wash | The pipe wash needs heat up time, the other steps do not | 3, 5 |
| 5 | Unknown state goes to Fault | An unknown state is an error, not a normal end | 5 |
| 6 | Every step sets every output it needs | A step must not rely on an output left on by the step before | 3 |
| 7 | Plant model in `PRG_Plant` and `GVL_Sim`, rates per second | The control code holds no simulation | 2, 7 |
| 8 | `g_xInjectHeaterBroken` | A broken heater can be reached in simulation | 7 |
| 9 | Field signals in `GVL_Io` | The control code reads the same variables it would read on real hardware | 4 |

## 10. Design Checks

| Fault | Shown In | Trigger |
| --- | --- | --- |
| Pipe Wash timeout | `fbPipeCleaning.o_eFault` | `g_xInjectHeaterBroken` |
| Any other step timeout | `o_eFault` of that cleaner | `i_tStepTimeout := T#500MS` |

| State | Exits | Timeout |
| --- | --- | --- |
| Idle | PreRinse | waiting |
| PreRinse | Wash, Held, Stopped, Fault | 30 s |
| Wash | FinalRinse, Held, Stopped, Fault | 30 s, pipe 60 s |
| FinalRinse | Done, Held, Stopped, Fault | 30 s |
| Done | PreRinse | waiting |
| Held | held step, Stopped | waiting |
| Stopped | PreRinse | waiting |
| Fault | Idle (Reset) | waiting |

## 11. Commissioning Checks on the Real PLC

Teaching example without a real plant. If this code is wired to real devices, these IO checks are done on site and each result is written down with its measured value. The full list for a whole station is in `06_integration_example/DESIGN.md`, section 11.

| No | Check | How | Pass When |
| --- | --- | --- | --- |
| 1 | IO mapping and polarity | Force or operate each signal of section 4 in the field and watch `GVL_Io` | Every signal reaches the right variable, nothing swapped; every BOOL input reads TRUE in its healthy state |
| 2 | Outputs | Drive each output of section 4 once from a cleaning step | The right valve, pump or heater responds; off = closed or stopped |
| 3 | Temperature input | Compare TT201 with a reference thermometer | Reading within tolerance |
| 4 | Step times against the timeouts | Run full tank and pipe cleaning cycles | Each step ends well inside `tTankStepTimeout`, `tPipeStepTimeout` and `tPipeWashTimeout` |
| 5 | Each fault on site | Switch the line heater off at its breaker during Wash | StepTimeout with the Wash step shown, every output of that cleaner off, Reset clears it |
| 6 | Stop, Hold and Resume | Give each command in every step | Stop and Hold switch all outputs off; Resume runs the held step from its start |
| 7 | Over temperature cut out | Test the heater's own hardware cut out | It switches the heater off by itself |
| 8 | Simulation off | Check `GVL_Sim.g_xEnable` and that `PRG_Plant` writes nothing | FALSE on the real controller |

## 12. Implementation Notes

- `EN_CleaningFault` has one more value, `UnknownState`: the `ELSE` branch of the state CASE goes to `Fault` with it.
- A normal step change does not call `StopAll`, so outputs do not drop for one cycle between steps (a running pump keeps running, its contactor is not switched for nothing). `StopAll` stays on Stop, Hold, Fault and the end of the cycle. The derived steps restart their step timer on `l_xStateEntry` from the base.
