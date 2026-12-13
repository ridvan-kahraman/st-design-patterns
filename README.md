# ST Design Patterns

Structured Text examples for CODESYS V3.5, from a single device block up to object oriented design patterns. Every example belongs to the same small plant, a tank filling station with valves, pumps, a mixer and a heater, so the projects read like parts of one machine.

> [!NOTE]
> GitHub has no IEC 61131-3 Structured Text highlighting, so `.st` files are mapped to Pascal, its closest relative. **The "Pascal" label on each repo means Structured Text.**

All code is plain Structured Text. There are no visualizations and no graphical bodies, so every project can be read, diffed and reviewed as text.

## Requirements

- CODESYS V3.5 SP21 (the projects were created and compiled with 3.5.21.0)
- CODESYS Control Win V3 simulation, no hardware needed
- Library: Standard

Every project compiles with 0 errors and 0 warnings.

## Projects

| Folder | Topic | What It Shows |
| --- | --- | --- |
| `01_device_control` | Valve Actuator | On off valve block that estimates its position (0 - 100 %) over real time. End switches, where installed, correct the estimate. One or two coils, stroke supervision, fault codes and reset. A setup struct per instance describes the hardware. A plant simulation moves the valves and reaches every fault. |
| `02_alarm_management` | Alarm Manager | Alarm table as a constant struct array, alarm classes, latching alarms, acknowledge, occurrence counters, active list sorted by class, horn output. A plant simulation raises and clears every alarm. |
| `03_oop_basics/01_encapsulation` | Encapsulation | Flow totalizer whose state is private and changed only through its inputs. |
| `03_oop_basics/02_inheritance` | Inheritance | Motor base block with start, stop, start counter and feedback supervision; the pump adds a speed reference and dry run protection, the agitator a maximum run time, both with `EXTENDS` and `SUPER^()`. |
| `03_oop_basics/03_methods_properties` | Methods and Properties | Tank block with methods (`CanAccept`, `ResetStatistics`) and properties with Get and Set accessors, including a read only property and a checked setter. |
| `03_oop_basics/04_polymorphism` | Polymorphism | Abstract actuator with abstract methods; valve, pump and heater implement them; one pointer array calls them all. `THIS^` for late binding. |
| `03_oop_basics/05_interfaces` | Interfaces | `I_Device` implemented by conveyor, mixer and dosing pump without a common base; an enum-indexed interface array and a function that knows only the interface. The mixer refuses to start, and stops, while its guard door is open. |
| `04_reusable_blocks/01_fb_debounce` | Debounce | Input filter with separate on and off delays and a bounce counter. |
| `04_reusable_blocks/02_fn_scale_analog` | Scaling Function | Raw analog value to engineering units with clamping and under or over range flags. |
| `04_reusable_blocks/03_fb_ramp` | Ramp | Time based setpoint ramp with separate up and down rates, independent of the task cycle. |
| `05_design_patterns/01_state_machine` | State Machine | Batch fill sequence as a `CASE` on an enum with step timer, step entry flag and a timeout per step; Start, Hold, Resume, Stop, Fault and Reset; leftover liquid is drained first; a level signal fault stops the sequence. Settings in `ST_FillSequenceCfg`. |
| `05_design_patterns/02_strategy` | Strategy | Temperature controller that receives its algorithm through `I_ControlStrategy`: on off with hysteresis or proportional, swapped at runtime. Without a strategy or with a bad temperature signal the heater stays off; controller faults latch until Reset. |
| `05_design_patterns/03_observer` | Observer | Alarm publisher with subscribe and unsubscribe; horn and event log blocks receive events through `I_AlarmObserver`. An observer that joins late is told about the alarms already active. |
| `05_design_patterns/04_command_queue` | Command Queue | Queue on enum-indexed slots (the oldest command in the first slot, `Pop` moves the rest down) with `Push`, `Pop`, `Clear` and properties; `Push` checks its parameters and counts rejected commands. `FB_CommandExecutor` runs one command at a time. A recipe goes in whole or not at all; Stop clears the queue and switches everything off. |
| `05_design_patterns/05_template_method` | Template Method | Abstract cleaning cycle owns the step order and everything around it: Start, Hold, Resume, Stop, a timeout per step, Fault and Reset. Tank cleaning and pipe cleaning fill in the steps; the hook `StepTimeout` can be overridden per step. |
| `05_design_patterns/06_adapter` | Adapter | An old drive block with a control word is wrapped so it fits `I_Motor`, next to a direct starter that implements the same interface. The adapter also translates faults: the drive fault and ready bits become `HasFault`, and `Reset` becomes the fault reset bit. |
| `06_integration_example` | Integration | The filling station put together: analog input, valve actuators and a pump drive under a fill station state machine with Hold, Stop, Fault and a timeout per step; Auto and Manual mode, HMI command and status structs, central alarms, and a separate plant simulation with 13 fault injections. |

## Folder Layout

Each project folder holds:

- `src/<name>.project`: The CODESYS Project
- `DESIGN.md`: The Design Sheet: Scenario, Layers, Object List, IO List, States, Faults, Simulation and Test Plan, Design Decisions, Design Checks and Commissioning Checks
- `st/`: Every Object Exported as a `.st` File, for Reading and Diffs
- `xml/`: PLCopen XML Export

`st/` and `xml/` are generated from the project and are read only. Code is changed only in the CODESYS project, then exported again.

## Plant Simulation

Eight projects have a separate simulation layer: `01_device_control`, `02_alarm_management`, `03_oop_basics/02_inheritance`, `05_design_patterns/01_state_machine`, `05_design_patterns/02_strategy`, `05_design_patterns/05_template_method`, `05_design_patterns/06_adapter` and `06_integration_example`.

- `GVL_Io` holds the field signals between the control code and the plant, as the IO image would on real hardware.
- `PRG_Plant` plays the plant: it reads the outputs in `GVL_Io` and writes the inputs.
- `GVL_Sim` holds the simulation settings. `g_xEnable` switches the plant model on and off (FALSE on real hardware); the `g_xInject...` flags trigger faults.
- The task calls `PRG_Plant` first, then `PRG_Main`. Control code never reads `GVL_Sim`.

The other projects have no plant model: the operator variables in `PRG_Main` are the inputs.

## Running An Example

1. Open the `.project` file in the `src/` folder in CODESYS V3.5 SP21.
2. Build with `Build > Build` and check for 0 errors and 0 warnings.
3. Go online with the simulation (`Online > Simulation`, then `Online > Login`) and start the application.
4. Write the input variables of `PRG_Main` from the online view and watch the outputs.
5. In projects with a plant simulation, write a `GVL_Sim.g_xInject...` flag to TRUE to trigger a fault, and back to FALSE, then give the reset or acknowledge command of that project to clear it.

## Coding Standard

- Header box on every object with name, project, brief, version, date, author and copyright.
- Names: `PRG_`, `FB_`, `FN_`, `I_`, `ST_`, `EN_`, `GVL_` for objects. Variables as `<scope>_<type><Name>`, for example `i_xStart`, `o_rSpeed`, `l_tonDelay`, `g_xV101Coil`.
- Enums are `qualified_only` and `strict`; global variable lists are `qualified_only`.
- Every variable has a comment; comments are in Title Case.
- Code and comments in English only.
- A BOOL name says what TRUE means, and TRUE is the good or safe state, for example `xDoorClosed`.
- Arrays are declared and indexed with enum values, never with plain numbers.
- Calls with formal parameters put one parameter per line.
- Tabs for indentation, blank lines inside every block.

## License

[MIT](LICENSE) © 2026 Ridvan Kahraman

CODESYS and its libraries, device descriptions and runtime components are not covered by this license. See [NOTICE](NOTICE).
