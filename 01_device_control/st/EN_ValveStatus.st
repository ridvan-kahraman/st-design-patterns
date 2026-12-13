(*==============================================================================
	Name		: EN_ValveStatus
	Brief		: Valve Status Derived From the Position Estimate
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.1
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Valve Status Derived From the Position Estimate

{attribute 'qualified_only'}
{attribute 'strict'}
TYPE EN_ValveStatus :
(
	
	Closed	:=	0,	// Position 0 %
	Opening	:=	1,	// Moving Towards Open
	Open	:=	2,	// Position 100 %
	Closing	:=	3,	// Moving Towards Closed
	Stopped	:=	4,	// Between the End Positions Without Motion
	Faulted	:=	5	// Locked Out by A Fault, Needs Reset
	
)USINT;
END_TYPE
