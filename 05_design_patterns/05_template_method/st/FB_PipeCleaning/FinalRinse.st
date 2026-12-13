(*==============================================================================
	Name		: FinalRinse
	Brief		: Flush With Fresh Water While Circulating for 1 s
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.2.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Flush With Fresh Water While Circulating for 1 s

METHOD FinalRinse : BOOL

VAR
	
END_VAR


// --- Flush With Fresh Water While Circulating for 1 s ---

o_xCirculationPump	:= TRUE;
o_xHeater			:= FALSE;
o_xFlushValve		:= TRUE;

// Step Timer Restarts on Step Entry (l_xStateEntry From FB_CleaningCycle)
l_tonStep(
	IN	:= NOT l_xStateEntry,
	PT	:= T#1S);

FinalRinse := l_tonStep.Q;
