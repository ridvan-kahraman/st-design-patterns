(*==============================================================================
	Name		: StopAll
	Brief		: Close All Valves
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.2.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Close All Valves

METHOD StopAll

VAR
	
END_VAR


// --- Close All Valves ---

o_xWaterValve		:= FALSE;
o_xDetergentPump	:= FALSE;
o_xDrainValve		:= FALSE;

// Reset the Step Timer, So A Step Left by Hold, Stop Or Fault Starts From Zero Next Time
l_tonStep(
	IN	:= FALSE);
