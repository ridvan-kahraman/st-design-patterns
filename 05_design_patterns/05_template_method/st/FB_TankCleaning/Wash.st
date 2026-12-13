(*==============================================================================
	Name		: Wash
	Brief		: Spray Detergent With Closed Drain for 2 s
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.2.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Spray Detergent With Closed Drain for 2 s

METHOD Wash : BOOL

VAR
	
END_VAR


// --- Spray Detergent With Closed Drain for 2 s ---

o_xWaterValve		:= TRUE;
o_xDetergentPump	:= TRUE;
o_xDrainValve		:= FALSE;

// Step Timer Restarts on Step Entry (l_xStateEntry From FB_CleaningCycle)
l_tonStep(
	IN	:= NOT l_xStateEntry,
	PT	:= T#2S);

Wash := l_tonStep.Q;
