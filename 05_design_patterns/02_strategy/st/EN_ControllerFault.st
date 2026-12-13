(*==============================================================================
	Name		: EN_ControllerFault
	Brief		: Fault Code of the Temperature Controller
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Fault Code of the Temperature Controller

{attribute 'qualified_only'}
{attribute 'strict'}
TYPE EN_ControllerFault :
(
	
	None		:=	0,	// No Fault
	NoStrategy	:=	1,	// No Algorithm Assigned
	SignalBad	:=	2	// Temperature Signal Out of Range Or Wire Broken
	
)USINT;
END_TYPE
