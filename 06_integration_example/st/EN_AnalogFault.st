(*******************************************************************************
* Name		: EN_AnalogFault
* Project	: ST Design Patterns
* Brief		: Analog Input Fault Code
* Version	: v1.0.0
* Date		: 2026-12-06
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
*******************************************************************************)

/// Analog Input Fault Code

{attribute 'qualified_only'}
{attribute 'strict'}
TYPE EN_AnalogFault :
(
	
	None			:=	0,	// No Fault
	InvalidRange	:=	1,	// Raw Range Not Valid (Max Not Above Min)
	UnderRange		:=	2,	// Raw Value Below Range Low (Wire Break)
	OverRange		:=	3	// Raw Value Above Range High
	
)USINT;
END_TYPE
