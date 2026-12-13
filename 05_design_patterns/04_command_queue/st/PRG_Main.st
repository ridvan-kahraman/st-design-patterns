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
	
	// Queue and Consumer
	fbQueue		: FB_CommandQueue;		// Command Queue
	fbExecutor	: FB_CommandExecutor;	// Runs the Queued Commands
	
	// Operator Commands
	xLoadRecipe		: BOOL;			// Queue A Fill Recipe (Rising Edge)
	xStopAll		: BOOL;			// Clear the Queue and Stop
	rtLoadRecipe	: R_TRIG;		// Edge of Load Recipe
	stCommand		: ST_Command;	// Command to Push
	uiQueued		: UINT;			// Commands Waiting
	xRecipeRejected	: BOOL;			// Last Recipe Did Not Fit In the Queue
	
	// Single Commands From the Online View
	xPushCommand	: BOOL;			// Push stManualCommand (Rising Edge)
	xPopCommand		: BOOL;			// Pop One Command Without Running It (Rising Edge)
	rtPushCommand	: R_TRIG;		// Edge of Push Command
	rtPopCommand	: R_TRIG;		// Edge of Pop Command
	stManualCommand	: ST_Command;	// Command to Push by Hand
	xManualPushed	: BOOL;			// Result of the Last Push by Hand
	xManualPopped	: BOOL;			// Result of the Last Pop by Hand
	stPopped		: ST_Command;	// Command Taken by the Last Pop by Hand
	
	// Outputs
	xInletValve	: BOOL;	// Inlet Valve Output
	rPumpSpeed	: REAL;	// Pump Speed Output (%)
	
END_VAR

VAR CONSTANT
	
	// Recipe
	c_uiRecipeLength	: UINT := 5;	// Commands In One Fill Recipe
	
END_VAR


// --- Producer: Queue Commands, Here A Small Fill Recipe ---

rtLoadRecipe(
	CLK	:= xLoadRecipe);

// A Recipe Is Queued Whole Or Not at All, Never Cut Off In the Middle
IF rtLoadRecipe.Q THEN
	
	xRecipeRejected := fbQueue.FreeSlots < c_uiRecipeLength;
	
END_IF

IF rtLoadRecipe.Q AND NOT xRecipeRejected THEN
	
	stCommand.eType			:= EN_CommandType.OpenValve;
	stCommand.rParameter	:= 0;
	
	fbQueue.Push(
		i_stCommand	:= stCommand);
	
	stCommand.eType			:= EN_CommandType.StartPump;
	stCommand.rParameter	:= 60;
	
	fbQueue.Push(
		i_stCommand	:= stCommand);
	
	stCommand.eType			:= EN_CommandType.Wait;
	stCommand.rParameter	:= 1;
	
	fbQueue.Push(
		i_stCommand	:= stCommand);
	
	stCommand.eType			:= EN_CommandType.StopPump;
	stCommand.rParameter	:= 0;
	
	fbQueue.Push(
		i_stCommand	:= stCommand);
	
	stCommand.eType			:= EN_CommandType.CloseValve;
	stCommand.rParameter	:= 0;
	
	fbQueue.Push(
		i_stCommand	:= stCommand);
	
END_IF

rtPushCommand(
	CLK	:= xPushCommand);

rtPopCommand(
	CLK	:= xPopCommand);

IF rtPushCommand.Q THEN
	
	xManualPushed := fbQueue.Push(
		i_stCommand	:= stManualCommand);
	
END_IF

IF rtPopCommand.Q THEN
	
	xManualPopped := fbQueue.Pop(
		o_stCommand	=> stPopped);
	
END_IF



// --- Consumer: One Call, the Queue Is Shared Through VAR_IN_OUT ---

fbExecutor(
	i_xStop			:= xStopAll,
	io_fbQueue		:= fbQueue,
	o_xInletValve	=> xInletValve,
	o_rPumpSpeed	=> rPumpSpeed);

uiQueued := fbQueue.Count;
