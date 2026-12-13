(*==============================================================================
	Name		: PRG_Main
	Brief		: Main Program
--------------------------------------------------------------------------------
	Project		: ST Design Patterns
	Version		: v1.1.0
	Date		: 2026-12-07
	Author		: Ridvan Kahraman (github.com/ridvan-kahraman)
	Copyright	: (c) 2026 Ridvan Kahraman (github.com/ridvan-kahraman)
==============================================================================*)

/// Main Program

PROGRAM PRG_Main

VAR
	
	// Raw Input Values
	iLevelRaw			: INT := 13824;	// Tank T100 Level Transmitter, 0 - 27648
	iPressureRaw		: INT := 6912;	// Line Pressure Transmitter, 0 - 27648
	iTemperatureRaw		: INT := 5530;	// Tank Temperature, 4 - 20 mA Card With 5530 = 4 mA
	iDiffPressureRaw	: INT := 13824;	// Filter Differential Pressure, -27648 - 27648
	
	// Scaled Values and Signal State
	rLevel					: REAL;	// Level (%)
	rPressure				: REAL;	// Pressure (bar)
	rTemperature			: REAL;	// Temperature (Degrees C)
	xLevelValid				: BOOL;	// Level Signal Good: In Range With A Valid Scaling Range
	xLevelUnder				: BOOL;	// Level Signal Under Range
	xLevelOver				: BOOL;	// Level Signal Over Range
	xLevelCfgValid			: BOOL;	// Level Raw Range Valid
	xTemperatureValid		: BOOL;	// Temperature Signal Good: Below 4 mA Means A Broken Wire
	xTemperatureUnder		: BOOL;	// Temperature Signal Under Range
	xTemperatureOver		: BOOL;	// Temperature Signal Over Range
	xTemperatureCfgValid	: BOOL;	// Temperature Raw Range Valid
	rDiffPressure			: REAL;	// Filter Differential Pressure (mbar)
	
	// Spare Channel, Range Set at Run Time
	iSpareRaw		: INT;				// Spare Channel Raw Value
	iSpareRawMin	: INT := 0;			// Spare Channel Raw Value at Range Low
	iSpareRawMax	: INT := 27648;		// Spare Channel Raw Value at Range High
	rSpareEuMin		: REAL := 0.0;		// Spare Channel Engineering Value at Range Low
	rSpareEuMax		: REAL := 100.0;	// Spare Channel Engineering Value at Range High
	rSpare			: REAL;				// Spare Channel Scaled Value
	xSpareCfgValid	: BOOL;				// Spare Channel Raw Range Valid
	xSpareUnder		: BOOL;				// Spare Channel Under Range
	xSpareOver		: BOOL;				// Spare Channel Over Range
	
END_VAR


// --- Only the Range Inputs Differ, the Function Is the Same ---

rLevel := FN_ScaleAnalog(
	i_iRaw			:= iLevelRaw,
	i_rEuMin		:= 0,
	i_rEuMax		:= 100,
	o_xCfgValid		=> xLevelCfgValid,
	o_xUnderRange	=> xLevelUnder,
	o_xOverRange	=> xLevelOver);

xLevelValid := xLevelCfgValid AND NOT xLevelUnder AND NOT xLevelOver;

rPressure := FN_ScaleAnalog(
	i_iRaw		:= iPressureRaw,
	i_rEuMin	:= 0,
	i_rEuMax	:= 10);

rTemperature := FN_ScaleAnalog(
	i_iRaw			:= iTemperatureRaw,
	i_iRawMin		:= 5530,
	i_iRawMax		:= 27648,
	i_rEuMin		:= -REAL#20.0,
	i_rEuMax		:= 120,
	o_xCfgValid		=> xTemperatureCfgValid,
	o_xUnderRange	=> xTemperatureUnder,
	o_xOverRange	=> xTemperatureOver);

// A Broken Wire Reads As the Range Low Value, So the Flags Must Be Checked
xTemperatureValid := xTemperatureCfgValid AND NOT xTemperatureUnder AND NOT xTemperatureOver;



// --- A Signed Raw Range Is 55296 Counts Wide, More Than INT Can Hold ---

rDiffPressure := FN_ScaleAnalog(
	i_iRaw		:= iDiffPressureRaw,
	i_iRawMin	:= -INT#27648,
	i_iRawMax	:= INT#27648,
	i_rEuMin	:= -REAL#50.0,
	i_rEuMax	:= 50);



// --- A Range Set at Run Time Is Checked Before It Is Used ---

rSpare := FN_ScaleAnalog(
	i_iRaw			:= iSpareRaw,
	i_iRawMin		:= iSpareRawMin,
	i_iRawMax		:= iSpareRawMax,
	i_rEuMin		:= rSpareEuMin,
	i_rEuMax		:= rSpareEuMax,
	o_xCfgValid		=> xSpareCfgValid,
	o_xUnderRange	=> xSpareUnder,
	o_xOverRange	=> xSpareOver);
