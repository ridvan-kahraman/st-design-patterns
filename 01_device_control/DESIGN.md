# Design Sheet: 01_device_control

Status: approved 2026-12-06 (all six open choices answered yes); implemented 2026-12-07.
Template: `06_integration_example/DESIGN.md`, sections 1 to 11.

## 1. Scenario

Three valves of the filling station run on one valve block with different hardware: inlet valve V101 (spring return, open and closed switch), drain valve V102 (spring return, closed switch only) and vent damper D103 (bistable with two coils, no switches). The block estimates the position over real time, corrects it with the switches that are fitted, supervises every stroke and latches a fault code. The operator opens and closes each valve by hand and resets faults. A plant simulation moves the switches, so every fault can be reached without hardware.

The project shows the device layer only. There is no station, no sequence and no alarm manager: those are shown in `05_design_patterns/01_state_machine`, `02_alarm_management` and `06_integration_example`.

## 2. Layers

```
 HMI           PRG_Main operator variables (xFill, xDrain, xVent, xReset), written from the online view
                    |
 Coordination  PRG_Main: hands each command to its valve, nothing else
                    |
 Device        FB_ValveActuator x3 (V101, V102, D103)
                    |
 Field         GVL_Io (switches in, coils out)
                    ^
 Simulation    PRG_Plant: switch travel and fault injection; on / off by GVL_Sim.g_xEnable
```

Station layer: none (single device demo). Alarm layer: none; each valve shows its fault in `o_eFault`.

Task: one cyclic task, 20 ms. Call order changes to `PRG_Plant`, then `PRG_Main`, as in 06 (today `PRG_Main` runs first and `PRG_Simulation` second).

## 3. Object List

| Object | Layer | State | Job |
| --- | --- | --- | --- |
| `FB_ValveActuator` | Device | change | Take the 06 copy v1.2.0 unchanged: the UnexpectedMove reset fix (section 6) |
| `ST_ValveSetup`, `EN_ValveStatus`, `EN_ValveFault` | Device | keep | Same as 06 |
| `GVL_Io` | Field | keep | Field signals of the three valves |
| `GVL_Sim` | Simulation | new | `g_xEnable`, `g_tValveTravel` and the injection flags of section 7 |
| `PRG_Plant` | Simulation | new, replaces `PRG_Simulation` | Reads its flags from `GVL_Sim` |
| `PRG_Main` | Coordination | keep | Commands to the valves |

`FB_ValveActuator` stays a byte for byte copy of the 06 block, so both projects show the same device.

## 4. IO List

| Signal | Dir | Device | Meaning | Fail Safe |
| --- | --- | --- | --- | --- |
| `g_xV101OpenSwitch` | In | V101 | Open end switch | |
| `g_xV101ClosedSwitch` | In | V101 | Closed end switch | |
| `g_xV102ClosedSwitch` | In | V102 | Closed end switch (no open switch fitted) | |
| `g_xV101Coil` | Out | V101 | Coil, spring return | Off = closed |
| `g_xV102Coil` | Out | V102 | Coil, spring return | Off = closed |
| `g_xD103OpenCoil` | Out | D103 | Open coil, bistable | Off = stays where it is |
| `g_xD103CloseCoil` | Out | D103 | Close coil, bistable | Off = stays where it is |

## 5. State Machine

No station state machine: the project drives single devices. `EN_ValveStatus` is a status derived from the position estimate, not a sequence. The valve block has no step to time out; its stroke supervision (1.5 x stroke) plays that role.

## 6. Faults

There is no alarm manager in this project, so the fault table ends at the valve output `o_eFault`.

| Device | Faults Possible | Why | Safe State |
| --- | --- | --- | --- |
| V101 | TravelTimeout, SwitchConflict, UnexpectedMove, InvalidSetup | Two switches | Coil off, spring closes |
| V102 | TravelTimeout, UnexpectedMove, InvalidSetup | One switch, so no SwitchConflict | Coil off, spring closes |
| D103 | InvalidSetup | No switches: the estimate always reaches the end, so no stroke can time out | Both coils off, damper stays where it is |

Reset: rising edge of `xReset`, clears a fault only when its cause is gone. Today an UnexpectedMove fault clears while the lost switch is still lost and comes back 1.5 s later (the V102 reset bug found in 06). Fix, as in 06 v1.2.0: an UnexpectedMove fault clears only while the valve is confirmed at an end again.

## 7. Simulation and Test Paths

`PRG_Plant` runs only while `GVL_Sim.g_xEnable` is TRUE. Each switch follows its coil after `GVL_Sim.g_tValveTravel` (500 ms by default). The flags use the same names as in 06:

| Flag | Effect | Path Reached |
| --- | --- | --- |
| `g_xInjectV101Stuck` | V101 open switch never comes | V101 TravelTimeout on opening; UnexpectedMove if V101 was open |
| `g_xInjectV101CloseStuck` | V101 closed switch never comes | V101 TravelTimeout on closing; UnexpectedMove if V101 was closed |
| `g_xInjectV101OpenSwitchOn` | V101 open switch always on | V101 SwitchConflict while closed |
| `g_xInjectV101ClosedSwitchOn` | V101 closed switch always on | V101 SwitchConflict while open |
| `g_xInjectV102Stuck` | V102 closed switch never comes | V102 TravelTimeout on closing; UnexpectedMove if V102 was closed |
| `g_xInjectV102ClosedSwitchOn` | V102 closed switch always on | V102 TravelTimeout on opening (estimate held at closed) |

InvalidSetup has no flag: the test writes `PRG_Main.stV101Setup.tStroke := T#0S` (and the same for V102, D103), or `rTimeoutFactor := 0.5`.

Test plan for Phase 2 (pass / fail table per row):

1. Each valve: open, close, status sequence Closed, Opening, Open, Closing, Closed; coil pattern (spring return holds the coil, bistable pulses one coil per stroke).
2. Unknown start position: first stroke is a full stroke for every valve.
3. Direction change mid stroke restarts the supervision time.
4. Every flag above, in every valve state where it applies (rest open, rest closed, opening, closing).
5. Reset with the cause present (fault stays) and with the cause gone (fault clears), for every fault, including the V102 lost closed switch case of the old bug.
6. Combined faults: two flags on one valve, faults on two valves at once, one reset for all.
7. InvalidSetup for each valve, then a valid setup and reset.
8. Simulation off: `PRG_Plant` writes nothing.

## 8. What Each Module Shows

| Module | Principle |
| --- | --- |
| `FB_ValveActuator` | One FB, three hardware variants through `ST_ValveSetup`; own fault enum, latch, reset only when the cause is gone, safe state in the header |
| `PRG_Plant`, `GVL_Sim` | Separate simulation layer with fault injection |

## 9. Gaps in the Current Code

| No | Gap Today | Fix | Section |
| --- | --- | --- | --- |
| 1 | UnexpectedMove clears on reset while the switch is still lost, then comes back (V102 reset bug) | 06 v1.2.0 of `FB_ValveActuator`: clear only while the valve is confirmed at an end | 6 |
| 2 | Simulation switch and stuck flag are locals of `PRG_Simulation` | `GVL_Sim` with `g_xEnable` and the six injection flags | 7 |
| 3 | Only one fault (V101 stuck) can be injected; SwitchConflict and the V102 faults are unreachable | Six flags, one per switch fault | 7, 10 |
| 4 | Name `PRG_Simulation` differs from the other projects | Renamed `PRG_Plant` | 3 |
| 5 | Task runs `PRG_Main` before the simulation, so control sees switch values one cycle old | Task order `PRG_Plant`, then `PRG_Main` | 2 |
| 6 | Simulated travel is fixed per valve (1 s, 500 ms) | `GVL_Sim.g_tValveTravel` for all valves | 7 |

## 10. Cross-Check Before Review

Every device fault is visible and has a trigger:

| Fault | Shown In | Trigger |
| --- | --- | --- |
| V101 TravelTimeout | `fbV101.o_eFault` | `g_xInjectV101Stuck`, `g_xInjectV101CloseStuck` |
| V101 SwitchConflict | `fbV101.o_eFault` | `g_xInjectV101OpenSwitchOn`, `g_xInjectV101ClosedSwitchOn` |
| V101 UnexpectedMove | `fbV101.o_eFault` | `g_xInjectV101Stuck` or `g_xInjectV101CloseStuck` while at that end |
| V101 InvalidSetup | `fbV101.o_eFault` | Setup write |
| V102 TravelTimeout | `fbV102.o_eFault` | `g_xInjectV102Stuck`, `g_xInjectV102ClosedSwitchOn` |
| V102 UnexpectedMove | `fbV102.o_eFault` | `g_xInjectV102Stuck` while closed |
| V102 InvalidSetup | `fbV102.o_eFault` | Setup write |
| D103 InvalidSetup | `fbD103.o_eFault` | Setup write |

No alarms and no states, so the alarm and state checks do not apply.

## 11. Commissioning Checks on the Real PLC

Teaching example without a real plant. If this code is wired to real devices, these IO checks are done on site and each result is written down with its measured value. The full list for a whole station is in `06_integration_example/DESIGN.md`, section 11.

| No | Check | How | Pass When |
| --- | --- | --- | --- |
| 1 | IO mapping and polarity | Force or operate each signal of section 4 in the field and watch `GVL_Io` | Every signal reaches the right variable, nothing swapped; every BOOL input reads TRUE in its healthy state |
| 2 | End switch logic | Move V101 and V102 by hand to each end | Each switch reads TRUE only at its own end; V101 never shows both switches TRUE |
| 3 | Stroke times against the timeout | Time each valve open and close with its switches, five strokes each; time D103 open and close by eye | `tStroke` set to the slowest stroke; the `rTimeoutFactor` x `tStroke` timeout keeps a clear margin |
| 4 | Spring return and bistable output | Switch the V101 and V102 coils off in mid stroke; pulse the D103 coils | V101 and V102 close by spring; D103 stays where it is with both coils off |
| 5 | Each fault on site | TravelTimeout (block the air or hold the valve), UnexpectedMove (lift a switch at rest), SwitchConflict (bridge both V101 switches) | Each fault code of section 6 appears, the coil goes off, Reset clears it only with the cause gone |
| 6 | End switch bounce | Watch the switch inputs during strokes and at rest with the plant running | No UnexpectedMove from vibration; if it comes, add a filter before the valve block |
| 7 | Simulation off | Check `GVL_Sim.g_xEnable` and that `PRG_Plant` writes nothing | FALSE on the real controller |
