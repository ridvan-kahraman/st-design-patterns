(*******************************************************************************
* Name		: Activate
* Project	: ST Design Patterns
* Brief		: Open the Valve
* Version	: v1.0.1
* Date		: 2026-12-06
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
*******************************************************************************)

/// Open the Valve

METHOD Activate : BOOL

VAR
	
END_VAR


// --- Open the Valve ---

o_xOpenCoil		:= TRUE;
o_xActive		:= TRUE;
o_udiCommands	:= o_udiCommands + UDINT#1;
Activate		:= TRUE;
