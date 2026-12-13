(*==============================================================================
	Name		: EN_FillStationState
	Brief		: States of the Fill Station
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v2.0.0
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// States of the Fill Station

{attribute 'qualified_only'}
{attribute 'strict'}
TYPE EN_FillStationState :
(
	
	Idle		:=	0,	// Waiting for Start, All Outputs Off
	OpenInlet	:=	10,	// Open V101, Wait for Open Feedback
	Filling		:=	20,	// Pump Runs Until the Batch Level
	CloseInlet	:=	30,	// Pump Ramps Down, Then V101 Closes
	Draining	:=	40,	// V102 Open Until the Tank Is Empty
	Done		:=	50,	// Batch Finished, Waiting for the Next Start
	Holding		:=	60,	// Pump Ramps Down, Then V101 and V102 Close
	Held		:=	65,	// Batch Paused, Waiting for Resume Or Stop
	Stopping	:=	70,	// Batch Aborted: Pump Ramps Down, Valves Close
	Fault		:=	90	// Fault Alarm Or Step Timeout, Waiting for Reset
	
)USINT;
END_TYPE
