(*==============================================================================
	Name		: StopAll
	Brief		: Stop Pump, Heater and Flush
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.2.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Stop Pump, Heater and Flush

METHOD StopAll

VAR
	
END_VAR


// --- Stop Pump, Heater and Flush ---

o_xCirculationPump	:= FALSE;
o_xHeater			:= FALSE;
o_xFlushValve		:= FALSE;

// Reset the Step Timer, So A Step Left by Hold, Stop Or Fault Starts From Zero Next Time
l_tonStep(
	IN	:= FALSE);
