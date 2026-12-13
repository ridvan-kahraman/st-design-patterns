(*==============================================================================
	Name		: EN_CommandType
	Brief		: Commands the Station Can Execute
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.1
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Commands the Station Can Execute

{attribute 'qualified_only'}
{attribute 'strict'}
TYPE EN_CommandType :
(
	
	None		:=	0,	// Empty Entry
	OpenValve	:=	1,	// Open the Inlet Valve
	CloseValve	:=	2,	// Close the Inlet Valve
	StartPump	:=	3,	// Start the Pump at rParameter Percent
	StopPump	:=	4,	// Stop the Pump
	Wait		:=	5	// Wait rParameter Seconds
	
)USINT;
END_TYPE
