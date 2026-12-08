# Design Sheet: 05_design_patterns/04_command_queue

## 1. Scenario

The operator loads a small fill recipe (open inlet, start pump at 60 %, wait 1 s, stop pump, close inlet) into a command queue. An executor takes one command at a time, oldest first, and runs it. A recipe goes in whole or not at all; a stop clears the queue and switches everything off at once.

The project shows the command queue pattern: producer, queue and consumer kept apart. The outputs are plain values without feedback; a station with real devices is 06.

## 2. Layers

```
 HMI           PRG_Main operator variables (load recipe, stop all, status)
                    |
 Coordination  PRG_Main: producer (pushes the recipe), calls the executor
                    |
 Station       FB_CommandExecutor: consumer, one command at a time
                    |   (VAR_IN_OUT)
               FB_CommandQueue: Push, Pop, Clear, properties
```

No field, alarm or simulation layer: the outputs are demo values and nothing feeds back. Task: one cyclic task, 20 ms.

## 3. Object List

| Object | Layer | Job |
| --- | --- | --- |
| `FB_CommandQueue` and its methods and properties | Station | Shift queue; `Push` checks the parameters and counts refusals in `Rejected` |
| `FB_CommandExecutor` | Station | Consumer: Pop, run, outputs, stop |
| `ST_Command`, `EN_CommandType`, `EN_QueueSlot` | Station | Command data, command types, queue slots |
| `PRG_Main` | Coordination | Producer and one executor call only |

The queue is passed to the executor as `VAR_IN_OUT`, so producer and consumer share one queue without a global.

## 4. IO List

No field IO: `xInletValve` and `rPumpSpeed` stay `PRG_Main` variables, copied from the executor outputs.

## 5. State Machine

No station state machine: the executor runs one command at a time and is either idle or busy. The only command that lasts more than one cycle is Wait, which ends by its own timer; every other command finishes in the cycle it starts.

## 6. Faults

No device faults. Commands that cannot run are refused at the door:

| Case | Reaction |
| --- | --- |
| Queue full | `Push` FALSE, `Lost` + 1 |
| Type None | `Push` FALSE |
| StartPump with speed outside 0 < speed <= 100 % | `Push` FALSE, `Rejected` + 1 |
| Wait with time outside 0 < time <= 60 s | `Push` FALSE, `Rejected` + 1 |
| Recipe does not fit | Recipe not queued, `xRecipeRejected` |

Without these checks a negative wait time would give an undefined `TIME` and a speed of 150 % would reach the output.

## 7. Simulation and Test Paths

No plant simulation needed: the test writes the operator variables, calls `Push` with test commands and runs exact cycles.

Test plan:

1. One recipe: commands run in order, outputs at each step, Wait lasts 1 s, executed counter 5.
2. Two recipes back to back; a third that does not fit is rejected whole.
3. Two Wait commands in a row both wait.
4. Stop all while idle, while running a short command and during Wait: queue empty, outputs off, executor idle.
5. Push into a full queue (Lost), a bad speed and a bad wait time (Rejected), type None.
6. Pop on an empty queue returns FALSE and type None.
7. Order after mixed Push and Pop across all eight slots.

## 8. What Each Module Shows

| Module | Principle |
| --- | --- |
| `FB_CommandQueue` | FIFO on enum indexed slots with methods and properties; checks at the door |
| `FB_CommandExecutor` | Consumer separate from the producer; shared queue through `VAR_IN_OUT` |

## 9. Design Decisions

| No | Decision | Reason | Section |
| --- | --- | --- | --- |
| 1 | The consumer is its own block, `FB_CommandExecutor` | No execution logic in the coordinator (layer rule) | 2, 3 |
| 2 | Parameter check in `Push`, `Rejected` counter | A negative wait time or a speed above 100 % must never be queued | 6 |
| 3 | Shift queue: the oldest command in the first slot, `Pop` moves the rest down | Simple to read and to watch online; the brief and tooltip say so | 3 |

## 10. Design Checks

No device faults, alarms or states. Every refusal in section 6 has a test in section 7.

## 11. Commissioning Checks on the Real PLC

Teaching example without a real plant: not applicable.

## 12. Implementation Notes

- `PRG_Main` has a manual test path: `xPushCommand` pushes `stManualCommand`, `xPopCommand` pops into `stPopped`.
