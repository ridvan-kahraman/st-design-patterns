(*******************************************************************************
* Name		: EN_DeviceIdx
* Project	: ST Design Patterns
* Brief		: Device Index In the Station Device List
* Version	: v1.0.0
* Date		: 2026-12-06
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
*******************************************************************************)

/// Device Index In the Station Device List

{attribute 'qualified_only'}
{attribute 'strict'}
TYPE EN_DeviceIdx :
(
	
	Conveyor	:=	1,	// Conveyor C301
	Mixer		:=	2,	// Mixer M301
	DosingPump	:=	3	// Dosing Pump P302
	
)USINT;
END_TYPE
