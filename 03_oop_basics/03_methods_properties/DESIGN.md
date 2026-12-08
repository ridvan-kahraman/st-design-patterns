# Design Sheet: 03_oop_basics/03_methods_properties

Status: approved 2026-12-06 (all six open choices answered yes); implemented 2026-12-07; changes made during implementation are in section 12.
Template: `06_integration_example/DESIGN.md`, sections 1 to 11.

## 1. Scenario

Storage tank T100 is one block with methods and properties: `Volume`, `FreeVolume` and `HighCount` are read only properties, `Capacity` and `HighLimit` have checked setters, `CanAccept` tells whether a delivery fits below the high limit and `ResetStatistics` clears the counter. The operator writes the level and asks the block.

The project shows one concept, so it stays one block with a caller.

## 2. Layers

```
 HMI           PRG_Main operator variables, written from the online view
                    |
 Coordination  PRG_Main: property reads and writes, method calls
                    |
 Device        FB_Tank
```

No field, alarm or simulation layer: the level is an operator value. Task: one cyclic task, 20 ms.

## 3. Object List

| Object | Layer | State | Job |
| --- | --- | --- | --- |
| `FB_Tank` and its methods and properties | Device | change | Level limited to 0 - 100 % before any volume is calculated |
| `PRG_Main` | Coordination | keep | |

## 4. IO List

No field IO.

## 5. State Machine

No state machine.

## 6. Faults

No faults. Rejected writes are part of the example: `Capacity` ignores 0 or less, `HighLimit` is limited to 0 - 100 %.

## 7. Simulation and Test Paths

No plant simulation needed: the test writes the level and runs exact cycles.

Test plan for Phase 2:

1. `Volume`, `FreeVolume` at 0, 40, 90 and 100 %; level -10 % and 120 % are treated as 0 % and 100 %.
2. `Capacity` write 2000 accepted, 0 and -5 ignored; `HighLimit` write 150 gives 100, -5 gives 0.
3. `CanAccept` with 0, a fitting and a too large delivery.
4. `HighCount` counts each rising crossing once; `ResetStatistics` clears it.
5. Method call before and after the cyclic call in the same cycle gives the same result.

## 8. What Each Module Shows

| Module | Principle |
| --- | --- |
| `FB_Tank` | METHODs for commands, PROPERTYs for state; read only property, checked setter, a method that uses a property |

## 9. Gaps in the Current Code

| No | Gap Today | Fix | Section |
| --- | --- | --- | --- |
| 1 | A level outside 0 - 100 % gives a negative or too large `Volume` | Level limited to 0 - 100 % in `Volume` and `FreeVolume` | 3, 7 |

## 10. Cross-Check Before Review

No faults, alarms or states, so the three checks do not apply.

## 11. Commissioning Checks on the Real PLC

Teaching example without a real plant: not applicable.

## 12. Changes Made During Implementation

- `PRG_Main` has `xSetHighLimit` and `rNewHighLimit`, a test path that writes the `HighLimit` setter.
