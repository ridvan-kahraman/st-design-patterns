(*==============================================================================
	Name		: Wash
	Brief		: Circulate Hot Detergent: Heat Up, Then Hold 2 s
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.2.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Circulate Hot Detergent: Heat Up, Then Hold 2 s

METHOD Wash : BOOL

VAR
	
END_VAR


// --- Circulate Hot Detergent: Heat Up, Then Hold 2 s ---

o_xCirculationPump	:= TRUE;
o_xHeater			:= i_rTemperature < i_rWashTemp;
o_xFlushValve		:= FALSE;

// Hold Time Counts While Within 5 Degrees C of the Wash Temperature; Restarts on Step Entry (l_xStateEntry From FB_CleaningCycle)
l_tonStep(
	IN	:= NOT l_xStateEntry AND (i_rTemperature >= i_rWashTemp - REAL#5.0),
	PT	:= T#2S);

Wash := l_tonStep.Q;
