# Design Sheet: 05_design_patterns/01_state_machine

Status: approved 2026-12-06 (all six open choices answered yes); implemented 2026-12-07; changes made during implementation are in section 12.
Template: `06_integration_example/DESIGN.md`, sections 1 to 11.

## 1. Scenario

Tank T100 runs batches: the inlet opens until the batch level, the surface settles, then the drain empties the tank. Leftover liquid from an earlier batch is drained first. The operator starts, holds, resumes, stops and resets. A plant simulation fills and drains the tank, so every path, including every timeout and the level signal fault, runs without hardware.

The project shows the state machine pattern on its own. The valves are plain outputs without position feedback, and there is no alarm manager; the full station with valve and pump blocks, alarms and modes is 06.

## 2. Layers

```
 HMI           PRG_Main operator variables (start, hold, resume, stop, reset, status), online view
                    |
 Coordination  PRG_Main: command edges, calls the sequence, nothing else
                    |
 Station       FB_FillSequence: state machine, fault code
                    |
 Field         GVL_Io (level and level signal state in, two valve outputs)
                    ^
 Simulation    PRG_Plant: tank fill and drain, fault injection; on / off by GVL_Sim.g_xEnable
```

Device layer: none (the valves are plain outputs; device blocks are shown in 01 and 06). Alarm layer: none; the station reports its fault in `o_eFault`.

Task: one cyclic task, 20 ms, call order `PRG_Plant`, then `PRG_Main`.

## 3. Object List

| Object | Layer | State | Job |
| --- | --- | --- | --- |
| `FB_FillSequence` | Station | change | Hold, Stop, Fault, a timeout per step, config check |
| `EN_FillSequenceState` | Station | new, replaces `EN_FillStep` | Name per architecture rule E1 (`EN_<Station>State`) |
| `EN_FillSequenceFault` | Station | new | Fault code |
| `ST_FillSequenceCfg` | Station | new | Levels, settle time and step timeouts; replaces the separate inputs |
| `GVL_Io` | Field | new | Field signals |
| `GVL_Sim` | Simulation | new | `g_xEnable`, fill and drain rates, injection flags |
| `PRG_Plant` | Simulation | new | Tank model, moves out of `PRG_Main` |
| `PRG_Main` | Coordination | change | Commands and the call only |

## 4. IO List

| Signal | Dir | Device | Meaning | Fail Safe |
| --- | --- | --- | --- | --- |
| `g_rLevel` | In | LT101 | Tank level (%), already scaled | |
| `g_xLevelSignalOk` | In | LT101 | TRUE = transmitter signal in range | Broken wire = fault |
| `g_xInletValve` | Out | V101 | Inlet valve coil | Off = closed |
| `g_xDrainValve` | Out | V102 | Drain valve coil | Off = closed |

## 5. State Machine: FB_FillSequence

`EN_FillSequenceState`, qualified and strict:

| Value | State | Outputs | Leaves When | Timeout |
| --- | --- | --- | --- | --- |
| 0 | Idle | all closed | Start -> CheckReady; invalid config -> Fault | none (waiting) |
| 10 | CheckReady | all closed | level < empty level -> Filling, else -> PreDrain | none (decides in its first cycle) |
| 15 | PreDrain | drain open | level < empty level -> Filling | `tPreDrainTimeout` 10 s |
| 20 | Filling | inlet open | level >= batch level -> Settling | `tFillTimeout` 10 s |
| 30 | Settling | all closed | settle time over -> Draining | none (ends by its own settle timer) |
| 40 | Draining | drain open | level < empty level -> Done (batch counter + 1) | `tDrainTimeout` 10 s |
| 50 | Done | all closed | Start -> CheckReady | none (waiting) |
| 60 | Held | all closed | Resume -> held step; Stop -> Stopped | none (waiting) |
| 70 | Stopped | all closed | Start -> CheckReady | none (waiting) |
| 90 | Fault | all closed | Reset, cause gone -> Idle | none (waiting) |

Transitions for every state, highest first:

1. Level signal bad, a step timeout or an invalid config -> Fault, from any state except Fault.
2. Stop -> Stopped, from CheckReady, PreDrain, Filling, Settling, Draining and Held (aborted counter + 1).
3. Hold -> Held, from PreDrain, Filling, Settling and Draining.
4. Unknown state value (`ELSE`) -> Fault.

Resume returns to the step that was held; its step timer and the settle timer start again. The valves are plain outputs that switch at once, so Hold and Stop need no ramp down states (06 has Holding and Stopping because its pump ramps down).

Rules carried into the code, as in 06:

- Leftover draining is its own state `PreDrain`; today it is the Draining step with a hidden flag `l_xPreDrain`.
- Outputs are written from the state only, in one place after the `CASE`.
- Entry actions run once per state change; the step timer restarts there.
- Fault is left only by Reset (rising edge) while the level signal is good and the config is valid; a timeout is a past event, one Reset clears it. A new batch then needs Start.
- The first fault is kept in `o_eFault` until Reset.

Config check (`ST_FillSequenceCfg`): empty level 0 - 10 %, batch level above the empty level and at most 95 %, settle time and every timeout above 0. Defaults: empty 2 %, batch 60 %, settle 1 s, timeouts 10 s.

## 6. Faults

| Source | Fault (`EN_FillSequenceFault`) | Safe State |
| --- | --- | --- |
| LT101 | LevelSignalBad | Both valves closed, Fault |
| Station | PreDrainTimeout, FillTimeout, DrainTimeout | Both valves closed, Fault |
| Station | InvalidCfg | Both valves closed, Fault |

No alarm manager in this project: the fault code is the end of the chain. Alarms are shown in 02 and 06.

## 7. Simulation and Test Paths

`PRG_Plant` runs only while `GVL_Sim.g_xEnable` is TRUE. The level rises at `g_rFillRate` (20 %/s) while the inlet is open and falls at `g_rDrainRate` (30 %/s) while the drain is open. Today the model runs in `PRG_Main` at 1 % and 2 % per cycle, so its speed depends on the task cycle.

| Flag | Effect | Path Reached |
| --- | --- | --- |
| `g_xInjectNoInflow` | Inlet open, level does not rise | FillTimeout |
| `g_xInjectDrainBlocked` | Drain open, level does not fall | PreDrainTimeout (from PreDrain), DrainTimeout (from Draining) |
| `g_xInjectLevelSignalBad` | `g_xLevelSignalOk` FALSE | LevelSignalBad |

Leftover liquid: the test writes `PRG_Plant.rLevel` above the empty level before Start. InvalidCfg: the test writes a bad value into `PRG_Main.stCfg`.

Test plan for Phase 2:

1. Full batch from an empty tank and from a tank with leftover.
2. State x command: Start, Hold, Resume, Stop, Reset in every state (10 states x 5 commands); every refused command leaves the state unchanged.
3. Fault x state: each of the three flags in every state where it can act; the level signal fault in every state.
4. Combined faults: no inflow and level signal bad together; the first fault is kept.
5. Reset with the cause present (level signal still bad, config still invalid: stays in Fault) and gone (Idle).
6. Hold then Resume in every holdable step; Hold then Stop.
7. Restart: warm and cold reset of the simulation in Filling: Idle, valves closed.
8. Unknown state value written into `o_eState`: Fault.

## 8. What Each Module Shows

| Module | Principle |
| --- | --- |
| `FB_FillSequence` | State machine on a strict enum with Hold, Stop and Fault, a timeout per step, entry actions once per state change, outputs from the state only, `ELSE` to the safe state |
| `ST_FillSequenceCfg` | Configuration struct with a check before use |
| `PRG_Plant`, `GVL_Sim` | Separate simulation layer with fault injection |

## 9. Gaps in the Current Code

| No | Gap Today | Fix | Section |
| --- | --- | --- | --- |
| 1 | No Hold | State Held; Resume returns to the held step | 5 |
| 2 | `Aborted` mixes operator abort and timeout | Stopped for the operator, Fault for timeouts and signal faults | 5 |
| 3 | Start leaves `Aborted` directly after a timeout | Fault is left only by Reset | 5 |
| 4 | One timeout (`i_tStepTimeout`) for Filling and Draining; leftover draining shares the Draining timeout | Own timeout per step in `ST_FillSequenceCfg` | 5 |
| 5 | Leftover draining hidden in a flag inside the Draining step | State `PreDrain` | 5 |
| 6 | No level signal check | `g_xLevelSignalOk`, fault LevelSignalBad | 4, 6 |
| 7 | No fault code | `EN_FillSequenceFault` in `o_eFault` | 6 |
| 8 | Batch level and times not checked | Config check, fault InvalidCfg | 5 |
| 9 | Plant model inside `PRG_Main`, speed per cycle | `PRG_Plant`, `GVL_Sim`, rates per second | 2, 7 |
| 10 | Timeouts cannot be reached in simulation | Three injection flags | 7, 10 |
| 11 | Enum name `EN_FillStep` | `EN_FillSequenceState` | 3 |

## 10. Cross-Check Before Review

Every fault has a trigger:

| Fault | Shown In | Trigger |
| --- | --- | --- |
| LevelSignalBad | `o_eFault` | `g_xInjectLevelSignalBad` |
| PreDrainTimeout | `o_eFault` | Leftover level write + `g_xInjectDrainBlocked` |
| FillTimeout | `o_eFault` | `g_xInjectNoInflow` |
| DrainTimeout | `o_eFault` | `g_xInjectDrainBlocked` after Settling |
| InvalidCfg | `o_eFault` | Config write |

Every state has an exit and a timeout, or is a waiting state:

| State | Exits | Timeout |
| --- | --- | --- |
| Idle | CheckReady, Fault | waiting |
| CheckReady | PreDrain, Filling, Stopped, Fault | decides in its first cycle |
| PreDrain | Filling, Held, Stopped, Fault | 10 s |
| Filling | Settling, Held, Stopped, Fault | 10 s |
| Settling | Draining, Held, Stopped, Fault | own settle timer |
| Draining | Done, Held, Stopped, Fault | 10 s |
| Done | CheckReady, Fault | waiting |
| Held | held step, Stopped, Fault | waiting |
| Stopped | CheckReady, Fault | waiting |
| Fault | Idle (Reset) | waiting |

## 11. Commissioning Checks on the Real PLC

Teaching example without a real plant. If this code is wired to real devices, these IO checks are done on site and each result is written down with its measured value. The full list for a whole station is in `06_integration_example/DESIGN.md`, section 11.

| No | Check | How | Pass When |
| --- | --- | --- | --- |
| 1 | IO mapping and polarity | Force or operate each signal of section 4 in the field and watch `GVL_Io` | Every signal reaches the right variable, nothing swapped; every BOOL input reads TRUE in its healthy state |
| 2 | Level transmitter | Apply 0 %, 100 % and an open loop at LT101 | Level matches the tank; the open loop raises LevelSignalBad and the sequence goes to Fault |
| 3 | Valve outputs | Drive V101 and V102 once from the sequence | The right valve opens, off = closed |
| 4 | Step times against the timeouts | Run full batches with the real tank | Pre drain, fill and drain end well inside their timeouts in `ST_FillSequenceCfg` |
| 5 | Each fault on site | Open loop at LT101; hold the inlet closed during Filling; block the drain during Draining | LevelSignalBad, FillTimeout and DrainTimeout appear, both valves close, Reset works only with the cause gone |
| 6 | Power loss | Switch the PLC supply off in Filling, then on | Sequence starts in Idle, both valves closed |
| 7 | Simulation off | Check `GVL_Sim.g_xEnable` and that `PRG_Plant` writes nothing | FALSE on the real controller |

## 12. Changes Made During Implementation

- `EN_FillSequenceFault` has one more value, `UnknownState`: the `ELSE` branch of the state CASE goes to `Fault` with it.
