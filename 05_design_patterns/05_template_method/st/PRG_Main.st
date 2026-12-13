(*==============================================================================
	Name		: PRG_Main
	Brief		: Main Program
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v2.0.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Main Program

PROGRAM PRG_Main

VAR
	
	// Cleaning Cycles
	fbTankCleaning	: FB_TankCleaning;	// Cleaning of Tank T100
	fbPipeCleaning	: FB_PipeCleaning;	// Cleaning of the Fill Line
	
	// Tank Commands, Edges Are Taken Inside the Cycle
	xTankStart			: BOOL;				// Start Tank Cleaning
	xTankHold			: BOOL;				// Hold Tank Cleaning
	xTankResume			: BOOL;				// Resume Tank Cleaning
	xTankStop			: BOOL;				// Stop Tank Cleaning
	xTankReset			: BOOL;				// Reset the Tank Cleaning Fault
	tTankStepTimeout	: TIME := T#30S;	// Max Time for One Tank Step
	
	// Line Commands
	xPipeStart			: BOOL;				// Start Pipe Cleaning
	xPipeHold			: BOOL;				// Hold Pipe Cleaning
	xPipeResume			: BOOL;				// Resume Pipe Cleaning
	xPipeStop			: BOOL;				// Stop Pipe Cleaning
	xPipeReset			: BOOL;				// Reset the Pipe Cleaning Fault
	tPipeStepTimeout	: TIME := T#30S;	// Max Time for One Pipe Rinse
	tPipeWashTimeout	: TIME := T#60S;	// Max Time for the Pipe Wash, Heat Up Included
	
END_VAR


// --- Commands and Calls Only; the Cycles Write the Outputs ---

fbTankCleaning(
	i_xStart			:= xTankStart,
	i_xHold				:= xTankHold,
	i_xResume			:= xTankResume,
	i_xStop				:= xTankStop,
	i_xReset			:= xTankReset,
	i_tStepTimeout		:= tTankStepTimeout,
	o_xWaterValve		=> GVL_Io.g_xT100WaterValve,
	o_xDetergentPump	=> GVL_Io.g_xT100DetergentPump,
	o_xDrainValve		=> GVL_Io.g_xT100DrainValve);

fbPipeCleaning(
	i_xStart			:= xPipeStart,
	i_xHold				:= xPipeHold,
	i_xResume			:= xPipeResume,
	i_xStop				:= xPipeStop,
	i_xReset			:= xPipeReset,
	i_tStepTimeout		:= tPipeStepTimeout,
	i_rTemperature		:= GVL_Io.g_rLineLiquidTemp,
	i_tWashTimeout		:= tPipeWashTimeout,
	o_xCirculationPump	=> GVL_Io.g_xLineCirculationPump,
	o_xHeater			=> GVL_Io.g_xLineHeater,
	o_xFlushValve		=> GVL_Io.g_xLineFlushValve);
