# Design Sheet: 03_oop_basics/04_polymorphism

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

| Object | Layer | Job |
| --- | --- | --- |
| `FB_Actuator` and its methods | Device | Abstract base |
| `FB_Valve`, `FB_Pump`, `FB_Heater` and their methods | Device | `FB_Pump` limits its speed to 0 - 100 % |
| `EN_ActuatorIdx` | Coordination | List index |
| `PRG_Main` | Coordination | Cyclic calls first, commands after; pointer list filled with `ADR()` every cycle |

## 4. IO List

No field IO.

## 5. State Machine

No state machine.

## 6. Faults

No faults. The heater refusing `Activate` without water is the interlock shown by the example; `uiAccepted` counts the actuators that accepted.

## 7. Simulation and Test Paths

No plant simulation needed: the test writes the operator variables and runs exact cycles.

Test plan:

1. All on with water: three accepted; without water: two accepted, heater off.
2. Water lost while heating: heater drops out in the same cycle.
3. Water arriving and All on in the same cycle: heater accepts (decision 1).
4. All off; Toggle on V101 twice.
5. Pump speed 150 % gives 100 %.
6. Command counters count every `Activate` call.

## 8. What Each Module Shows

| Module | Principle |
| --- | --- |
| `FB_Actuator` | Abstract FB and abstract methods; a concrete method (`Toggle`) that uses late binding through `THIS^` |
| `PRG_Main` | One loop over pointers to the base type drives three different blocks |

## 9. Design Decisions

| No | Decision | Reason | Section |
| --- | --- | --- | --- |
| 1 | Cyclic calls (inputs) first, then the commands | Otherwise `FB_Heater.Activate` reads the water input of the previous cycle | 3, 7 |
| 2 | No pointer check before use | The list is filled with `ADR()` right before the loop every cycle, so no entry can be 0 (section 12) | 3 |
| 3 | `FB_Pump` limits its speed to 0 - 100 % | A speed out of range must not reach the output | 3, 7 |

## 10. Design Checks

No faults, alarms or states, so the three checks do not apply.

## 11. Commissioning Checks on the Real PLC

Teaching example without a real plant: not applicable.

## 12. Implementation Notes

- No pointer check (decision 2): `PRG_Main` fills the list with `ADR()` in every cycle, right before the loop, so no entry can be 0 and the check could never act. A check is needed again if the list is ever filled anywhere else.
