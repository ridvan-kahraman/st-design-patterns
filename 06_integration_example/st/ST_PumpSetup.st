(*==============================================================================
	Name		: ST_PumpSetup
	Brief		: Hardware Description of One Pump
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.0
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Hardware Description of One Pump

TYPE ST_PumpSetup :
STRUCT
	
	rRateUp		: REAL := 40.0;	// Speed Rise Rate (% Per Second)
	rRateDown	: REAL := 80.0;	// Speed Fall Rate (% Per Second)
	
END_STRUCT
END_TYPE
