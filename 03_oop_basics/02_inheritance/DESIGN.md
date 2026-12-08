# Design Sheet: 03_oop_basics/02_inheritance

Status: approved 2026-12-06 (all six open choices answered yes); implemented 2026-12-07; changes made during implementation are in section 12.
Template: `06_integration_example/DESIGN.md`, sections 1 to 11.

## 1. Scenario

A base motor block starts and stops a contactor, counts the starts and checks the contactor feedback. Feed pump P101 extends it with a speed reference and dry run protection; agitator M201 extends it with a maximum run time. Both call `SUPER^()` first and add their own behaviour. A plant simulation answers the contactors, so the feedback faults can be reached without hardware.

The project shows inheritance on two small motors; it has no station or sequence.

## 2. Layers

```
 HMI           PRG_Main operator variables (start, stop, speed, reset), written from the online view
                    |
 Coordination  PRG_Main: one call per motor
                    |
 Device        FB_PumpMotor, FB_AgitatorMotor  (both EXTENDS FB_Motor)
                    |
 Field         GVL_Io (contactors out, feedback and dry run switch in, speed out)
                    ^
 Simulation    PRG_Plant: contactor feedback with delay, fault injection; on / off by GVL_Sim.g_xEnable
```

Task: one cyclic task, 20 ms, call order `PRG_Plant`, then `PRG_Main`.

## 3. Object List

| Object | Layer | State | Job |
| --- | --- | --- | --- |
| `FB_Motor` | Device | change | Fault code enum, reset on the rising edge only when feedback agrees with the output |
| `EN_MotorFault` | Device | new | None, FeedbackMissing, FeedbackStuck |
| `FB_PumpMotor` | Device | change | Shows a dry run stop in `o_xDryRunStop` |
| `FB_AgitatorMotor` | Device | keep | Run time limit |
| `GVL_Io` | Field | new | Field signals of P101, M201 and the suction tank |
| `GVL_Sim` | Simulation | new | `g_xEnable`, `g_tContactorDelay`, injection flags |
| `PRG_Plant` | Simulation | new | Feedback follows the contactor; today `PRG_Main` wires each motor's output to its own feedback |
| `PRG_Main` | Coordination | change | Reads and writes `GVL_Io` only |

`o_xFault` stays as the summary flag next to `o_eFault`, so the derived blocks keep their code.

## 4. IO List

| Signal | Dir | Device | Meaning | Fail Safe |
| --- | --- | --- | --- | --- |
| `g_xP101Contactor` | Out | P101 | Contactor coil | Off = stopped |
| `g_xP101Feedback` | In | P101 | Contactor auxiliary contact | |
| `g_rP101Speed` | Out | P101 | Speed reference 0 - 100 % | 0 = stopped |
| `g_xT101AboveDryRun` | In | LSL101 | TRUE = suction tank above dry run level | Broken wire = pump stops |
| `g_xM201Contactor` | Out | M201 | Contactor coil | Off = stopped |
| `g_xM201Feedback` | In | M201 | Contactor auxiliary contact | |

## 5. State Machine

No state machine: each motor is a run latch (start edge sets, stop or fault clears).

## 6. Faults

| Device | Fault | Detected When | Safe State |
| --- | --- | --- | --- |
| P101, M201 | `FeedbackMissing` | Output on, feedback off for longer than `i_tFeedbackTime` | Contactor off |
| P101, M201 | `FeedbackStuck` | Output off, feedback on for longer than `i_tFeedbackTime` | Contactor off |
| P101 | Dry run stop (not a fault) | `g_xT101AboveDryRun` FALSE while running | Contactor off, speed 0, new start needed |
| M201 | Run time stop (not a fault) | Run longer than `i_tMaxRunTime` | Contactor off, new start needed |

Reset: rising edge of `xResetFault`, only while feedback agrees with the output. Today reset is level triggered; it is already blocked while the mismatch timer is done, but an edge is the rule in every other block (06 valve and pump).

No alarm manager in this project: faults show in `o_eFault` of each motor.

## 7. Simulation and Test Paths

Feedback follows each contactor after `GVL_Sim.g_tContactorDelay` (100 ms by default).

| Flag | Effect | Path Reached |
| --- | --- | --- |
| `g_xInjectP101NoFeedback` | P101 feedback never comes | P101 FeedbackMissing |
| `g_xInjectP101FeedbackStuck` | P101 feedback always on | P101 FeedbackStuck |
| `g_xInjectM201NoFeedback` | M201 feedback never comes | M201 FeedbackMissing |
| `g_xInjectM201FeedbackStuck` | M201 feedback always on | M201 FeedbackStuck |
| `g_xInjectDryRun` | Suction tank low | P101 dry run stop |

Test plan for Phase 2:

1. Start, stop, stop priority over start, start counter (one count per real start, also when the agitator stops by run time).
2. Every flag above while stopped and while running.
3. Reset with the cause present (fault stays) and gone (fault clears); holding reset does not clear a fault that comes later.
4. Dry run during run and at start; agitator run time; start after each.
5. Combined: dry run and feedback fault together; faults on both motors, one reset.
6. Call order: derived behaviour sees the base result of the same call (`SUPER^()` first).
7. Simulation off: `PRG_Plant` writes nothing.

## 8. What Each Module Shows

| Module | Principle |
| --- | --- |
| `FB_Motor` | Base block: common start, stop, feedback check and fault code |
| `FB_PumpMotor`, `FB_AgitatorMotor` | `EXTENDS` and `SUPER^()`: derived blocks add behaviour without copying the base |
| `PRG_Plant`, `GVL_Sim` | Separate simulation layer |

## 9. Gaps in the Current Code

| No | Gap Today | Fix | Section |
| --- | --- | --- | --- |
| 1 | Plant model in `PRG_Main`: each motor's output is wired to its own feedback, so a feedback fault can never happen | `PRG_Plant` and `GVL_Sim` | 2, 7 |
| 2 | One BOOL `o_xFault` for two different faults | `EN_MotorFault` in `o_eFault` | 3, 6 |
| 3 | Fault reset is level triggered | Rising edge, only while feedback agrees with the output | 6 |
| 4 | A dry run stop is silent | `o_xDryRunStop`, cleared by the next start | 6 |
| 5 | No field signals | `GVL_Io` | 4 |

## 10. Cross-Check Before Review

| Fault | Shown In | Trigger |
| --- | --- | --- |
| P101 FeedbackMissing | `fbP101.o_eFault` | `g_xInjectP101NoFeedback` |
| P101 FeedbackStuck | `fbP101.o_eFault` | `g_xInjectP101FeedbackStuck` |
| M201 FeedbackMissing | `fbM201.o_eFault` | `g_xInjectM201NoFeedback` |
| M201 FeedbackStuck | `fbM201.o_eFault` | `g_xInjectM201FeedbackStuck` |
| P101 dry run stop | `fbP101.o_xDryRunStop` | `g_xInjectDryRun` |
| M201 run time stop | `fbM201.o_xTimeElapsed` | Run longer than `i_tMaxRunTime` |

No alarms and no states.

## 11. Commissioning Checks on the Real PLC

Teaching example without a real plant. If this code is wired to real devices, these IO checks are done on site and each result is written down with its measured value. The full list for a whole station is in `06_integration_example/DESIGN.md`, section 11.

| No | Check | How | Pass When |
| --- | --- | --- | --- |
| 1 | IO mapping and polarity | Force or operate each signal of section 4 in the field and watch `GVL_Io` | Every signal reaches the right variable, nothing swapped; every BOOL input reads TRUE in its healthy state |
| 2 | Contactor feedback time | Time contactor coil to auxiliary contact for P101 and M201, on and off | `i_tFeedbackTime` set with a clear margin above the slowest time |
| 3 | Dry run switch | Lower the suction tank below LSL101, then pull its wire | Both read FALSE, the running pump stops and needs a new start |
| 4 | Speed reference | Run P101 at 0, 50 and 100 % | The drive follows the reference |
| 5 | Each fault on site | FeedbackMissing (open the auxiliary contact circuit while running), FeedbackStuck (bridge it while stopped), on both motors | Fault shown, contactor off, Reset clears it only with the cause gone, no restart without a new start |
| 6 | M201 run time | Run M201 past its maximum run time | It stops by itself and needs a new start |
| 7 | Simulation off | Check `GVL_Sim.g_xEnable` and that `PRG_Plant` writes nothing | FALSE on the real controller |

## 12. Changes Made During Implementation

- `PRG_Main` has `tM201MaxRunTime` (3 s) instead of a fixed run time, so the feedback tests can run M201 longer than its run time limit.
