(*==============================================================================
	Name		: StepTimeout
	Brief		: Hook: Timeout of A Step, Default i_tStepTimeout
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Hook: Timeout of A Step, Default i_tStepTimeout

(*
	Not Abstract: A Derived FB May Override It for A Step That Needs More Time
*)

METHOD StepTimeout : TIME

VAR_INPUT
	
	i_eState	: EN_CleaningState;	// Step Whose Timeout Is Asked
	
END_VAR


// --- Default: the Same Timeout for Every Step ---

StepTimeout := i_tStepTimeout;
