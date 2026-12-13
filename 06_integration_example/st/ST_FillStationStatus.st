(*==============================================================================
	Name		: ST_FillStationStatus
	Brief		: Fill Station Status for the HMI
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.1.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Fill Station Status for the HMI

TYPE ST_FillStationStatus :
STRUCT
	
	eMode				: EN_OperatingMode;		// Accepted Operating Mode
	eState				: EN_FillStationState;	// Station State
	rLevel				: REAL;					// Tank Level (%)
	rP101Speed			: REAL;					// P101 Speed Reference (%)
	eV101Status			: EN_ValveStatus;		// V101 Status
	eV102Status			: EN_ValveStatus;		// V102 Status
	eV101Fault			: EN_ValveFault;		// V101 Fault
	eV102Fault			: EN_ValveFault;		// V102 Fault
	ePumpFault			: EN_PumpFault;			// P101 Fault
	eLevelFault			: EN_AnalogFault;		// LT101 Fault
	xLevelBelowHighHigh	: BOOL;					// LSHH101 Not Tripped
	eTimeoutState		: EN_FillStationState;	// State That Timed Out (Idle = None)
	udiBatches			: UDINT;				// Finished Batches
	udiAborted			: UDINT;				// Batches Stopped by the Operator
	xReadyToStart		: BOOL;					// Start Accepted Now (V102 Closed, No Fault, Auto)
	eTopAlarm			: EN_AlarmIdx;			// Highest Priority Active Alarm (None = No Alarm)
	uiActiveAlarms		: UINT;					// Active Alarms
	uiUnackedAlarms		: UINT;					// Unacknowledged Alarms
	xHorn				: BOOL;					// Horn: New Warning Or Fault Not Yet Acknowledged
	
END_STRUCT
END_TYPE
