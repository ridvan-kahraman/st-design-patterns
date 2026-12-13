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
	
	// Pump Speed Ramp
	fbPumpSpeed		: FB_Ramp;		// Feed Pump P101 Speed Reference
	xRun			: BOOL;			// Pump Run Command
	rSpeedSetpoint	: REAL := 80;	// Speed Setpoint (%)
	rRateUp			: REAL := 20;	// Soft Start Rate (%/s)
	rRateDown		: REAL := 40;	// Stop Rate (%/s)
	rSpeedReference	: REAL;			// Ramped Speed to the Drive (%)
	
END_VAR


// --- Soft Start at 20 %/s, Faster Stop at 40 %/s ---

fbPumpSpeed(
	i_xEnable	:= xRun,
	i_rTarget	:= rSpeedSetpoint,
	i_rRateUp	:= rRateUp,
	i_rRateDown	:= rRateDown,
	o_rOutput	=> rSpeedReference);
