(*==============================================================================
	Name		: PRG_Main
	Brief		: Main Program
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.1.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Main Program

PROGRAM PRG_Main

VAR
	
	// Tank T100
	fbT100	: FB_Tank;		// Storage Tank T100
	rLevel	: REAL := 40.0;	// Measured Level (%)
	
	// Values Read Through Properties
	rVolume			: REAL;		// Volume Read Through A Property (l)
	rFreeVolume		: REAL;		// Free Volume Read Through A Property (l)
	udiHighCount	: UDINT;	// High Events Read Through A Property
	
	// Method Call
	rDelivery	: REAL := 400.0;	// Requested Delivery (l)
	xDeliveryOk	: BOOL;				// Delivery Fits, Result of A Method Call
	
	// Operator Commands
	xSetCapacity	: BOOL;				// Write rNewCapacity Through the Property
	rNewCapacity	: REAL := 2000.0;	// New Capacity (l)
	xSetHighLimit	: BOOL;				// Write rNewHighLimit Through the Property
	rNewHighLimit	: REAL := 80.0;		// New High Limit (%), the Setter Limits It to 0 - 100
	xResetStats		: BOOL;				// Call the ResetStatistics Method
	
END_VAR


// --- Property Write: Looks Like An Assignment, Runs the Set Accessor ---

IF xSetCapacity THEN
	
	fbT100.Capacity := rNewCapacity;
	
END_IF

IF xSetHighLimit THEN
	
	fbT100.HighLimit := rNewHighLimit;
	
END_IF

IF xResetStats THEN
	
	fbT100.ResetStatistics();
	
END_IF

fbT100(
	i_rLevel	:= rLevel);

// Property Reads and A Method Call With A Return Value
rVolume			:= fbT100.Volume;
rFreeVolume		:= fbT100.FreeVolume;
udiHighCount	:= fbT100.HighCount;

xDeliveryOk		:= fbT100.CanAccept(
	i_rLitres	:= rDelivery);
