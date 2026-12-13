(*==============================================================================
	Name		: Activate
	Brief		: Start the Pump at Its Set Speed
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.1.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Start the Pump at Its Set Speed

METHOD Activate : BOOL

VAR
	
END_VAR


// --- Start the Pump at Its Set Speed, Limited to 0 - 100 % ---

o_rSpeedReference	:= LIMIT(REAL#0.0, i_rSpeed, REAL#100.0);
o_xActive			:= TRUE;
o_udiCommands		:= o_udiCommands + UDINT#1;
Activate			:= TRUE;
