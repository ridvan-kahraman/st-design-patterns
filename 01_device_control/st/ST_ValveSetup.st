(*******************************************************************************
* Name		: ST_ValveSetup
* Project	: ST Design Patterns
* Brief		: Hardware Description of One Valve
* Version	: v1.0.1
* Date		: 2026-12-06
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
*******************************************************************************)

/// Hardware Description of One Valve

TYPE ST_ValveSetup :
STRUCT
	
	xHasOpenSwitch		: BOOL := TRUE;		// Open End Switch Installed
	xHasClosedSwitch	: BOOL := TRUE;		// Closed End Switch Installed
	xHasCloseCoil		: BOOL;				// Second Coil Drives the Valve Closed (Bistable)
	tStroke				: TIME := T#2S;		// Nominal Time for A Full Stroke
	rTimeoutFactor		: REAL := 1.5;		// Allowed Stroke Time As A Multiple of tStroke
	
END_STRUCT
END_TYPE
