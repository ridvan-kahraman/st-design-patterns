# Design Sheet: 05_design_patterns/06_adapter

Status: approved 2026-12-06 (all six open choices answered yes); implemented 2026-12-07.
Template: `06_integration_example/DESIGN.md`, sections 1 to 11.

## 1. Scenario

The station drives its motors through one contract, `I_Motor`. Mixer M101 has a direct starter with a contactor and fits the contract as it is. Feed pump P101 runs on an older drive block that speaks a control word and a status word in tenths of a hertz. An adapter wraps that old block so it looks like any other `I_Motor`, including its faults and their reset. A plant simulation plays the drive and the contactor, so every fault can be reached without hardware.

The project shows the adapter pattern; it has no sequence.

## 2. Layers

```
 HMI           PRG_Main operator variables (run, speed, reset, status)
                    |
 Coordination  PRG_Main: one loop over the I_Motor array
                    |
 Device        FB_DirectStarter (IMPLEMENTS I_Motor)
               FB_VfdAdapter (IMPLEMENTS I_Motor)  --wraps-->  FB_LegacyVfd
                    |
 Field         GVL_Io (M101 contactor and feedback, P101 drive telegram)
                    ^
 Simulation    PRG_Plant: drive and contactor answers, fault injection; on / off by GVL_Sim.g_xEnable
```

Task: one cyclic task, 20 ms, call order `PRG_Plant`, then `PRG_Main`.

## 3. Object List

| Object | Layer | State | Job |
| --- | --- | --- | --- |
| `I_Motor` | Device | change | Adds `HasFault` (property) and `Reset` (method) |
| `FB_DirectStarter` | Device | change | Feedback supervision, fault, reset |
| `FB_VfdAdapter` | Device | change | Maps fault and ready bits to `HasFault`, `Reset` to control word bit 7, clears the run bit on a fault |
| `FB_LegacyVfd` | Device | change | Keeps its control word / status word interface; the drive behaviour inside it moves to `PRG_Plant`, it now copies the words to and from the drive telegram |
| `ST_VfdTelegram` | Field | new | Control word, setpoint, status word, actual frequency of one drive |
| `EN_MotorIdx` | Coordination | keep | |
| `GVL_Io` | Field | new | Field signals |
| `GVL_Sim` | Simulation | new | `g_xEnable`, `g_tContactorDelay`, injection flags |
| `PRG_Plant` | Simulation | new | Drive and contactor model |
| `PRG_Main` | Coordination | change | Start and Stop on command edges, Reset through the interface |

Today `FB_LegacyVfd` is itself a drive model (running follows the run bit), so simulation sits inside device code, and `PRG_Main` wires the mixer contactor to its own feedback.

## 4. IO List

| Signal | Dir | Device | Meaning | Fail Safe |
| --- | --- | --- | --- | --- |
| `g_xM101Contactor` | Out | M101 | Contactor coil | Off = stopped |
| `g_xM101Feedback` | In | M101 | Contactor auxiliary contact | |
| `g_stP101Telegram.wControl` | Out | P101 drive | Bit 0 Run, bit 1 Reverse, bit 7 Fault Reset | Bit 0 off = stop |
| `g_stP101Telegram.iSetpoint` | Out | P101 drive | Frequency setpoint (0.1 Hz) | |
| `g_stP101Telegram.wStatus` | In | P101 drive | Bit 0 Ready, bit 1 Running, bit 3 Fault | |
| `g_stP101Telegram.iActual` | In | P101 drive | Actual frequency (0.1 Hz) | |

## 5. State Machine

No state machine: each motor is a run latch behind the interface.

## 6. Faults

| Device | Fault | Detected When | Safe State |
| --- | --- | --- | --- |
| M101 | Feedback missing | Contactor on, no feedback for longer than `i_tFeedbackTime` (1 s) | Contactor off |
| M101 | Feedback stuck | Contactor off, feedback on for longer than `i_tFeedbackTime` | Contactor off |
| P101 | Drive fault | Status bit 3 | Run bit cleared; the drive stops itself |
| P101 | Drive not ready | Status bit 0 off | Run bit cleared |

Both reach the station as `HasFault`; the interface keeps one BOOL on purpose, because the station only needs to know that the motor cannot run. The fault detail stays inside each block.

Reset through `I_Motor.Reset()`: the starter clears its fault only when feedback agrees with the contactor; the adapter sends bit 7 for one call and the drive clears its fault bit when the cause is gone. After a reset no motor restarts by itself: `PRG_Main` sends Start and Stop only on the edges of `xRun` (today it sends Start every cycle while `xRun` is TRUE, so a reset would restart the motor at once).

No alarm manager in this project.

## 7. Simulation and Test Paths

The drive model sets Running and the actual frequency one ramp behind the run bit and setpoint; the contactor feedback follows the coil after `GVL_Sim.g_tContactorDelay` (100 ms).

| Flag | Effect | Path Reached |
| --- | --- | --- |
| `g_xInjectP101DriveFault` | Drive sets status bit 3 until reset with the flag off | P101 `HasFault`, run bit cleared |
| `g_xInjectP101NotReady` | Drive clears status bit 0 | P101 `HasFault` |
| `g_xInjectM101NoFeedback` | Feedback never comes | M101 feedback missing |
| `g_xInjectM101FeedbackStuck` | Feedback always on | M101 feedback stuck |

Test plan for Phase 2:

1. Run and stop both motors through the loop; speed 0, 50, 100 % and 150 % (limited) to tenths of a hertz; `uiRunning`.
2. Every flag while stopped and while running.
3. Reset with the cause present (fault stays) and gone (fault clears); no restart until a new `xRun` edge.
4. Combined: both motors faulted, one reset for both.
5. The station loop never touches the control word: only `I_Motor` calls in `PRG_Main`.
6. Simulation off: `PRG_Plant` writes nothing.

## 8. What Each Module Shows

| Module | Principle |
| --- | --- |
| `FB_VfdAdapter` | Adapter: an old interface (words, tenths of a hertz) made to fit a new contract (methods, percent), faults included |
| `I_Motor`, `PRG_Main` | Station code works against the interface only |
| `PRG_Plant`, `GVL_Sim` | Separate simulation layer |

## 9. Gaps in the Current Code

| No | Gap Today | Fix | Section |
| --- | --- | --- | --- |
| 1 | Mixer feedback wired to its own contactor in `PRG_Main` (plant model in the coordinator) | `PRG_Plant`, `GVL_Io` | 2, 7 |
| 2 | `FB_LegacyVfd` simulates the drive inside device code | Drive model in `PRG_Plant`; the block copies words to and from `ST_VfdTelegram` | 3, 7 |
| 3 | `I_Motor` has no fault or reset, so the adapter cannot show how faults are translated | `HasFault`, `Reset` | 3, 6 |
| 4 | Drive fault bit 3 and reset bit 7 are documented but never used | Mapped in the adapter | 6 |
| 5 | Direct starter has no feedback supervision | Feedback timer, fault, reset | 6 |
| 6 | Start sent every cycle: a motor would restart right after a reset | Start and Stop on the edges of `xRun` | 6 |

## 10. Cross-Check Before Review

| Fault | Shown In | Trigger |
| --- | --- | --- |
| P101 drive fault | `aiMotors[FeedPump].HasFault` | `g_xInjectP101DriveFault` |
| P101 not ready | `aiMotors[FeedPump].HasFault` | `g_xInjectP101NotReady` |
| M101 feedback missing | `aiMotors[Mixer].HasFault` | `g_xInjectM101NoFeedback` |
| M101 feedback stuck | `aiMotors[Mixer].HasFault` | `g_xInjectM101FeedbackStuck` |

No alarms and no states.

## 11. Commissioning Checks on the Real PLC

Teaching example without a real plant. If this code is wired to real devices, these IO checks are done on site and each result is written down with its measured value. The full list for a whole station is in `06_integration_example/DESIGN.md`, section 11.

| No | Check | How | Pass When |
| --- | --- | --- | --- |
| 1 | IO mapping and polarity | Force or operate each signal of section 4 in the field and watch `GVL_Io` | Every signal reaches the right variable, nothing swapped; every BOOL input reads TRUE in its healthy state |
| 2 | Drive word meaning | Check bits 0, 1 and 7 of the control word and bits 0, 1 and 3 of the status word against the drive manual | Run, Reverse, Fault Reset, Ready, Running and Fault mean what section 4 says |
| 3 | Frequency scaling | Run P101 at 50 and 100 % | Setpoint and actual frequency read 25.0 and 50.0 Hz at the drive |
| 4 | Contactor feedback time | Time M101 coil to auxiliary contact, on and off | `i_tFeedbackTime` set with a clear margin above the slowest time |
| 5 | Each fault on site | Trip the drive (for example by its own test function), take its enable away, open and bridge the M101 auxiliary contact | Drive fault, not ready, feedback missing and feedback stuck each set `HasFault`; Reset clears them only with the cause gone; no motor restarts without a new run command |
| 6 | Simulation off | Check `GVL_Sim.g_xEnable` and that `PRG_Plant` writes nothing | FALSE on the real controller |
