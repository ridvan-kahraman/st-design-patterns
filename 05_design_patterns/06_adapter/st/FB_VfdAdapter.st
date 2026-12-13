(*==============================================================================
	Name		: FB_VfdAdapter
	Brief		: Makes the Legacy Drive Look Like An I_Motor
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v2.0.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Makes the Legacy Drive Look Like An I_Motor

(*
	Fault: Status Bit 3 Or Ready Bit 0 Off; the Run Bit Is Cleared and Start Is Refused While It Lasts
	Reset Sends Control Word Bit 7 for One Call; the Drive Clears Its Fault When the Cause Is Gone
*)

FUNCTION_BLOCK FB_VfdAdapter IMPLEMENTS I_Motor

VAR_INPUT
	
	i_rMaxFrequency	: REAL := 50;	// Frequency at 100 % (Hz)
	
END_VAR

VAR_OUTPUT
	
	o_wControlWord		: WORD;	// Control Word Sent to the Drive
	o_iFrequencyTenths	: INT;	// Frequency Setpoint Sent to the Drive (0.1 Hz)
	o_xDriveFault		: BOOL;	// Drive Reports A Fault (Status Bit 3)
	o_xDriveNotReady	: BOOL;	// Drive Not Ready (Status Bit 0 Off)
	
END_VAR

VAR_IN_OUT
	
	io_stTelegram	: ST_VfdTelegram;	// Process Data of the Drive
	
END_VAR

VAR
	
	l_fbDrive	: FB_LegacyVfd;	// The Wrapped Legacy Block
	l_xFault	: BOOL;			// Drive Fault Or Not Ready
	
END_VAR

VAR CONSTANT
	
	c_rDriveMaxTenths	: REAL := 500.0;	// Highest Setpoint the Drive Accepts (0.1 Hz = 50 Hz)
	
END_VAR


// --- Makes the Legacy Drive Look Like An I_Motor ---

l_fbDrive(
	i_wControlWord		:= o_wControlWord,
	i_iFrequencyTenths	:= o_iFrequencyTenths,
	io_stTelegram		:= io_stTelegram);

// The Reset Bit Goes Out for One Call Only
o_wControlWord.7 := FALSE;



// --- Fault Translation: Two Status Bits Become One HasFault ---

o_xDriveFault		:= l_fbDrive.o_wStatusWord.3;
o_xDriveNotReady	:= NOT l_fbDrive.o_wStatusWord.0;
l_xFault			:= o_xDriveFault OR o_xDriveNotReady;

IF l_xFault THEN
	
	o_wControlWord.0 := FALSE;
	
END_IF
