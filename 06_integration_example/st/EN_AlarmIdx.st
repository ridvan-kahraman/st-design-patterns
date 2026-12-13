(*==============================================================================
	Name		: EN_AlarmIdx
	Brief		: Alarm Numbers, In the Order of the Alarm Table
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.1.0
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Alarm Numbers, In the Order of the Alarm Table

{attribute 'qualified_only'}
{attribute 'strict'}
TYPE EN_AlarmIdx :
(
	
	None				:=	0,	// No Alarm (Empty List Slot)
	LevelHigh			:=	1,	// Tank T100 Level High
	FloatSwitchHighHigh	:=	2,	// Tank T100 Float Switch High High
	PumpOverload		:=	3,	// Feed Pump P101 Overload
	LevelSignalBad		:=	4,	// Level Transmitter LT101 Signal Bad
	V101Fault			:=	5,	// Inlet Valve V101 Fault
	EmergencyStop		:=	6,	// Emergency Stop Pressed
	StepTimeout			:=	7,	// Fill Station Step Timeout
	V102Fault			:=	8,	// Drain Valve V102 Fault
	PumpSetupInvalid	:=	9	// Feed Pump P101 Setup Invalid
	
)USINT;
END_TYPE
