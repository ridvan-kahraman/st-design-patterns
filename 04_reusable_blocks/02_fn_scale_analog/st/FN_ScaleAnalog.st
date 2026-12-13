(*==============================================================================
	Name		: FN_ScaleAnalog
	Brief		: Raw Analog Value to Engineering Units With Clamp
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.1.1
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Raw Analog Value to Engineering Units With Clamp

(*
	Invalid Range (Raw Max Not Above Raw Min): Result Is EU Min, o_xCfgValid FALSE, Range Flags FALSE
	Scaling Runs In DINT, So Raw Ranges Wider Than 32767 Counts Do Not Overflow
*)

FUNCTION FN_ScaleAnalog : REAL

VAR_INPUT
	
	i_iRaw		: INT;					// Raw Value From the Input Card
	i_iRawMin	: INT := 0;				// Raw Value at Range Low
	i_iRawMax	: INT := 27648;			// Raw Value at Range High
	i_rEuMin	: REAL;					// Engineering Value at Range Low
	i_rEuMax	: REAL := 100.0;		// Engineering Value at Range High
	
END_VAR

VAR_OUTPUT
	
	o_xCfgValid		: BOOL;				// Raw Range Valid (Max Above Min)
	o_xUnderRange	: BOOL;				// Raw Value Below Range Low
	o_xOverRange	: BOOL;				// Raw Value Above Range High
	
END_VAR

VAR
	
	l_diClamped	: DINT;				// Raw Value Limited to the Range
	l_diSpan	: DINT;				// Raw Range Width
	
END_VAR


// --- Configuration Check: A Wrong Range Would Divide by Zero ---

o_xCfgValid := i_iRawMax > i_iRawMin;



// --- Scaling In DINT, So A Wide Raw Range Cannot Overflow INT ---

IF o_xCfgValid THEN
	
	o_xUnderRange	:= i_iRaw < i_iRawMin;
	o_xOverRange	:= i_iRaw > i_iRawMax;
	l_diClamped		:= INT_TO_DINT(LIMIT(i_iRawMin, i_iRaw, i_iRawMax));
	l_diSpan		:= INT_TO_DINT(i_iRawMax) - INT_TO_DINT(i_iRawMin);
	FN_ScaleAnalog	:= i_rEuMin + (DINT_TO_REAL(l_diClamped - INT_TO_DINT(i_iRawMin)) * (i_rEuMax - i_rEuMin) / DINT_TO_REAL(l_diSpan));
	
ELSE
	
	o_xUnderRange	:= FALSE;
	o_xOverRange	:= FALSE;
	FN_ScaleAnalog	:= i_rEuMin;
	
END_IF
