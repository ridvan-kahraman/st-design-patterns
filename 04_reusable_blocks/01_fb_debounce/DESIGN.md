# Design Sheet: 04_reusable_blocks/01_fb_debounce

## 1. Scenario

One input filter block with separate on and off delays and a bounce counter is used twice: the tank T100 float switch, which trips fast and returns slowly against waves, and the cabinet door switch, which reacts fast both ways.

The project shows one reusable block, so it stays a block with a caller.

## 2. Layers

```
 Coordination  PRG_Main: raw signals in, filtered signals out (written / read from the online view)
                    |
 Device        FB_Debounce x2
```

No field, alarm or simulation layer: the raw signals are written by the test. Task: one cyclic task, 20 ms.

## 3. Object List

| Object | Layer | Job |
| --- | --- | --- |
| `FB_Debounce` | Device | Same block as in 06 (the LSHH101 filter there) |
| `PRG_Main` | Coordination | Two filter instances; signal names TRUE = healthy |

## 4. Signals

Both switches are named for the healthy state, as in 06 (`g_xLevelBelowHighHigh`), and wired fail safe (TRUE = healthy):

| Raw | Filtered | Meaning | On Delay | Off Delay |
| --- | --- | --- | --- | --- |
| `xLevelBelowHighRaw` | `xLevelBelowHigh` | TRUE = level below high | 1 s (slow return against waves) | 200 ms (fast trip) |
| `xDoorClosedRaw` | `xDoorClosed` | TRUE = cabinet door closed | 20 ms | 20 ms |

At start the filtered output is FALSE until the on delay has passed: a fail safe signal reads "tripped" for that time, which is the safe side. This is documented in `PRG_Main`.

## 5. State Machine

No state machine.

## 6. Faults

No faults. The bounce counter is a diagnostic, not a fault.

## 7. Simulation and Test Paths

No plant simulation needed: the test writes the raw signals and runs exact cycles, so pulses of any length can be made.

Test plan:

1. Rising and falling edge delays of both instances, measured in cycles.
2. Pulses shorter than the delay are filtered and counted once each; pulses longer pass and are not counted.
3. Chatter of several short pulses inside one delay.
4. Delay 0: output follows the raw signal in the same cycle.
5. Start up with the raw signal TRUE: output FALSE until the on delay.

## 8. What Each Module Shows

| Module | Principle |
| --- | --- |
| `FB_Debounce` | One reusable FB, behavior set per instance through inputs; no hard coded times |

## 9. Design Decisions

| No | Decision | Reason | Section |
| --- | --- | --- | --- |
| 1 | Switch names state the healthy case (`xLevelBelowHigh`, `xDoorClosed`) | A fail safe signal reads TRUE when healthy; the on and off delays are set to match | 4 |
| 2 | Start up behavior stated in a comment in `PRG_Main`, covered by test 5 | A fail safe signal reads "tripped" until the on delay has passed | 4, 7 |

## 10. Design Checks

No faults, alarms or states, so the three checks do not apply.

## 11. Commissioning Checks on the Real PLC

Teaching example without a real plant. On a real switch: record the raw signal during a fill with waves and set the delays from it (06 check 9).

## 12. Implementation Notes

- Signal names say what TRUE means (TRUE = healthy): `xLevelBelowHighRaw` / `xLevelBelowHigh`, `xDoorClosedRaw` / `xDoorClosed`.
- Filter times are variables in `PRG_Main` (`tLevelOnDelay` 1 s, `tLevelOffDelay` 200 ms, `tDoorDelay` 20 ms), so a delay of 0 can be tested.
