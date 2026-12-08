# Design Sheet: 03_oop_basics/05_interfaces

## 1. Scenario

A bottling station has conveyor C301, mixer M301 and dosing pump P302. All three implement `I_Device` (`Start`, `Stop`, `IsRunning`) without a common base block. The station keeps them in one array of the interface, starts and stops them in one loop and counts the running ones with a function that knows only the interface. The mixer refuses to start, and stops, while its guard door is open.

The project shows one concept, so it stays small.

## 2. Layers

```
 HMI           PRG_Main operator variables (start all, stop all, door closed)
                    |
 Coordination  PRG_Main: interface array, one loop for all devices, FN_CountRunning
                    |
 Device        FB_Conveyor, FB_Mixer, FB_DosingPump  (all IMPLEMENTS I_Device)
```

No field, alarm or simulation layer: the door switch is an operator value. Task: one cyclic task, 20 ms.

## 3. Object List

| Object | Layer | Job |
| --- | --- | --- |
| `I_Device` | Device | Contract |
| `FB_Conveyor`, `FB_Mixer`, `FB_DosingPump` | Device | Implementations |
| `FN_CountRunning` | Coordination | Works on the interface only |
| `EN_DeviceIdx` | Coordination | List index |
| `PRG_Main` | Coordination | Cyclic calls first, commands after |

`I_Device` has no fault property: this example is about the contract. A contract with fault and reset is shown in `05_design_patterns/06_adapter`.

## 4. IO List

No field IO.

## 5. State Machine

No state machine.

## 6. Faults

No faults. The mixer refusing `Start` with the door open is the interlock; `uiRefused` counts the refusals.

## 7. Simulation and Test Paths

No plant simulation needed: the test writes the operator variables and runs exact cycles.

Test plan:

1. Start all with the door closed: three running, none refused; door open: two running, one refused.
2. Door opens while mixing: mixer stops in the same cycle, count drops.
3. Door closing and Start all in the same cycle: mixer starts (decision 1).
4. Stop all; `FN_CountRunning` with an empty interface entry skips it.

## 8. What Each Module Shows

| Module | Principle |
| --- | --- |
| `I_Device` | Behavior contract without inheritance |
| `PRG_Main`, `FN_CountRunning` | Array of interface references: one loop and one function for three unrelated blocks |

## 9. Design Decisions

| No | Decision | Reason | Section |
| --- | --- | --- | --- |
| 1 | Cyclic calls (inputs) first, then the commands | Otherwise `FB_Mixer.Start` reads the door input of the previous cycle | 3, 7 |

## 10. Design Checks

No faults, alarms or states, so the three checks do not apply.

## 11. Commissioning Checks on the Real PLC

Teaching example without a real plant: not applicable.
