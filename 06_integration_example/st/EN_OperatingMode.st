(*******************************************************************************
* Name		: EN_OperatingMode
* Project	: ST Design Patterns
* Brief		: Operating Mode of the Fill Station
* Version	: v1.0.0
* Date		: 2026-12-06
* Author	: Ridvan Kahraman
* Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
*******************************************************************************)

/// Operating Mode of the Fill Station

{attribute 'qualified_only'}
{attribute 'strict'}
TYPE EN_OperatingMode :
(
	
	Auto	:=	0,	// Batches Run From Start Commands
	Manual	:=	1	// Devices Run One by One From the HMI, Only In Idle Or Done
	
)USINT;
END_TYPE
