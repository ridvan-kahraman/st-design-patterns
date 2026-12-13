(*==============================================================================
	Name		: FB_PipeCleaning
	Brief		: Pipe Cleaning by Circulation
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.1.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Pipe Cleaning by Circulation

(*
	Overrides the Hook StepTimeout: the Wash Gets i_tWashTimeout to Heat Up
*)

FUNCTION_BLOCK FB_PipeCleaning EXTENDS FB_CleaningCycle

VAR_INPUT
	
	i_rTemperature	: REAL;				// Cleaning Liquid Temperature (Degrees C)
	i_rWashTemp		: REAL := 70;		// Temperature Needed for the Wash (Degrees C)
	i_tWashTimeout	: TIME := T#60S;	// Max Time for the Wash, Heat Up Included
	
END_VAR

VAR_OUTPUT
	
	o_xCirculationPump	: BOOL;	// Circulation Pump
	o_xHeater			: BOOL;	// Liquid Heater
	o_xFlushValve		: BOOL;	// Fresh Water Flush Valve
	
END_VAR

VAR
	
	l_tonStep	: TON;	// Step Timer
	
END_VAR


// --- Run the Template of the Base FB ---

SUPER^();
