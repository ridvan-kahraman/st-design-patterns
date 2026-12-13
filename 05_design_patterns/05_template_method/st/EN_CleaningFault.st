(*==============================================================================
	Name		: EN_CleaningFault
	Brief		: Fault Code of A Cleaning Cycle
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Fault Code of A Cleaning Cycle

{attribute 'qualified_only'}
{attribute 'strict'}
TYPE EN_CleaningFault :
(
	
	None			:=	0,	// No Fault
	StepTimeout		:=	1,	// A Step Did Not Finish In Time (Step In o_eTimeoutState)
	UnknownState	:=	2	// State Value Outside the Enum
	
)USINT;
END_TYPE
