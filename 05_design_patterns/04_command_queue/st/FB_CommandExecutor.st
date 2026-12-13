(*==============================================================================
	Name		: FB_CommandExecutor
	Brief		: Consumer: Takes One Command at A Time From the Queue and Runs It
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Consumer: Takes One Command at A Time From the Queue and Runs It

(*
	Safe State on Stop: Queue Cleared, Inlet Valve Closed, Pump Speed 0, Executor Idle
	Only Wait Lasts More Than One Cycle; It Ends by Its Own Timer
*)

FUNCTION_BLOCK FB_CommandExecutor

VAR_INPUT
	
	i_xStop	: BOOL;	// Clear the Queue and Switch Everything Off
	
END_VAR

VAR_OUTPUT
	
	o_xInletValve	: BOOL;			// Inlet Valve Output
	o_rPumpSpeed	: REAL;			// Pump Speed Output (%)
	o_xBusy			: BOOL;			// A Command Is Being Executed
	o_stActive		: ST_Command;	// Command Being Executed
	o_udiExecuted	: UDINT;		// Commands Executed
	
END_VAR

VAR_IN_OUT
	
	io_fbQueue	: FB_CommandQueue;	// Queue Shared With the Producer
	
END_VAR

VAR
	
	l_tonWait	: TON;	// Timer for the Wait Command
	
END_VAR


// --- Stop Clears the Queue and Switches Everything Off ---

IF i_xStop THEN
	
	io_fbQueue.Clear();
	o_xBusy			:= FALSE;
	o_xInletValve	:= FALSE;
	o_rPumpSpeed	:= 0;
	
END_IF



// --- Take the Next Command When Idle ---

IF NOT o_xBusy AND NOT i_xStop THEN
	
	o_xBusy := io_fbQueue.Pop(
		o_stCommand	=> o_stActive);
	
	// A New Command Restarts the Wait Timer, So Two Wait Commands In A Row Both Wait
	IF o_xBusy THEN
		
		l_tonWait(
			IN	:= FALSE);
		
	END_IF
	
END_IF

l_tonWait(
	IN	:= o_xBusy AND (o_stActive.eType = EN_CommandType.Wait),
	PT	:= REAL_TO_TIME(o_stActive.rParameter * REAL#1000.0));



// --- Run the Active Command ---

IF o_xBusy THEN
	
	CASE o_stActive.eType OF
		
		EN_CommandType.OpenValve:
			
			o_xInletValve	:= TRUE;
			o_xBusy			:= FALSE;
			
		EN_CommandType.CloseValve:
			
			o_xInletValve	:= FALSE;
			o_xBusy			:= FALSE;
			
		EN_CommandType.StartPump:
			
			o_rPumpSpeed	:= o_stActive.rParameter;
			o_xBusy			:= FALSE;
			
		EN_CommandType.StopPump:
			
			o_rPumpSpeed	:= 0;
			o_xBusy			:= FALSE;
			
		EN_CommandType.Wait:
			
			o_xBusy := NOT l_tonWait.Q;
		
	ELSE
		
		// Unknown Command: Skip It
		o_xBusy := FALSE;
		
	END_CASE
	
	IF NOT o_xBusy THEN
		
		o_udiExecuted := o_udiExecuted + UDINT#1;
		
	END_IF
	
END_IF
