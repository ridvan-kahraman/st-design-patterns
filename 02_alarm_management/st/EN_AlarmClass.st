(*==============================================================================
	Name		: EN_AlarmClass
	Brief		: Alarm Priority Class
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.2
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Alarm Priority Class

{attribute 'qualified_only'}
{attribute 'strict'}
TYPE EN_AlarmClass :
(
	
	Info	:=	1,	// Message Only
	Warning	:=	2,	// Operator Should React
	Fault	:=	3	// Process Stopped
	
)USINT;
END_TYPE
