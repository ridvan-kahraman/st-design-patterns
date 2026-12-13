(*==============================================================================
	Name		: Get
	Brief		: Read Current Volume In Litres
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.1.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Read Current Volume In Litres

VAR
	
END_VAR


// --- Read Current Volume In Litres, Level Limited to 0 - 100 % ---

Volume := l_rCapacity * LIMIT(REAL#0.0, i_rLevel, REAL#100.0) / REAL#100.0;
