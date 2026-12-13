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
	
	// Control Algorithms
	fbOnOff			: FB_OnOffStrategy;			// On Off Algorithm
	fbProportional	: FB_ProportionalStrategy;	// Proportional Algorithm
	fbController	: FB_TemperatureController;	// Tank T100 Temperature Controller
	
	// Operator Values
	eStrategy	: EN_ControlStrategy := EN_ControlStrategy.OnOff;	// Selected Algorithm
	rSetpoint	: REAL := 60;										// Temperature Setpoint (Degrees C)
	xReset		: BOOL;												// Reset the Controller Fault
	itfStrategy	: I_ControlStrategy;								// Active Algorithm
	
END_VAR


// --- Swap the Algorithm at Runtime Without Touching the Controller ---

CASE eStrategy OF
	
	EN_ControlStrategy.OnOff:
		
		itfStrategy := fbOnOff;
		
	EN_ControlStrategy.Proportional:
		
		itfStrategy := fbProportional;
	
ELSE
	
	// None Or An Unknown Selection: No Algorithm, the Controller Keeps the Heater Off
	itfStrategy := 0;
	
END_CASE

fbController(
	i_itfStrategy	:= itfStrategy,
	i_rSetpoint		:= rSetpoint,
	i_rActual		:= GVL_Io.g_rTankTemp,
	i_xSignalOk		:= GVL_Io.g_xTankTempOk,
	i_xReset		:= xReset,
	o_rHeaterPower	=> GVL_Io.g_rHeaterPower);
