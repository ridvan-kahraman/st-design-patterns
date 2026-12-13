(*==============================================================================
	Name		: EN_FillSequenceFault
	Brief		: Fault Code of the Batch Fill Sequence
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Fault Code of the Batch Fill Sequence

{attribute 'qualified_only'}
{attribute 'strict'}
TYPE EN_FillSequenceFault :
(
	
	None			:=	0,	// No Fault
	LevelSignalBad	:=	1,	// LT101 Signal Out of Range Or Wire Broken
	InvalidCfg		:=	2,	// Configuration Outside the Allowed Limits
	PreDrainTimeout	:=	3,	// Leftover Not Drained In Time
	FillTimeout		:=	4,	// Batch Level Not Reached In Time
	DrainTimeout	:=	5,	// Tank Not Empty In Time
	UnknownState	:=	6	// State Value Outside the Enum
	
)USINT;
END_TYPE
