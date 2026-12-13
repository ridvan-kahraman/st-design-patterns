(*==============================================================================
	Name		: GVL_Io
	Brief		: Field Signals of the Mixer and the Feed Pump Drive
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Field Signals of the Mixer and the Feed Pump Drive

{attribute 'qualified_only'}
VAR_GLOBAL
	
	// Mixer M101
	g_xM101Contactor	: BOOL;	// Mixer M101 Contactor Coil, Off = Stopped
	g_xM101Feedback		: BOOL;	// Mixer M101 Contactor Auxiliary Contact
	
	// Feed Pump P101
	g_stP101Telegram	: ST_VfdTelegram;	// Feed Pump P101 Drive Process Data
	
END_VAR
