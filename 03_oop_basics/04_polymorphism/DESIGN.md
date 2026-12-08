# Design Sheet: 03_oop_basics/04_polymorphism

Status: approved 2026-12-06 (all six open choices answered yes); implemented 2026-12-07; changes made during implementation are in section 12.
Template: `06_integration_example/DESIGN.md`, sections 1 to 11.

## 1. Scenario

Inlet valve V101, feed pump P101 and tank heater E101 are three different blocks derived from one abstract actuator with abstract `Activate` and `Deactivate`. One list of pointers to the base type switches all of them on or off with the same call; each block runs its own method. `Toggle`, written once in the base, calls the right method through `THIS^`. The heater refuses to switch on, and drops out, while it is not covered with water.

The project shows one concept, so it stays small.

## 2. Layers

```
 HMI           PRG_Main operator variables (all on, all off, toggle valve, water present)
                    |
 Coordination  PRG_Main: pointer list, one loop for all actuators
                    |
 Device        FB_Valve, FB_Pump, FB_Heater  (all EXTENDS FB_Actuator)
```

No field, alarm or simulation layer: the water level is an operator value. Task: one cyclic task, 20 ms.

## 3. Object List

| Object | Layer | State | Job |
| --- | --- | --- | --- |
| `FB_Actuator` and its methods | Device | keep | Abstract base |
| `FB_Valve`, `FB_Pump`, `FB_Heater` and their methods | Device | change | `FB_Pump` limits its speed to 0 - 100 % |
| `EN_ActuatorIdx` | Coordination | keep | List index |
| `PRG_Main` | Coordination | change | Cyclic calls first, commands after; pointer checked before use |

## 4. IO List

No field IO.

## 5. State Machine

No state machine.

## 6. Faults

No faults. The heater refusing `Activate` without water is the interlock shown by the example; `uiAccepted` counts the actuators that accepted.

## 7. Simulation and Test Paths

No plant simulation needed: the test writes the operator variables and runs exact cycles.

Test plan for Phase 2:

1. All on with water: three accepted; without water: two accepted, heater off.
2. Water lost while heating: heater drops out in the same cycle.
3. Water arriving and All on in the same cycle: heater accepts (fix of gap 1).
4. All off; Toggle on V101 twice.
5. Pump speed 150 % gives 100 %.
6. Command counters count every `Activate` call.

## 8. What Each Module Shows

| Module | Principle |
| --- | --- |
| `FB_Actuator` | Abstract FB and abstract methods; a concrete method (`Toggle`) that uses late binding through `THIS^` |
| `PRG_Main` | One loop over pointers to the base type drives three different blocks |

## 9. Gaps in the Current Code

| No | Gap Today | Fix | Section |
| --- | --- | --- | --- |
| 1 | `PRG_Main` calls the methods before the cyclic calls, so `FB_Heater.Activate` reads the water input of the previous cycle | Cyclic calls (inputs) first, then the commands | 3, 7 |
| 2 | Pointers are used without a check | No check needed: the list is filled with `ADR()` right before the loop every cycle (section 12) | 3 |
| 3 | `FB_Pump` passes any speed to the output | Limit to 0 - 100 % | 3, 7 |

## 10. Cross-Check Before Review

No faults, alarms or states, so the three checks do not apply.

## 11. Commissioning Checks on the Real PLC

Teaching example without a real plant: not applicable.

## 12. Changes Made During Implementation

- Gap 2 is closed without a pointer check, decided by Ridvan on 2026-12-07: `PRG_Main` fills the list with `ADR()` in every cycle, right before the loop, so no entry can be 0 and the check could never act. A check is needed again if the list is ever filled anywhere else.
