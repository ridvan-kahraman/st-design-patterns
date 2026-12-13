(*==============================================================================
	Name		: ST_VfdTelegram
	Brief		: Process Data of One Drive
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Process Data of One Drive

TYPE ST_VfdTelegram :
STRUCT
	
	wControl	: WORD;	// Out: Bit 0 = Run, Bit 1 = Reverse, Bit 7 = Fault Reset
	iSetpoint	: INT;	// Out: Frequency Setpoint (0.1 Hz)
	wStatus		: WORD;	// In: Bit 0 = Ready, Bit 1 = Running, Bit 3 = Fault
	iActual		: INT;	// In: Actual Frequency (0.1 Hz)
	
END_STRUCT
END_TYPE
