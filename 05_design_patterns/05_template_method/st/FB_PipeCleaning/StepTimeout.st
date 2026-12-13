(*==============================================================================
	Name		: StepTimeout
	Brief		: Hook Override: the Wash Gets Time to Heat Up
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Hook Override: the Wash Gets Time to Heat Up

METHOD StepTimeout : TIME

VAR_INPUT
	
	i_eState	: EN_CleaningState;	// Step Whose Timeout Is Asked
	
END_VAR


// --- Wash Uses i_tWashTimeout, Every Other Step the Default of the Base ---

IF i_eState = EN_CleaningState.Wash THEN
	
	StepTimeout := i_tWashTimeout;
	
ELSE
	
	StepTimeout := SUPER^.StepTimeout(
		i_eState	:= i_eState);
	
END_IF
