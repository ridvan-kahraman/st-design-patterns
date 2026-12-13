(*==============================================================================
	Name		: EN_AlarmIdx
	Brief		: Alarms of the Filling Station
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.1.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Alarms of the Filling Station

(*
	The Event Log Shows the Number; This Table Is the Key
*)

{attribute 'qualified_only'}
{attribute 'strict'}
TYPE EN_AlarmIdx :
(
	
	LevelHigh		:=	1,	// Tank T100 Level High
	LevelLow		:=	2,	// Tank T100 Level Low
	PumpOverload	:=	3,	// Feed Pump P101 Overload
	ValveFault		:=	4,	// Inlet Valve V101 Fault
	FilterDirty		:=	5,	// Inlet Filter F101 Dirty
	AirPressureLow	:=	6,	// Instrument Air Pressure Low
	DoorOpen		:=	7,	// Cabinet Door Open
	EmergencyStop	:=	8	// Emergency Stop Pressed
	
)USINT;
END_TYPE
