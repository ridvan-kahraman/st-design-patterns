(*==============================================================================
	Name		: EN_AlarmIdx
	Brief		: Alarm Numbers, In the Order of the Alarm Table
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.2
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Alarm Numbers, In the Order of the Alarm Table

{attribute 'qualified_only'}
{attribute 'strict'}
TYPE EN_AlarmIdx :
(
	
	None			:=	0,	// No Alarm (Empty List Slot)
	LevelHigh		:=	1,	// Tank T100 Level High
	LevelHighHigh	:=	2,	// Tank T100 Level High High
	PumpOverload	:=	3,	// Feed Pump P101 Overload
	FilterDirty		:=	4,	// Inlet Filter F101 Dirty
	AirPressureLow	:=	5,	// Instrument Air Pressure Low
	EmergencyStop	:=	6	// Emergency Stop Pressed
	
)USINT;
END_TYPE
