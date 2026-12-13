(*==============================================================================
	Name		: Set
	Brief		: Write Tank Capacity In Litres
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.1
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Write Tank Capacity In Litres

VAR
	
END_VAR


// --- Reject A Capacity of Zero Or Less ---

IF Capacity > REAL#0.0 THEN
	
	l_rCapacity := Capacity;
	
END_IF
