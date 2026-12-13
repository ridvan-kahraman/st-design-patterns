(*==============================================================================
	Name		: PRG_Plant
	Brief		: Plant Simulation of Tank T100
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Plant Simulation of Tank T100

(*
	Writes Only GVL_Io Inputs and Reads Only GVL_Io Outputs; Switched by GVL_Sim.g_xEnable
	Rates Per Second From the Real Elapsed Time, So the Model Does Not Depend on the Task Cycle
*)

PROGRAM PRG_Plant

VAR
	
	// Tank Model
	rLevel			: REAL;			// Simulated Level (%), the Test May Write A Leftover Here
	tNow			: TIME;			// Time of This Call
	tLastCall		: TIME;			// Time of the Previous Call
	rDeltaSeconds	: REAL;			// Seconds Since the Previous Call
	xFirstCall		: BOOL := TRUE;	// No Previous Call Time Yet
	
END_VAR


// --- Plant Simulation of Tank T100 ---

IF GVL_Sim.g_xEnable THEN
	
	tNow := TIME();
	
	IF xFirstCall THEN
		
		rDeltaSeconds	:= 0;
		xFirstCall		:= FALSE;
		
	ELSE
		
		rDeltaSeconds := TIME_TO_REAL(tNow - tLastCall) / REAL#1000.0;
		
	END_IF
	
	tLastCall := tNow;
	
	// Inlet Fills, Drain Empties; A Blocked Path Changes Nothing
	IF GVL_Io.g_xInletValve AND NOT GVL_Sim.g_xInjectNoInflow THEN
		
		rLevel := rLevel + (GVL_Sim.g_rFillRate * rDeltaSeconds);
		
	END_IF
	
	IF GVL_Io.g_xDrainValve AND NOT GVL_Sim.g_xInjectDrainBlocked THEN
		
		rLevel := rLevel - (GVL_Sim.g_rDrainRate * rDeltaSeconds);
		
	END_IF
	
	rLevel := LIMIT(REAL#0.0, rLevel, REAL#100.0);
	
	GVL_Io.g_rLevel			:= rLevel;
	GVL_Io.g_xLevelSignalOk	:= NOT GVL_Sim.g_xInjectLevelSignalBad;
	
ELSE
	
	// Switched Off: No Time Jump When It Comes Back
	xFirstCall := TRUE;
	
END_IF
