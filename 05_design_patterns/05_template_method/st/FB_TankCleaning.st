(*==============================================================================
	Name		: FB_TankCleaning
	Brief		: Tank Cleaning With Spray Ball
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.1
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Tank Cleaning With Spray Ball

FUNCTION_BLOCK FB_TankCleaning EXTENDS FB_CleaningCycle

VAR_OUTPUT
	
	o_xWaterValve		: BOOL;	// Water Valve to Spray Ball
	o_xDetergentPump	: BOOL;	// Detergent Dosing Pump
	o_xDrainValve		: BOOL;	// Tank Drain Valve
	
END_VAR

VAR
	
	l_tonStep	: TON;	// Step Timer
	
END_VAR


// --- Run the Template of the Base FB ---

SUPER^();
