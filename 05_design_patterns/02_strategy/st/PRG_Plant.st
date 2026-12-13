(*==============================================================================
	Name		: PRG_Plant
	Brief		: Plant Simulation of the Tank T100 Temperature
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Plant Simulation of the Tank T100 Temperature

(*
	Writes Only GVL_Io Inputs and Reads Only GVL_Io Outputs; Switched by GVL_Sim.g_xEnable
	Rates Per Second From the Real Elapsed Time, So the Model Does Not Depend on the Task Cycle
*)

PROGRAM PRG_Plant

VAR
	
	// Tank Model
	rTemperature	: REAL := 20.0;	// Simulated Tank Temperature (Degrees C)
	rHeating		: REAL;			// Heater Power Reaching the Tank (%)
	tNow			: TIME;			// Time of This Call
	tLastCall		: TIME;			// Time of the Previous Call
	rDeltaSeconds	: REAL;			// Seconds Since the Previous Call
	xFirstCall		: BOOL := TRUE;	// No Previous Call Time Yet
	
END_VAR


// --- Plant Simulation of the Tank T100 Temperature ---

IF GVL_Sim.g_xEnable THEN
	
	tNow := TIME();
	
	IF xFirstCall THEN
		
		rDeltaSeconds	:= 0;
		xFirstCall		:= FALSE;
		
	ELSE
		
		rDeltaSeconds := TIME_TO_REAL(tNow - tLastCall) / REAL#1000.0;
		
	END_IF
	
	tLastCall := tNow;
	
	// A Lost Heater Element Takes No Power
	IF GVL_Sim.g_xInjectHeaterLoss THEN
		
		rHeating := 0;
		
	ELSE
		
		rHeating := GVL_Io.g_rHeaterPower;
		
	END_IF
	
	// Heating Minus Heat Loss Towards the Ambient
	rTemperature	:=	rTemperature	+
						((GVL_Sim.g_rHeatGain * rHeating) - (GVL_Sim.g_rLossRate * (rTemperature - GVL_Sim.g_rAmbient))) * rDeltaSeconds;
	
	GVL_Io.g_rTankTemp		:= rTemperature;
	GVL_Io.g_xTankTempOk	:= NOT GVL_Sim.g_xInjectSignalBad;
	
ELSE
	
	// Switched Off: No Time Jump When It Comes Back
	xFirstCall := TRUE;
	
END_IF
