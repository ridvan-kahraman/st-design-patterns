(*==============================================================================
	Name		: EN_EventLine
	Brief		: Lines of the Event Log, Newest First
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.0.0
	Date		: 2026-12-06
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Lines of the Event Log, Newest First

{attribute 'qualified_only'}
{attribute 'strict'}
TYPE EN_EventLine :
(
	
	Line1	:=	1,	// Event Line 1 (Newest)
	Line2	:=	2,	// Event Line 2
	Line3	:=	3,	// Event Line 3
	Line4	:=	4,	// Event Line 4
	Line5	:=	5	// Event Line 5 (Oldest)
	
)USINT;
END_TYPE
