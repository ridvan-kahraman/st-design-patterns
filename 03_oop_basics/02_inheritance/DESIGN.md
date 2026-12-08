# Design Sheet: 03_oop_basics/02_inheritance

## 1. Scenario

A base motor block starts and stops a contactor, counts the starts and checks the contactor feedback. Feed pump P101 extends it with a speed reference and dry run protection; agitator M201 extends it with a maximum run time. Both call `SUPER^()` first and add their own behavior. A plant simulation answers the contactors, so the feedback faults can be reached without hardware.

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

| Object | Layer | Job |
| --- | --- | --- |
| `FB_Motor` | Device | Base block: start, stop, start counter, feedback check, fault code, reset on the rising edge only when feedback agrees with the output |
| `EN_MotorFault` | Device | None, FeedbackMissing, FeedbackStuck |
| `FB_PumpMotor` | Device | Shows a dry run stop in `o_xDryRunStop` |
| `FB_AgitatorMotor` | Device | Run time limit |
| `GVL_Io` | Field | Field signals of P101, M201 and the suction tank |
| `GVL_Sim` | Simulation | `g_xEnable`, `g_tContactorDelay`, injection flags |
| `PRG_Plant` | Simulation | Feedback follows the contactor after a delay |
| `PRG_Main` | Coordination | Reads and writes `GVL_Io` only |

`o_xFault` is a summary flag next to `o_eFault`, so the derived blocks need only one BOOL.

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

Reset: rising edge of `xResetFault`, only while feedback agrees with the output. An edge, not a level, as in every other block (06 valve and pump), so a held reset does not clear a fault that comes later.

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

Test plan:

1. Start, stop, stop priority over start, start counter (one count per real start, also when the agitator stops by run time).
2. Every flag above while stopped and while running.
3. Reset with the cause present (fault stays) and gone (fault clears); holding reset does not clear a fault that comes later.
4. Dry run during run and at start; agitator run time; start after each.
5. Combined: dry run and feedback fault together; faults on both motors, one reset.
6. Call order: derived behavior sees the base result of the same call (`SUPER^()` first).
7. Simulation off: `PRG_Plant` writes nothing.

## 8. What Each Module Shows

| Module | Principle |
| --- | --- |
| `FB_Motor` | Base block: common start, stop, feedback check and fault code |
| `FB_PumpMotor`, `FB_AgitatorMotor` | `EXTENDS` and `SUPER^()`: derived blocks add behavior without copying the base |
| `PRG_Plant`, `GVL_Sim` | Separate simulation layer |

## 9. Design Decisions

| No | Decision | Reason | Section |
| --- | --- | --- | --- |
| 1 | Plant model in `PRG_Plant` and `GVL_Sim`, not in `PRG_Main` | If each motor's output were wired to its own feedback, a feedback fault could never happen | 2, 7 |
| 2 | `EN_MotorFault` in `o_eFault` | One BOOL cannot tell the two feedback faults apart | 3, 6 |
| 3 | Fault reset on the rising edge, only while feedback agrees with the output | A held reset must not clear a fault that comes later | 6 |
| 4 | Dry run stop shown in `o_xDryRunStop`, cleared by the next start | A dry run stop must not be silent | 6 |
| 5 | Field signals in `GVL_Io` | The control code reads the same variables it would read on real hardware | 4 |

## 10. Design Checks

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

## 12. Implementation Notes

- `PRG_Main` has `tM201MaxRunTime` (3 s) instead of a fixed run time, so the feedback tests can run M201 longer than its run time limit.
