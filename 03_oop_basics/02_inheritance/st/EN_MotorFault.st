(*******************************************************************************
* Name		: EN_MotorFault
* Project	: ST Design Patterns
* Brief		: Motor Fault Code
* Version	: v1.0.0
* Date		: 2026-12-07
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
*******************************************************************************)

/// Motor Fault Code

{attribute 'qualified_only'}
{attribute 'strict'}
TYPE EN_MotorFault :
(
	
	None			:=	0,	// No Fault
	FeedbackMissing	:=	1,	// Contactor Closed, Feedback Did Not Come Within the Supervision Time
	FeedbackStuck	:=	2	// Contactor Open, Feedback Stayed Active Longer Than the Supervision Time
	
)USINT;
END_TYPE
