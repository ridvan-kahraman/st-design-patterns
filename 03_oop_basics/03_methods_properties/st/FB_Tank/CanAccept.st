(*==============================================================================
	Name		: CanAccept
	Brief		: Check If A Delivery Fits Below the High Limit
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.1
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Check If A Delivery Fits Below the High Limit

METHOD CanAccept : BOOL

VAR_INPUT
	
	i_rLitres	: REAL;	// Volume to Be Delivered (l)
	
END_VAR


// --- A Method Can Use Properties of Its Own FB ---

CanAccept := (i_rLitres > REAL#0.0) AND (i_rLitres <= FreeVolume);
