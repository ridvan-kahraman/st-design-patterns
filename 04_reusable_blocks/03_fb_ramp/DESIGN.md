# Design Sheet: 04_reusable_blocks/03_fb_ramp

## 1. Scenario

A setpoint ramp with separate rise and fall rates, based on real elapsed time so the rate does not depend on the task cycle. It soft starts feed pump P101 at 20 %/s and stops it at 40 %/s.

The project shows one reusable block, so it stays a block with a caller.

## 2. Layers

```
 Coordination  PRG_Main: run command and setpoint in, ramped speed out
                    |
 Device        FB_Ramp
```

No field, alarm or simulation layer: the run command is written by the test. Task: one cyclic task, 20 ms.

## 3. Object List

| Object | Layer | Job |
| --- | --- | --- |
| `FB_Ramp` | Device | Same block as in 06 (inside `FB_PumpDrive` there) |
| `PRG_Main` | Coordination | Run command, setpoint and rates for one ramp |

Edge cases, covered by the test: a rate of 0 holds the output where it is; a negative rate counts by its size. The caller decides what a zero rate means; 06 `FB_PumpDrive` treats it as InvalidSetup and stops the pump at once.

## 4. IO List

No field IO.

## 5. State Machine

No state machine.

## 6. Faults

No faults (see section 3 for zero and negative rates).

## 7. Simulation and Test Paths

No plant simulation needed.

Test plan:

1. Run on: 0 to 80 % in 4 s (20 %/s), within one cycle; run off: 80 to 0 % in 2 s.
2. Setpoint change while ramping, up and down; `o_xAtTarget` only at the target.
3. Same results with a 10 ms and a 50 ms task cycle (rate independent of the cycle).
4. Rate 0 holds; negative rate behaves like its size.
5. First call adds nothing.

## 8. What Each Module Shows

| Module | Principle |
| --- | --- |
| `FB_Ramp` | Reusable FB that measures real elapsed time instead of counting cycles |

## 9. Design Decisions

No extra decisions: the block is the same as in 06.

## 10. Design Checks

No faults, alarms or states, so the three checks do not apply.

## 11. Commissioning Checks on the Real PLC

Teaching example without a real plant. On a real drive: 06 check 8 (ramp rates reached, no overload trip on start).

## 12. Implementation Notes

- `PRG_Main` has `rRateUp` and `rRateDown` as variables, so a rate of 0 or below can be tested.
