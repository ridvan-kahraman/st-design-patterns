(*******************************************************************************
* Name		: EN_PumpFault
* Project	: ST Design Patterns
* Brief		: Pump Fault Code
* Version	: v1.0.0
* Date		: 2026-12-06
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
*******************************************************************************)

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
