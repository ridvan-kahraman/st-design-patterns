(*==============================================================================
	Name		: EN_FillSequenceState
	Brief		: States of the Batch Fill Sequence
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v2.0.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// States of the Batch Fill Sequence

{attribute 'qualified_only'}
{attribute 'strict'}
TYPE EN_FillSequenceState :
(
	
	Idle		:=	0,	// Waiting for Start
	CheckReady	:=	10,	// Decides: Tank Empty Or Leftover
	PreDrain	:=	15,	// Drain Open Until the Leftover Is Gone
	Filling		:=	20,	// Inlet Open Until Batch Level
	Settling	:=	30,	// Wait for the Surface to Calm
	Draining	:=	40,	// Drain Open Until Empty
	Done		:=	50,	// Batch Finished
	Held		:=	60,	// Batch Paused by the Operator
	Stopped		:=	70,	// Batch Stopped by the Operator
	Fault		:=	90	// Safe State, Left Only by Reset
	
)USINT;
END_TYPE
