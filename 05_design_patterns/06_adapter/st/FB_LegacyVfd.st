(*==============================================================================
	Name		: FB_LegacyVfd
	Brief		: Existing Drive Block With A Control Word Interface
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v2.0.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Existing Drive Block With A Control Word Interface

(*
	Keeps Its Word Interface; Copies the Words to and From the Drive Telegram (No Drive Model Inside)
*)

FUNCTION_BLOCK FB_LegacyVfd

VAR_INPUT
	
	i_wControlWord		: WORD;	// Bit 0 = Run, Bit 1 = Reverse, Bit 7 = Fault Reset
	i_iFrequencyTenths	: INT;	// Frequency Setpoint (0.1 Hz)
	
END_VAR

VAR_OUTPUT
	
	o_wStatusWord	: WORD;	// Bit 0 = Ready, Bit 1 = Running, Bit 3 = Fault
	o_iActualTenths	: INT;	// Actual Frequency (0.1 Hz)
	
END_VAR

VAR_IN_OUT
	
	io_stTelegram	: ST_VfdTelegram;	// Process Data of the Drive
	
END_VAR


// --- Words to and From the Drive ---

io_stTelegram.wControl	:= i_wControlWord;
io_stTelegram.iSetpoint	:= i_iFrequencyTenths;
o_wStatusWord			:= io_stTelegram.wStatus;
o_iActualTenths			:= io_stTelegram.iActual;
