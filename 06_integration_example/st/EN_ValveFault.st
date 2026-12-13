(*==============================================================================
	Name		: EN_ValveFault
	Brief		: Valve Fault Code
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.1.1
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Valve Fault Code

{attribute 'qualified_only'}
{attribute 'strict'}
TYPE EN_ValveFault :
(
	
	None			:=	0,	// No Fault
	TravelTimeout	:=	1,	// End Position Not Confirmed Within the Allowed Time
	SwitchConflict	:=	2,	// Open and Closed Switch Active Together
	UnexpectedMove	:=	3,	// End Switch Lost While the Valve Should Stay There
	InvalidSetup	:=	4	// Stroke Time Or Timeout Factor Out of Range
	
)USINT;
END_TYPE
