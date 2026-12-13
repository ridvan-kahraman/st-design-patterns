(*==============================================================================
	Name		: EN_ActuatorIdx
	Brief		: Actuator Index In the Actuator List
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.0
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Actuator Index In the Actuator List

{attribute 'qualified_only'}
{attribute 'strict'}
TYPE EN_ActuatorIdx :
(
	
	InletValve	:=	1,	// Inlet Valve V101
	FeedPump	:=	2,	// Feed Pump P101
	TankHeater	:=	3	// Tank Heater E101
	
)USINT;
END_TYPE
