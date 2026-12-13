(*==============================================================================
	Name		: ST_FillStationCfg
	Brief		: Configuration of the Fill Station
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.0
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Configuration of the Fill Station

TYPE ST_FillStationCfg :
STRUCT
	
	tOpenInletTimeout	: TIME := T#3S;		// Max Time In OpenInlet
	tFillingTimeout		: TIME := T#20S;	// Max Time In Filling
	tCloseInletTimeout	: TIME := T#5S;		// Max Time In CloseInlet
	tDrainingTimeout	: TIME := T#15S;	// Max Time In Draining
	tHoldingTimeout		: TIME := T#5S;		// Max Time In Holding
	tStoppingTimeout	: TIME := T#5S;		// Max Time In Stopping
	rEmptyLevel			: REAL := 1.0;		// Draining Ends Below This Level (%)
	stPump				: ST_PumpSetup;		// P101 Ramp Rates
	stV101				: ST_ValveSetup :=
		(xHasOpenSwitch := TRUE, xHasClosedSwitch := TRUE, tStroke := T#1S);	// V101: Two Switches, Spring Return
	stV102	: ST_ValveSetup :=
		(xHasOpenSwitch := FALSE, xHasClosedSwitch := TRUE, tStroke := T#1S);	// V102: Closed Switch Only, Spring Return
	
END_STRUCT
END_TYPE
