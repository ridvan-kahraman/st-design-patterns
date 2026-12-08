# Design Sheet: 03_oop_basics/01_encapsulation

## 1. Scenario

Two filling lines each have a flow meter. One totalizer block, used twice, integrates the flow over real time into a batch volume (reset by the operator) and a total volume (never reset). Timing and sums are private to the block; the caller sees only inputs and outputs.

The project shows one concept, encapsulation, so it stays a single block with a caller.

## 2. Layers

```
 HMI           PRG_Main operator variables (line running, flow, reset), written from the online view
                    |
 Coordination  PRG_Main: two totalizer instances
                    |
 Device        FB_FlowTotalizer x2
```

No field, alarm or simulation layer: the flow rates are operator values, the block is the topic. Task: one cyclic task, 20 ms.

## 3. Object List

| Object | Layer | Job |
| --- | --- | --- |
| `FB_FlowTotalizer` | Device | Sums in private locals; outputs are copies |
| `PRG_Main` | Coordination | Two retained totalizer instances |

## 4. IO List

No field IO: flow rates and running flags are operator values in `PRG_Main`.

## 5. State Machine

No state machine: a totalizer has no steps.

## 6. Faults

No faults. A flow rate of zero or less adds nothing (documented in the block, tested).

## 7. Simulation and Test Paths

No plant simulation needed: the test writes the flow rate and running flag and runs exact cycles.

Test plan:

1. 120 l/min for 10 s adds 20 l (within one cycle of tolerance), on both instances independently.
2. Enable FALSE, flow 0 and negative flow add nothing.
3. Reset clears the batch volume only, the total keeps counting.
4. An outside write to `o_lrBatchVolume` or `o_lrTotalVolume` is overwritten on the next call by the private sum.
5. Warm reset of the simulation: batch and total survive; cold reset: both start at 0.
6. First call adds nothing (no previous time).

## 8. What Each Module Shows

| Module | Principle |
| --- | --- |
| `FB_FlowTotalizer` | Encapsulation: state only in `l_` locals, outputs are read only copies, one FB used twice with independent state |

## 9. Design Decisions

| No | Decision | Reason | Section |
| --- | --- | --- | --- |
| 1 | Sums in `l_lrBatchVolume`, `l_lrTotalVolume`; outputs copied from them at the end of every call | If the sums lived in the outputs, any caller could overwrite them (`fbFT101.o_lrTotalVolume := 0` compiles), which breaks the point of the example | 3, 7 |
| 2 | Totalizer instances declared in a `VAR RETAIN` block of `PRG_Main` | The "never reset" total must survive a warm restart | 3, 7 |

## 10. Design Checks

No faults, alarms or states, so the three checks do not apply.

## 11. Commissioning Checks on the Real PLC

Teaching example without a real plant: not applicable.
