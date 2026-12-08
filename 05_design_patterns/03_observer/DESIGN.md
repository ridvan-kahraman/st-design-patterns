# Design Sheet: 05_design_patterns/03_observer

## 1. Scenario

An alarm publisher watches eight alarm conditions of the filling station and tells every subscribed observer about each change. Two observers listen through `I_AlarmObserver`: a horn that sounds while any alarm is active and an event log that keeps the last five events. The event log can join and leave at runtime; the publisher does not know who listens.

The project shows the observer pattern; the alarm conditions are written by the test, as in a message bus demo.

## 2. Layers

```
 HMI           PRG_Main operator variables (alarm conditions, log on / off)
                    |
 Coordination  PRG_Main: registers the observers, calls the publisher
                    |
 Alarm         FB_AlarmPublisher  --> I_AlarmObserver:  FB_HornObserver, FB_EventLogObserver
```

No field or simulation layer: the conditions are test inputs, the publish and subscribe logic is the topic. Task: one cyclic task, 20 ms.

## 3. Object List

| Object | Layer | Job |
| --- | --- | --- |
| `I_AlarmObserver` | Alarm | Contract |
| `FB_AlarmPublisher` and `Subscribe`, `Unsubscribe` | Alarm | Publisher; a new observer gets the active alarms at once |
| `FB_HornObserver`, `FB_EventLogObserver` | Alarm | Horn and event log observers |
| `EN_AlarmIdx` | Alarm | Alarm names |
| `EN_ObserverSlot`, `EN_EventLine` | Alarm | Observer slots and log lines (array indexes) |
| `PRG_Main` | Coordination | Alarm conditions, observer registration, publisher call |

Alarm names:

| Value | Name | Text |
| --- | --- | --- |
| 1 | LevelHigh | Tank T100 Level High |
| 2 | LevelLow | Tank T100 Level Low |
| 3 | PumpOverload | Feed Pump P101 Overload |
| 4 | ValveFault | Inlet Valve V101 Fault |
| 5 | FilterDirty | Inlet Filter F101 Dirty |
| 6 | AirPressureLow | Instrument Air Pressure Low |
| 7 | DoorOpen | Cabinet Door Open |
| 8 | EmergencyStop | Emergency Stop Pressed |

The log text was planned from the enum name with `{attribute 'to_string'}`, for example `PumpOverload Raised`; in SP21 it gives the number, so the log shows the number and the table above is the key (section 12).

## 4. IO List

No field IO.

## 5. State Machine

No state machine.

## 6. Faults

No faults. Subscribe returns FALSE when all four slots are taken; that is tested.

Late joiner: an observer that subscribes while alarms are active must hear about them. Otherwise a horn joining then stays silent, and its count goes wrong: when one of those old alarms clears, it takes away the count of a newer alarm, so the horn can stop while alarms are still active. So `Subscribe` sends every active alarm to the new observer once. `Unsubscribe` sends nothing; an observer that leaves keeps its last state, which is stated in the method comment.

## 7. Simulation and Test Paths

No plant simulation needed: the test writes the conditions.

Test plan:

1. One alarm raised and cleared: horn on and off, two log lines.
2. Several alarms in one cycle: one event per changed alarm, in enum order.
3. Log leaves and joins while alarms are active: on joining it gets one Raised line per active alarm.
4. Horn subscribed after alarms are active (late joiner): horn on, count right after they clear.
5. Five subscribe calls: the fifth returns FALSE; double subscribe is ignored; unsubscribe of an unknown observer changes nothing.
6. Log keeps the newest five events, oldest dropped.

## 8. What Each Module Shows

| Module | Principle |
| --- | --- |
| `FB_AlarmPublisher` | Publisher that knows only the interface; subscribe and unsubscribe at runtime |
| `FB_HornObserver`, `FB_EventLogObserver` | Two unrelated observers behind one contract |

## 9. Design Decisions

| No | Decision | Reason | Section |
| --- | --- | --- | --- |
| 1 | `Subscribe` sends the active alarms to the new observer | A late subscriber would miss the active alarms, and a late horn would count wrong | 6 |
| 2 | Alarm names in `EN_AlarmIdx` | Names like `Alarm1` - `Alarm8` say nothing | 3 |
| 3 | Event text from the enum name through `to_string`, number as fallback | The log should be readable without a lookup table | 3 |

## 10. Design Checks

No device faults and no states. Every alarm condition is written directly by the test, so each of the eight has a trigger.

## 11. Commissioning Checks on the Real PLC

Teaching example without a real plant: not applicable.

## 12. Implementation Notes

- `to_string` compiles in SP21 but `TO_STRING` still returns the number, so the fallback is used: the log says `Alarm N Raised` and `EN_AlarmIdx` is the key.
- `PRG_Main` has three lamps (`fbLamp1` to `fbLamp3`, `FB_HornObserver`) with `xLampsJoin`, `xLampsLeave` and `xLampNJoined`, to test a late subscriber and a full subscriber list.
