(*==============================================================================
	Name		: PRG_Plant
	Brief		: Plant Simulation of the Cleaning Liquid Temperature
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Plant Simulation of the Cleaning Liquid Temperature

(*
	Writes Only GVL_Io Inputs and Reads Only GVL_Io Outputs; Switched by GVL_Sim.g_xEnable
	Rates Per Second From the Real Elapsed Time, So the Model Does Not Depend on the Task Cycle
*)

PROGRAM PRG_Plant

VAR
	
	// Liquid Model
	rTemperature	: REAL := 20.0;	// Simulated Liquid Temperature (Degrees C)
	tNow			: TIME;			// Time of This Call
	tLastCall		: TIME;			// Time of the Previous Call
	rDeltaSeconds	: REAL;			// Seconds Since the Previous Call
	xFirstCall		: BOOL := TRUE;	// No Previous Call Time Yet
	
END_VAR


// --- Plant Simulation of the Cleaning Liquid Temperature ---

IF GVL_Sim.g_xEnable THEN
	
	tNow := TIME();
	
	IF xFirstCall THEN
		
		rDeltaSeconds	:= 0;
		xFirstCall		:= FALSE;
		
	ELSE
		
		rDeltaSeconds := TIME_TO_REAL(tNow - tLastCall) / REAL#1000.0;
		
	END_IF
	
	tLastCall := tNow;
	
	// The Heater Warms the Liquid Only While It Circulates; A Broken Heater Does Nothing
	IF		GVL_Io.g_xLineHeater				AND
			GVL_Io.g_xLineCirculationPump		AND
			NOT GVL_Sim.g_xInjectHeaterBroken	THEN
		
		rTemperature := rTemperature + (GVL_Sim.g_rHeatRate * rDeltaSeconds);
		
	ELSE
		
		rTemperature := MAX(GVL_Sim.g_rAmbient, rTemperature - (GVL_Sim.g_rCoolRate * rDeltaSeconds));
		
	END_IF
	
	GVL_Io.g_rLineLiquidTemp := rTemperature;
	
ELSE
	
	// Switched Off: No Time Jump When It Comes Back
	xFirstCall := TRUE;
	
END_IF
