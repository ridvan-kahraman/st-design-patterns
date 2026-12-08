(*******************************************************************************
* Name		: Activate
* Project	: ST Design Patterns
* Brief		: Switch on Only When Covered With Water
* Version	: v1.0.1
* Date		: 2026-12-06
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
*******************************************************************************)

/// Switch on Only When Covered With Water

METHOD Activate : BOOL

VAR
	
END_VAR


// --- Switch on Only When Covered With Water ---

o_udiCommands := o_udiCommands + UDINT#1;

IF i_xWaterPresent THEN
	
	o_xContactor	:= TRUE;
	o_xActive		:= TRUE;
	
END_IF

Activate := o_xActive;
