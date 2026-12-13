(*==============================================================================
	Name		: EN_OperatingMode
	Brief		: Operating Mode of the Fill Station
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.0
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Operating Mode of the Fill Station

{attribute 'qualified_only'}
{attribute 'strict'}
TYPE EN_OperatingMode :
(
	
	Auto	:=	0,	// Batches Run From Start Commands
	Manual	:=	1	// Devices Run One by One From the HMI, Only In Idle Or Done
	
)USINT;
END_TYPE
