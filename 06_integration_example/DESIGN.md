# Design Sheet: 06_integration_example

Status: approved 2026-12-06 (alarm changes included); code is being written to this sheet.
Template: the other 16 projects get a sheet with the same section headings (section 12).

## 1. Scenario

A filling station feeds tank T100 in batches. The inlet valve V101 opens, feed pump P101 ramps up and fills the tank to the batch level, the pump ramps down and V101 closes, then the drain valve V102 empties the tank into the next process. The operator starts, holds, resumes and stops batches and acknowledges alarms. A plant simulation replaces the field so every path, including every fault, can be run without hardware.

## 2. Layers

```
 HMI          GVL_Hmi.g_stCmd  (operator writes)      GVL_Hmi.g_stStatus (operator reads)
                    |                                          ^
 Coordination  PRG_Main: mode Auto / Manual, routes commands, collects alarm conditions, fills status
                    |                                          ^
 Station       FB_FillStation: state machine, owns V101, V102, P101, LT101, LSHH101 instances
                    |                                          ^
 Device        FB_ValveActuator x2, FB_PumpDrive, FB_AnalogInput, FB_Debounce
                    |                                          ^
 Field         GVL_Io (inputs / outputs)
                    ^
 Simulation    PRG_Plant: valves, pump, tank, fault injection; on / off by GVL_Sim.g_xEnable

 Alarm         FB_AlarmManager in PRG_Main; devices and the station only raise fault flags
```

Rules: each layer talks only to the one below it. PRG_Main has no device logic. The HMI never writes GVL_Io. PRG_Plant writes only GVL_Io inputs and reads only GVL_Io outputs.

Task: one cyclic task, 20 ms. Call order PRG_Plant, then PRG_Main (already approved).

## 3. Object List

| Object | Layer | State | Job |
| --- | --- | --- | --- |
| `FB_ValveActuator`, `ST_ValveSetup`, `EN_ValveStatus`, `EN_ValveFault` | Device | keep | On off valve with position estimate and switches |
| `FB_Debounce` | Device | keep | Filter for LSHH101 |
| `FB_Ramp` | Device | keep, used inside `FB_PumpDrive` | Speed ramp |
| `FN_ScaleAnalog` | Device | keep, used inside `FB_AnalogInput` | Raw to engineering units |
| `FB_AnalogInput`, `EN_AnalogFault` | Device | new | LT101: scaling, signal check, fault code |
| `FB_PumpDrive`, `ST_PumpSetup`, `EN_PumpFault` | Device | new | P101: ramp, overload, hard stop lockout (moves out of PRG_Main) |
| `FB_FillStation` | Station | new, replaces `FB_BatchSequence` | State machine, owns the device instances |
| `EN_FillStationState` | Station | new, replaces `EN_BatchStep` | Station states |
| `ST_FillStationCfg` | Station | new | Batch level, pump speed, step timeouts |
| `EN_OperatingMode` | Coordination | new | Auto, Manual |
| `ST_FillStationCmd`, `ST_FillStationStatus` | HMI | new | Command and status structs |
| `GVL_Hmi` | HMI | new | `g_stCmd`, `g_stStatus` |
| `FB_AlarmManager`, `ST_AlarmDefinition`, `ST_AlarmStatus`, `EN_AlarmClass` | Alarm | keep | Latch, acknowledge, priority list |
| `EN_AlarmIdx`, `GVL_Alarms` | Alarm | change | Alarm list in section 6 |
| `GVL_Io` | Field | keep | Field signals |
| `GVL_Sim` | Simulation | new | `g_xEnable` and the fault injection flags |
| `PRG_Plant` | Simulation | change | Reads its flags from `GVL_Sim`, more injections |
| `PRG_Main` | Coordination | change | Only modes, routing, alarms, status |

No interface (`I_`) in this project: there is one valve type and one pump, so an interface would add code without showing anything new. Interfaces are shown in `03_oop_basics/05_interfaces` and `05_design_patterns`.

## 4. IO List

| Signal | Dir | Device | Meaning | Fail safe |
| --- | --- | --- | --- | --- |
| `g_iLevelRaw` | In | LT101 | Level 0 - 27648 = 0 - 100 % | Out of range = signal bad |
| `g_xLevelBelowHighHigh` | In | LSHH101 | TRUE = level below high high | Broken wire = trip |
| `g_xPumpOverloadOk` | In | P101 | TRUE = overload relay not tripped | Broken wire = trip |
| `g_xEmergencyStopOk` | In | E-stop circuit | TRUE = not pressed | Broken wire = stop |
| `g_xV101OpenSwitch` | In | V101 | Open end switch | |
| `g_xV101ClosedSwitch` | In | V101 | Closed end switch | |
| `g_xV102ClosedSwitch` | In | V102 | Closed end switch (no open switch fitted) | |
| `g_xV101Coil` | Out | V101 | Coil, spring return | Off = closed |
| `g_xV102Coil` | Out | V102 | Coil, spring return | Off = closed |
| `g_rP101Speed` | Out | P101 | Speed reference 0 - 100 % | 0 = stopped |

The emergency stop is cut by its own hardwired circuit. The PLC only reads its state, raises the alarm and moves the station to Fault; the PLC logic is not the safety function.

## 5. State Machine: FB_FillStation

`EN_FillStationState`, qualified and strict:

| Value | State | Outputs | Leaves When | Timeout |
| --- | --- | --- | --- | --- |
| 0 | Idle | all off | Start, mode Auto, no fault, V102 Closed -> OpenInlet | none (waiting) |
| 10 | OpenInlet | V101 open | V101 Open -> Filling | 3 s |
| 20 | Filling | V101 open, P101 runs | level >= batch level -> CloseInlet | 20 s |
| 30 | CloseInlet | P101 ramps down; V101 stays open until P101 at 0, then closes | P101 at 0 and V101 Closed -> Draining | 5 s |
| 40 | Draining | V102 open | level < 1 % -> Done (batch counter + 1) | 15 s |
| 50 | Done | all off | Start, no fault, V102 Closed -> OpenInlet; mode Manual -> Idle | none (waiting) |
| 60 | Holding | P101 ramps down, then V101 and V102 close | P101 at 0, V101 and V102 Closed -> Held | 5 s |
| 65 | Held | all off | Resume -> resume step; Stop -> Idle | none (waiting) |
| 70 | Stopping | P101 ramps down, then V101 and V102 close | P101 at 0, V101 and V102 Closed -> Idle (aborted counter + 1) | 5 s |
| 90 | Fault | P101 hard stop (speed 0 at once), V101 and V102 coils off | Reset, no fault alarm active, P101 at 0 -> Idle | none (waiting) |

Transitions that apply to every state, highest first:

1. A fault alarm active or a step timeout -> Fault, from any state except Fault.
2. Stop command -> Stopping, from every running step and from Holding and Held.
3. Hold command -> Holding, from OpenInlet, Filling, CloseInlet and Draining.
4. Unknown state value (`ELSE`) -> Fault.

Resume step after Held: OpenInlet and Filling resume at OpenInlet (the inlet must be open again before the pump runs); CloseInlet resumes at CloseInlet; Draining resumes at Draining.

Rules carried into the code:

- Every running step and every transition state (Holding, Stopping) has its own timeout from `ST_FillStationCfg`; the timeout reason is kept in `o_eTimeoutState` for the HMI.
- Step timeouts are longer than the device timeouts (V101 stroke 1 s x 1.5 = 1.5 s), so a stuck valve shows as a valve fault, not a step timeout.
- Outputs are written from the state only, in one place after the `CASE`.
- Entry actions run once per state change (`l_xStateEntry`), the step timer restarts there.
- Fault is left only by Reset, never directly by Start. A new batch then needs a Start from Idle.
- Start from Idle or Done is accepted only while V102 is confirmed Closed (added 2026-12-07, decided by Ridvan), so a new batch never fills while the tank still drains. `o_xReadyToStart` (HMI `g_stStatus.xReadyToStart`) shows when a Start is accepted; a Start edge that comes too early is not stored, the operator presses again. No extra timeout is needed: a V102 that never confirms Closed is caught by its own stroke supervision (V102 fault, alarm 8).
- A Reset edge in Fault stays valid for 500 ms, so the alarms acknowledged by the same press can clear first.
- Interlocks inside the station, independent of the alarm manager: P101 runs only while V101 is confirmed Open, LSHH101 is not tripped and there is no overload.

Timeout values fit the simulation rates (fill about 20 %/s, drain about 30 %/s). On real hardware they come from commissioning.

Manual mode (Idle and Done only): the HMI may open V101, open V102 and run P101 one by one. The same interlocks apply, and the manual pump command also needs the manual V101 open command, so closing V101 by hand stops the pump first. Leaving Idle or Done ends manual commands. Switching to Manual while a batch runs is refused.

## 6. Faults and Alarms

Device faults and safe states:

| Device | Fault Enum | Faults | Alarm | Safe State |
| --- | --- | --- | --- | --- |
| V101 | `EN_ValveFault` | TravelTimeout, SwitchConflict, UnexpectedMove, InvalidSetup | 5 | Coil off, spring closes |
| V102 | `EN_ValveFault` | TravelTimeout, UnexpectedMove, InvalidSetup | 8 | Coil off, spring closes |
| P101 | `EN_PumpFault` | Overload | 3 | Speed 0 at once, held at 0 until the ramp is at 0 |
| P101 | `EN_PumpFault` | InvalidSetup | 9 | Same as above |
| LT101 | `EN_AnalogFault` | UnderRange, OverRange, InvalidRange | 4 | Level value frozen at the last good value |
| LSHH101 | trip (filtered) | High high level | 2 | Pump interlocked off, station to Fault |
| E-stop | trip | Pressed | 6 | Station to Fault; the hardwired circuit cuts the outputs |
| Station | `EN_FillStationState.Fault` | Step timeout | 7 | All outputs off, as in section 5 |

Alarm list (`EN_AlarmIdx`, table order):

| No | Alarm | Class | Latching | Station Reaction |
| --- | --- | --- | --- | --- |
| 1 | Tank T100 Level High (>= 85 %) | Warning | no | none |
| 2 | Tank T100 Float Switch High High | Fault | yes | Fault |
| 3 | Feed Pump P101 Overload | Fault | yes | Fault |
| 4 | Level Transmitter LT101 Signal Bad | Fault | yes | Fault |
| 5 | Inlet Valve V101 Fault | Fault | yes | Fault |
| 6 | Emergency Stop Pressed | Fault | yes | Fault |
| 7 | Fill Station Step Timeout | Fault | yes | Fault |
| 8 | Drain Valve V102 Fault | Fault | yes | Fault |
| 9 | Feed Pump P101 Setup Invalid | Fault | yes | Fault |

Changes against today, approved 2026-12-06: alarm 5 is split into V101 (5) and V102 (new 8), so the operator sees which valve failed; alarm 7 moves from Warning to Fault, because a timeout now stops the station in Fault and must be acknowledged. Alarm 9 was added after the cross-check in section 10 (approved 2026-12-06): before it, a bad pump setup had no alarm of its own.

Acknowledge: one Reset command acknowledges the alarm manager, resets the valve and pump faults (rising edge, only when the cause is gone) and lets the station leave Fault. A valve UnexpectedMove fault (an end switch lost) resets only while the valve is confirmed at an end again. A step timeout is a past event: one Reset clears it.

End switch faults and when they are caught. A switch can fail in two ways: it never comes on (lost) or it stays on (stuck on). While the valve rests at the far end, a lost switch reads exactly like a healthy one, so no logic can see it then. It is caught at the next stroke towards that switch, and that stroke is always supervised:

| Switch Fault | Caught at Once While | Otherwise Caught at | Alarm |
| --- | --- | --- | --- |
| V101 open switch lost | V101 is open (UnexpectedMove) | Next opening: travel timeout in OpenInlet or in Manual | 5 |
| V101 closed switch lost | V101 is closed (UnexpectedMove) | Next closing: travel timeout in CloseInlet, Holding or Stopping | 5 |
| V102 closed switch lost | V102 is closed (UnexpectedMove) | End of Draining, when V102 closes | 8 |
| V101 open switch stuck on | V101 is closed (SwitchConflict) | Next closing: SwitchConflict when the closed switch comes | 5 |
| V101 closed switch stuck on | V101 is open (SwitchConflict) | Next opening: SwitchConflict when the open switch comes | 5 |
| V102 closed switch stuck on | V102 is commanded open: the estimate stays at closed, travel timeout | Next Draining, only if Draining lasts longer than the V102 travel timeout (1.5 x stroke) | 8 |

V102 has no open switch, so a closed switch stuck on is caught only by its travel timeout. When the tank empties faster than 1.5 x the V102 stroke, Draining ends first and the fault stays hidden; the regression showed this with a 2 s stroke (timeout 3 s) and a 2.3 s drain. Commissioning check 14 covers it.

A hidden switch fault is never a hazard in between: P101 runs only while V101 is confirmed Open, and every valve stroke is supervised. Catching these faults while the valve rests would need a second signal, for example a position transmitter instead of end switches. That is a hardware choice, not a gap in the code.

## 7. Simulation and Test Paths

`PRG_Plant` runs only while `GVL_Sim.g_xEnable` is TRUE. Valve switches follow the coils after `GVL_Sim.g_tValveTravel` (500 ms by default; the switch fault tests set 2 s together with a 2 s valve stroke in `stV101` / `stV102`, to hold OpenInlet, CloseInlet, Holding and Stopping long enough to inject a fault there; the V102 stuck on tests keep the V102 stroke at 1 s, see section 6); level rises with pump speed while V101 is open and falls while V102 is open.

Fault injection flags in `GVL_Sim`, each reaching one path:

| Flag | Effect | Path Reached |
| --- | --- | --- |
| `g_xInjectOverload` | Overload relay trips | Alarm 3, Fault |
| `g_xInjectEmergencyStop` | E-stop pressed | Alarm 6, Fault |
| `g_xInjectHighHigh` | Float switch trips | Alarm 2, Fault |
| `g_xInjectLevelWireBreak` | Raw value below range | Alarm 4, Fault |
| `g_xInjectLevelHigh` | LT101 reads 90 % (simulated level unchanged) | Alarm 1, warning only |
| `g_xInjectV101Stuck` | V101 open switch never comes | Valve TravelTimeout, alarm 5, Fault |
| `g_xInjectV101CloseStuck` | V101 closed switch never comes | Valve UnexpectedMove or TravelTimeout, alarm 5, Fault; with a 5 s stroke the CloseInlet, Holding and Stopping timeouts |
| `g_xInjectV102Stuck` | V102 closed switch never comes | Valve TravelTimeout, alarm 8, Fault |
| `g_xInjectV101OpenSwitchOn` | V101 open switch always on | SwitchConflict while V101 is closed, alarm 5, Fault |
| `g_xInjectV101ClosedSwitchOn` | V101 closed switch always on | SwitchConflict while V101 is open, alarm 5, Fault |
| `g_xInjectV102ClosedSwitchOn` | V102 closed switch always on | Travel timeout when V102 opens, alarm 8, Fault |
| `g_xInjectNoInflow` | Pump runs but level does not rise | Filling timeout, alarm 7, Fault |
| `g_xInjectDrainBlocked` | V102 open but level does not fall | Draining timeout, alarm 7, Fault |

Setup faults are configuration errors, not field faults, so they have no flag in `GVL_Sim` (control code never reads it). The test writes the setup instead: `PRG_Main.stStationCfg.stPump.rRateUp := 0` reaches alarm 9; a zero valve stroke time in `stV101` / `stV102` reaches alarm 5 / 8.

Hold, Resume, Stop and Manual are reached through `GVL_Hmi.g_stCmd`. Every row in sections 5 and 6 gets one simulation test before the work is reported as done.

## 8. What Each Module Shows

| Module | Principle |
| --- | --- |
| `FB_ValveActuator`, `FB_PumpDrive`, `FB_AnalogInput` | One FB, many instances; setup struct instead of hard coded values; own fault enum and safe state |
| `FB_FillStation` | State machine on a strict enum with Hold, Stop, Fault and a timeout per step; outputs from the state only |
| `PRG_Main` | Coordination only: modes and routing, no device logic |
| `FB_AlarmManager` | Central alarms: enum IDs, classes, latch, acknowledge |
| `PRG_Plant` | Separate simulation layer with fault injection |
| `GVL_Hmi` | HMI reads status and writes commands, never field signals |

## 9. Gaps in the Current Code

| No | Gap Today | Fix | Section |
| --- | --- | --- | --- |
| 1 | No Hold state | New states Holding and Held; Resume goes back to the step in the resume rule | 5 |
| 2 | No controlled Stop | New state Stopping: pump ramps down, valves close, batch counted as aborted, then Idle | 5 |
| 3 | `Stopped` mixes operator stop and fault | Stopping for the operator, Fault for alarms and timeouts | 5 |
| 4 | Start leaves `Stopped` directly, without a Reset | Fault is left only by Reset, with no fault alarm active and the pump ramp at 0 | 5 |
| 5 | One timeout (`i_tStepTimeout`) for every step | Own timeout per step and for Holding / Stopping in `ST_FillStationCfg` | 5 |
| 6 | `PRG_Main` owns the devices | `FB_FillStation` owns V101, V102, P101, LT101 and LSHH101 | 2, 3 |
| 7 | Level scaling and signal check in `PRG_Main` | New `FB_AnalogInput` with `EN_AnalogFault` | 3, 6 |
| 8 | Pump lockout in `PRG_Main` | New `FB_PumpDrive` with `EN_PumpFault` and the hard stop | 3, 6 |
| 9 | Pump interlock to V101 only in the step logic | Station interlock: P101 runs only while V101 is Open and LSHH101 is not tripped; V101 stays open until P101 is at 0 | 5 |
| 10 | No operating modes | `EN_OperatingMode` Auto / Manual, managed by `PRG_Main`; Manual only in Idle and Done | 3, 5 |
| 11 | Operator commands are locals of `PRG_Main` | `GVL_Hmi.g_stCmd` and `GVL_Hmi.g_stStatus` | 2, 3 |
| 12 | Simulation switch is a local of `PRG_Plant` | `GVL_Sim.g_xEnable` | 7 |
| 13 | Only overload and E-stop can be injected | 10 injection flags in `GVL_Sim`, at least one per alarm path | 7 |
| 14 | Alarm 5 joins both valves | Alarm 5 = V101, new alarm 8 = V102 (approved 2026-12-06) | 6 |
| 15 | Alarm 7 is a Warning although it stops the batch | Alarm 7 is a Fault (approved 2026-12-06) | 6 |
| 16 | Names `FB_BatchSequence`, `EN_BatchStep` | Renamed to `FB_FillStation`, `EN_FillStationState` | 3 |
| 17 | A bad pump setup has no alarm (found by the cross-check) | Alarm 9 Feed Pump P101 Setup Invalid | 6, 10 |
| 18 | Alarm 1 has no simulation trigger (found by the cross-check) | `g_xInjectLevelHigh` | 7, 10 |
| 19 | A valve fault from a lost end switch cleared on Reset with the switch still lost, then came back 1.5 s later (found by the full regression) | Reset of UnexpectedMove only while the valve is confirmed at an end | 6 |
| 20 | Four step timeouts could not be reached in simulation | `g_xInjectV101CloseStuck` plus a 5 s stroke write | 7, 10 |
| 21 | An end switch stuck on could not be injected, so SwitchConflict was never tested | `g_xInjectV101OpenSwitchOn`, `g_xInjectV101ClosedSwitchOn`, `g_xInjectV102ClosedSwitchOn` | 6, 7 |
| 22 | OpenInlet lasts 0.5 s in simulation, too short to inject a fault there | `GVL_Sim.g_tValveTravel`, set to 2 s by the test | 7 |
| 23 | Timing and IO behaviour of the real PLC and field cannot be shown in simulation | Commissioning checks | 11 |
| 24 | A stuck on V102 closed switch stays hidden when Draining is shorter than the V102 travel timeout (found by the switch fault regression) | Documented limit and commissioning check 14; a V102 open switch would remove it (hardware choice) | 6, 11 |
| 25 | Start at Done was accepted while V102 was still closing, so a new batch could fill while the tank drained (found by the full regression, approved 2026-12-07) | Start accepted only while V102 is confirmed Closed (`o_xReadyToStart`); a refused Start is not stored | 5 |

## 10. Cross-Check Before Review

Done before the sheet goes to review. Every line must hold.

Every device fault has an alarm:

| Fault Source | Alarm |
| --- | --- |
| `EN_ValveFault` of V101 (all values except None) | 5 |
| `EN_ValveFault` of V102 (all values except None) | 8 |
| `EN_PumpFault.Overload` | 3 |
| `EN_PumpFault.InvalidSetup` | 9 |
| `EN_AnalogFault` of LT101 (all values except None) | 4 |
| LSHH101 trip | 2 |
| E-stop | 6 |
| Station step timeout | 7 |

Every alarm has a simulation trigger:

| Alarm | Trigger |
| --- | --- |
| 1 | `g_xInjectLevelHigh` |
| 2 | `g_xInjectHighHigh` |
| 3 | `g_xInjectOverload` |
| 4 | `g_xInjectLevelWireBreak` |
| 5 | `g_xInjectV101Stuck`, `g_xInjectV101CloseStuck`, `g_xInjectV101OpenSwitchOn`, `g_xInjectV101ClosedSwitchOn` (setup fault: zero stroke time in `stV101`) |
| 6 | `g_xInjectEmergencyStop` |
| 7 | `g_xInjectNoInflow`, `g_xInjectDrainBlocked` |
| 8 | `g_xInjectV102Stuck`, `g_xInjectV102ClosedSwitchOn` (setup fault: zero stroke time in `stV102`) |
| 9 | Setup write `stPump.rRateUp := 0` |

Every state has an exit and a timeout, or is a waiting state:

| State | Exits | Timeout |
| --- | --- | --- |
| Idle | Start, Fault | waiting |
| OpenInlet | Filling, Holding, Stopping, Fault | 3 s |
| Filling | CloseInlet, Holding, Stopping, Fault | 20 s |
| CloseInlet | Draining, Holding, Stopping, Fault | 5 s |
| Draining | Done, Holding, Stopping, Fault | 15 s |
| Done | OpenInlet, Idle (Manual), Fault | waiting |
| Holding | Held, Stopping, Fault | 5 s |
| Held | resume step, Stopping, Fault | waiting |
| Stopping | Idle, Fault | 5 s |
| Fault | Idle (Reset) | waiting |

With the normal 1 s stroke the valve's own travel timeout (1.5 s) fires before the OpenInlet, CloseInlet, Holding and Stopping timeouts. The test reaches those four step timeouts by writing a 5 s stroke (`stV101.tStroke := T#5S`, valve timeout 7.5 s) together with `g_xInjectV101Stuck` or `g_xInjectV101CloseStuck`.

## 11. Commissioning Checks on the Real PLC

The simulation proves the logic, not the hardware. These checks are done on the real controller and in the field, and each result is written down with its measured value.

| No | Check | How | Pass When |
| --- | --- | --- | --- |
| 1 | Task cycle time | Task monitor of the cyclic task over one full batch | Average and maximum stay well below the 20 ms cycle, no overrun |
| 2 | IO mapping | Force each input in the field, watch `GVL_Io`; drive each output once in Manual | Every signal in section 4 reaches the right variable, nothing swapped |
| 3 | Fail-safe wiring | Pull the wire of LSHH101, the overload contact and the E-stop input | Each reads FALSE and raises its alarm (2, 3, 6) |
| 4 | LT101 range | Apply 0 %, 100 % and an open loop at the transmitter input | 0 and 27648 raw match the tank, open loop raises alarm 4 |
| 5 | Real valve stroke times | Time V101 and V102 open and close with their switches, five strokes each | `tStroke` set to the slowest stroke; the 1.5 x travel timeout has margin |
| 6 | End switch bounce | Watch the switch inputs during strokes and at rest with pump running | No UnexpectedMove from vibration; if it comes, add a filter before the valve FB |
| 7 | Step timeouts | Run full batches with the real tank and pump | Each step ends well inside its timeout in section 5 |
| 8 | Pump ramp | Record speed reference and actual speed of P101 | Ramp rates in `stPump` reached, no overload trip on start |
| 9 | LSHH101 trip filter | Lift the float by hand for a short and a long time | Short pulses ignored, a trip of 100 ms or more stops the pump |
| 10 | Reset window | Press Reset once with a cleared fault | Alarms acknowledged and station in Idle with one press |
| 11 | Power loss | Switch the PLC supply off in Filling, then on | Station starts in Idle, outputs off, no alarm, valves closed |
| 12 | E-stop circuit | Press the E-stop in every step | The hardwired circuit cuts the outputs; the PLC shows alarm 6 |
| 13 | Simulation off | Check `GVL_Sim.g_xEnable` and that `PRG_Plant` writes nothing | FALSE on the real controller |
| 14 | V102 drain time against its stroke | Time a full Draining from the batch level with the real tank | Draining lasts clearly longer than 1.5 x the V102 stroke; if not, a stuck on V102 closed switch is never caught (section 6) |
| 15 | Signal polarity | Put each BOOL input of section 4 in its healthy state, then in its tripped state | TRUE when healthy (LSHH101 below high high, overload relay not tripped, E-stop not pressed); each end switch TRUE only at its own end |
| 16 | Every alarm on site | Raise each of the 9 alarms of section 6 at its device or input | Right text and class, horn, acknowledge and reset as in the simulation; the station goes to the safe state of section 6 |
| 17 | Start after a batch | Press Start at Done at once, then again after V102 shows Closed | First press refused (HMI not ready), no inlet opens; second press starts the batch |

## 12. Template for the Other Projects

Every project gets a `DESIGN.md` with sections 1 to 11. A section that does not apply says so in one line (for example "No state machine" in `04_reusable_blocks/01_fb_debounce`). Section 9 is always the same table: No, Gap Today, Fix, Section where the fix is specified. The five projects whose plant model lives inside `PRG_Main` get their own `PRG_Plant` and `GVL_Sim` as in section 7.
