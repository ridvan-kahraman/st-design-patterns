(*==============================================================================
	Name		: ST_FillStationCmd
	Brief		: Operator Commands to the Fill Station
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.0
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Operator Commands to the Fill Station

TYPE ST_FillStationCmd :
STRUCT
	
	eMode			: EN_OperatingMode;	// Requested Operating Mode
	xStart			: BOOL;				// Start A Batch (Rising Edge)
	xHold			: BOOL;				// Hold the Batch (Rising Edge)
	xResume			: BOOL;				// Resume the Held Batch (Rising Edge)
	xStop			: BOOL;				// Stop and Abort the Batch (Rising Edge)
	xReset			: BOOL;				// Acknowledge Alarms and Reset Faults (Rising Edge)
	xManualV101Open	: BOOL;				// Manual: Open V101
	xManualV102Open	: BOOL;				// Manual: Open V102
	xManualPumpRun	: BOOL;				// Manual: Run P101 (Needs Manual V101 Open)
	rBatchLevel		: REAL := 70.0;		// Level to Fill to (%, Limited to 5 - 80)
	rPumpSpeed		: REAL := 80.0;		// Pump Speed Setpoint (%, Limited to 0 - 100)
	
END_STRUCT
END_TYPE
