(*==============================================================================
	Name		: EN_PumpFault
	Brief		: Pump Fault Code
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.0
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Pump Fault Code

{attribute 'qualified_only'}
{attribute 'strict'}
TYPE EN_PumpFault :
(
	
	None			:=	0,	// No Fault
	InvalidSetup	:=	1,	// Ramp Rate Not Above Zero
	Overload		:=	2	// Overload Relay Tripped
	
)USINT;
END_TYPE
