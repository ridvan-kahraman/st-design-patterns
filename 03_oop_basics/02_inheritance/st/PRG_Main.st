(*==============================================================================
	Name		: PRG_Main
	Brief		: Main Program
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.2.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Main Program

PROGRAM PRG_Main

VAR
	
	// Feed Pump P101
	fbP101		: FB_PumpMotor;	// Feed Pump P101
	xP101Start	: BOOL;			// P101 Start
	xP101Stop	: BOOL;			// P101 Stop
	rP101Speed	: REAL := 75.0;	// P101 Speed Setpoint (%)
	
	// Agitator M201
	fbM201			: FB_AgitatorMotor;	// Agitator M201
	xM201Start		: BOOL;				// M201 Start
	xM201Stop		: BOOL;				// M201 Stop
	tM201MaxRunTime	: TIME := T#3S;		// M201 Maximum Run Time
	
	// Operator Commands
	xResetFault	: BOOL;	// Reset Motor Faults (Rising Edge)
	
END_VAR


// --- Feed Pump P101: Base Inputs Plus the Pump's Own ---

fbP101(
	i_xStart			:= xP101Start,
	i_xStop				:= xP101Stop,
	i_xFeedback			:= GVL_Io.g_xP101Feedback,
	i_xResetFault		:= xResetFault,
	i_rSpeedSetpoint	:= rP101Speed,
	i_xLevelOk			:= GVL_Io.g_xT101AboveDryRun,
	o_xRun				=> GVL_Io.g_xP101Contactor,
	o_rSpeedReference	=> GVL_Io.g_rP101Speed);



// --- Agitator M201: Base Inputs Plus the Agitator's Own ---

fbM201(
	i_xStart		:= xM201Start,
	i_xStop			:= xM201Stop,
	i_xFeedback		:= GVL_Io.g_xM201Feedback,
	i_xResetFault	:= xResetFault,
	i_tMaxRunTime	:= tM201MaxRunTime,
	o_xRun			=> GVL_Io.g_xM201Contactor);
