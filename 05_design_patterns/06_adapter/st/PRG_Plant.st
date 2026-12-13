(*==============================================================================
	Name		: PRG_Plant
	Brief		: Plant Simulation of the Mixer Contactor and the Feed Pump Drive
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Plant Simulation of the Mixer Contactor and the Feed Pump Drive

(*
	Writes Only GVL_Io Inputs and Reads Only GVL_Io Outputs; Switched by GVL_Sim.g_xEnable
	Drive Ramp Per Second From the Real Elapsed Time, So the Model Does Not Depend on the Task Cycle
*)

PROGRAM PRG_Plant

VAR
	
	// Mixer Contactor
	tonM101On	: TON;	// M101 Contactor Closing Delay
	tonM101Off	: TON;	// M101 Contactor Opening Delay
	xM101Closed	: BOOL;	// M101 Contactor Closed
	
	// Feed Pump Drive
	xDriveFault		: BOOL;			// Drive Fault Latched Until Reset
	xDriveReady		: BOOL;			// Drive Ready
	xDriveRun		: BOOL;			// Drive Runs Its Motor
	rActual			: REAL;			// Actual Frequency (0.1 Hz)
	rTarget			: REAL;			// Ramp Target Frequency (0.1 Hz)
	tNow			: TIME;			// Time of This Call
	tLastCall		: TIME;			// Time of the Previous Call
	rDeltaSeconds	: REAL;			// Seconds Since the Previous Call
	xFirstCall		: BOOL := TRUE;	// No Previous Call Time Yet
	
END_VAR


// --- Plant Simulation of the Mixer Contactor and the Feed Pump Drive ---

IF GVL_Sim.g_xEnable THEN
	
	tNow := TIME();
	
	IF xFirstCall THEN
		
		rDeltaSeconds	:= 0;
		xFirstCall		:= FALSE;
		
	ELSE
		
		rDeltaSeconds := TIME_TO_REAL(tNow - tLastCall) / REAL#1000.0;
		
	END_IF
	
	tLastCall := tNow;
	
	// The Contactor Follows Its Coil After the Feedback Delay
	tonM101On(
		IN	:= GVL_Io.g_xM101Contactor,
		PT	:= GVL_Sim.g_tContactorDelay);
	
	tonM101Off(
		IN	:= NOT GVL_Io.g_xM101Contactor,
		PT	:= GVL_Sim.g_tContactorDelay);
	
	IF tonM101On.Q THEN
		
		xM101Closed := TRUE;
		
	ELSIF tonM101Off.Q THEN
		
		xM101Closed := FALSE;
		
	END_IF
	
	GVL_Io.g_xM101Feedback	:=	(xM101Closed AND NOT GVL_Sim.g_xInjectM101NoFeedback)	OR
								GVL_Sim.g_xInjectM101FeedbackStuck;
	
	// Drive Fault Latches; the Reset Bit Clears It Only When the Cause Is Gone
	IF GVL_Sim.g_xInjectP101DriveFault THEN
		
		xDriveFault := TRUE;
		
	ELSIF GVL_Io.g_stP101Telegram.wControl.7 THEN
		
		xDriveFault := FALSE;
		
	END_IF
	
	xDriveReady	:= NOT GVL_Sim.g_xInjectP101NotReady;
	xDriveRun	:= GVL_Io.g_stP101Telegram.wControl.0 AND xDriveReady AND NOT xDriveFault;
	
	// The Drive Ramps Its Frequency; It Stops Itself on A Fault
	IF xDriveRun THEN
		
		rTarget := INT_TO_REAL(LIMIT(INT#0, GVL_Io.g_stP101Telegram.iSetpoint, INT#500));
		
	ELSE
		
		rTarget := 0;
		
	END_IF
	
	IF rActual < rTarget THEN
		
		rActual := MIN(rActual + (GVL_Sim.g_rDriveRamp * rDeltaSeconds), rTarget);
		
	ELSIF rActual > rTarget THEN
		
		rActual := MAX(rActual - (GVL_Sim.g_rDriveRamp * rDeltaSeconds), rTarget);
		
	END_IF
	
	GVL_Io.g_stP101Telegram.iActual		:= REAL_TO_INT(rActual);
	GVL_Io.g_stP101Telegram.wStatus.0	:= xDriveReady;
	GVL_Io.g_stP101Telegram.wStatus.1	:= rActual > REAL#0.0;
	GVL_Io.g_stP101Telegram.wStatus.3	:= xDriveFault;
	
ELSE
	
	// Switched Off: No Time Jump When It Comes Back
	xFirstCall := TRUE;
	
END_IF
