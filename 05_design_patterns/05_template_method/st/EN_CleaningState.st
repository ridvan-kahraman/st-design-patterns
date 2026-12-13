(*==============================================================================
	Name		: EN_CleaningState
	Brief		: States of A Cleaning Cycle
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v2.0.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// States of A Cleaning Cycle

{attribute 'qualified_only'}
{attribute 'strict'}
TYPE EN_CleaningState :
(
	
	Idle		:=	0,	// Waiting for Start
	PreRinse	:=	10,	// Water Rinse
	Wash		:=	20,	// Detergent Wash
	FinalRinse	:=	30,	// Clean Water Rinse
	Done		:=	50,	// Cycle Finished
	Held		:=	60,	// Paused by the Operator, Outputs Off
	Stopped		:=	70,	// Stopped by the Operator, Outputs Off
	Fault		:=	90	// Safe State, Left Only by Reset
	
)USINT;
END_TYPE
