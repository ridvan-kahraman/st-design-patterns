# Design Sheet: 02_alarm_management

## 1. Scenario

The filling station has six alarms: tank level high and high high, feed pump overload, inlet filter dirty, instrument air pressure low and emergency stop. A central alarm manager latches them, counts occurrences, sorts the active ones by class (Fault, Warning, Info), drives a horn until the operator acknowledges and shows the top alarm text. A plant simulation produces the process signals, so every alarm can be raised and cleared without hardware.

The project shows the alarm layer. Devices and stations are not modeled; the alarm conditions come straight from field signals.

## 2. Layers

```
 HMI           PRG_Main operator variables (xAcknowledge, sTopAlarm), written / read from the online view
                    |
 Coordination  PRG_Main: builds the alarm conditions from GVL_Io, calls the alarm manager
                    |
 Alarm         FB_AlarmManager, alarm table in GVL_Alarms
                    |
 Field         GVL_Io (process signals in, horn out)
                    ^
 Simulation    PRG_Plant: process values and fault injection; on / off by GVL_Sim.g_xEnable
```

Task: one cyclic task, 20 ms, call order `PRG_Plant`, then `PRG_Main`.

## 3. Object List

| Object | Layer | Job |
| --- | --- | --- |
| `FB_AlarmManager` | Alarm | Same logic as in 06; only the array bounds differ (own alarm list) |
| `ST_AlarmDefinition`, `ST_AlarmStatus`, `EN_AlarmClass` | Alarm | Same as 06 |
| `EN_AlarmIdx` | Alarm | Alarm IDs, `None` = 0 |
| `GVL_Alarms` | Alarm | Alarm table |
| `GVL_Io` | Field | Process signals with TRUE = healthy names, horn output |
| `GVL_Sim` | Simulation | `g_xEnable`, level and air pressure values, injection flags |
| `PRG_Plant` | Simulation | Writes `GVL_Io` inputs from `GVL_Sim` |
| `PRG_Main` | Coordination | Alarm conditions from `GVL_Io`; level high with hysteresis |

## 4. IO List

| Signal | Dir | Device | Meaning | Fail Safe |
| --- | --- | --- | --- | --- |
| `g_rLevel` | In | LT101 | Tank level (%), already scaled (scaling is shown in `04_reusable_blocks/02_fn_scale_analog`) | |
| `g_xPumpOverloadOk` | In | P101 | TRUE = overload relay not tripped | Broken wire = alarm |
| `g_xFilterClean` | In | PDS101 | TRUE = filter differential pressure normal | Broken wire = alarm |
| `g_rAirPressure` | In | PT102 | Instrument air pressure (bar) | |
| `g_xEmergencyStopOk` | In | E-stop circuit | TRUE = not pressed | Broken wire = alarm |
| `g_xHorn` | Out | Horn | Horn on | Off = silent |

Every BOOL field signal is named for its healthy state and reads TRUE when healthy, so a broken wire raises the alarm.

## 5. State Machine

No station state machine. Each alarm has a fixed life cycle inside `FB_AlarmManager`; it is listed here so every path gets a test:

| Alarm State | `xActive` | `xUnacknowledged` | Leaves When |
| --- | --- | --- | --- |
| Inactive | FALSE | FALSE | Condition rises -> Active Unacked (occurrence + 1) |
| Active Unacked | TRUE | TRUE | Acknowledge -> Active Acked; condition gone: non-latching -> Inactive Unacked, latching -> stays |
| Active Acked | TRUE | FALSE | Condition gone -> Inactive |
| Inactive Unacked | FALSE | TRUE | Acknowledge -> Inactive; condition rises -> Active Unacked |

A latching alarm whose condition is gone stays Active Unacked until acknowledged. The horn is on while any Warning or Fault is unacknowledged.

## 6. Alarms

| No | Alarm | Class | Latching | Condition |
| --- | --- | --- | --- | --- |
| 1 | Tank T100 Level High | Warning | no | `g_rLevel` >= 85 %, clears below 83 % (hysteresis) |
| 2 | Tank T100 Level High High | Fault | yes | `g_rLevel` >= 95 % |
| 3 | Feed Pump P101 Overload | Fault | yes | NOT `g_xPumpOverloadOk` |
| 4 | Inlet Filter F101 Dirty | Info | no | NOT `g_xFilterClean` |
| 5 | Instrument Air Pressure Low | Warning | no | `g_rAirPressure` < 4.0 bar |
| 6 | Emergency Stop Pressed | Fault | yes | NOT `g_xEmergencyStopOk` |

Level high without hysteresis: a level resting at 85 % raises and clears the warning every few cycles, counts a new occurrence each time and restarts the horn. A 2 % band stops that. Level high high is latching, so it needs no band.

## 7. Simulation and Test Paths

`PRG_Plant` runs only while `GVL_Sim.g_xEnable` is TRUE and copies `GVL_Sim` to `GVL_Io`:

| Flag / Value | Effect | Path Reached |
| --- | --- | --- |
| `g_rLevel` (default 50 %) | Tank level | Alarms 1 and 2, hysteresis band |
| `g_xInjectOverload` | Overload relay trips | Alarm 3 |
| `g_xInjectFilterDirty` | Filter switch opens | Alarm 4 |
| `g_rAirPressure` (default 6 bar) | Air pressure | Alarm 5 |
| `g_xInjectEmergencyStop` | E-stop pressed | Alarm 6 |

Test plan:

1. Every alarm through every life cycle path in section 5: raise, acknowledge before and after the condition goes, raise again while Inactive Unacked.
2. Acknowledge and raise in the same cycle: the new alarm stays unacknowledged.
3. Active list order with every class mix (all six at once, Faults first), top alarm text, counts.
4. Horn: on for Warning and Fault, not for Info; off after acknowledge.
5. Level hysteresis: 84.9, 85.0, 84.0, 83.0, 82.9 %.
6. Occurrence counters after repeated raises.
7. Simulation off: `PRG_Plant` writes nothing.

## 8. What Each Module Shows

| Module | Principle |
| --- | --- |
| `FB_AlarmManager` | Central alarms: enum IDs, constant alarm table, classes, latch, acknowledge, priority list |
| `GVL_Io` | Fail safe field signals, TRUE = healthy |
| `PRG_Plant`, `GVL_Sim` | Separate simulation layer |

## 9. Design Decisions

| No | Decision | Reason | Section |
| --- | --- | --- | --- |
| 1 | Process values are `GVL_Io` field signals, written by `PRG_Plant` from `GVL_Sim` | The control code reads the same variables it would read on real hardware | 2, 4, 7 |
| 2 | `g_xPumpOverloadOk`, `g_xFilterClean`, `g_xEmergencyStopOk` (TRUE = healthy) | A broken wire reads FALSE and raises the alarm | 4 |
| 3 | Level high clears below 83 % | Without a band a level resting at 85 % chatters and floods the counter | 6 |
| 4 | The horn is a field output, `GVL_Io.g_xHorn` | The horn is a real device, not only an FB output | 4 |

## 10. Design Checks

There are no devices, so every field signal stands in for its device fault.

| Field Signal | Alarm | Trigger |
| --- | --- | --- |
| `g_rLevel` >= 85 % | 1 | `GVL_Sim.g_rLevel` |
| `g_rLevel` >= 95 % | 2 | `GVL_Sim.g_rLevel` |
| `g_xPumpOverloadOk` FALSE | 3 | `g_xInjectOverload` |
| `g_xFilterClean` FALSE | 4 | `g_xInjectFilterDirty` |
| `g_rAirPressure` < 4 bar | 5 | `GVL_Sim.g_rAirPressure` |
| `g_xEmergencyStopOk` FALSE | 6 | `g_xInjectEmergencyStop` |

Every alarm life cycle state in section 5 has an exit; none is timed.

## 11. Commissioning Checks on the Real PLC

Teaching example without a real plant. If this code is wired to real devices, these IO checks are done on site and each result is written down with its measured value. The full list for a whole station is in `06_integration_example/DESIGN.md`, section 11.

| No | Check | How | Pass When |
| --- | --- | --- | --- |
| 1 | IO mapping and polarity | Force or operate each signal of section 4 in the field and watch `GVL_Io` | Every signal reaches the right variable, nothing swapped; every BOOL input reads TRUE in its healthy state |
| 2 | Fail safe wiring | Pull the wire of the overload contact, the filter switch and the E-stop input | Each reads FALSE and raises its alarm |
| 3 | Analog inputs | Apply known values at LT101 and PT102 | `g_rLevel` and `g_rAirPressure` match the field reading |
| 4 | Each alarm on site | Raise every alarm of section 6 at its device or input | Right text and class, horn as the class says, acknowledge and clear work as in the simulation, latching alarms stay until acknowledged |
| 5 | Level high hysteresis | Move the level slowly through 85 % and back below 83 % | Raised once at 85 %, cleared only below 83 %, no chatter |
| 6 | Horn output | Raise a Warning and a Fault alarm, then acknowledge | The horn sounds and stops on acknowledge; an Info alarm does not sound it |
| 7 | Simulation off | Check `GVL_Sim.g_xEnable` and that `PRG_Plant` writes nothing | FALSE on the real controller |
