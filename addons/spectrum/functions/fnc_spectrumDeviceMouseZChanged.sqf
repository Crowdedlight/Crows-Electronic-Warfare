#include "script_component.hpp"
/*/////////////////////////////////////////////////
Author: b-mayr-1984 - Bernhard Mayr 
		using code from Crowdedlight
			   
File: fnc_spectrumDeviceMouseZChanged.sqf
Parameters: as per https://community.bistudio.com/wiki/User_Interface_Event_Handlers#onMouseZChanged
Return: 	none

Called on event for mouse wheel

*///////////////////////////////////////////////
params ["_displayOrControl", "_scroll"];

// only if spectrum display is open with right-click... figure out how to detect if that gui is active
if (cameraView != "Gunner") exitWith {
	// reset the modifiers while the display is not open, in case a key release was missed (e.g. Steam overlay or alt-tab)
	GVAR(spectrumShiftKeyDown) = false;
	GVAR(spectrumCtrlKeyDown) = false;
};
if (!GVAR(spectrumCtrlKeyDown) && !GVAR(spectrumShiftKeyDown)) exitWith {};

private _spanIncrement = 0.2;	// how much to zoom/pan with each scroll, as a percentage of the current span (before _scroll is multiplied in)
private _minSpan = 0.5;			// smallest frequency span in MHz we zoom in to

// get current frequencies. If our last change is not written yet (see below), continue from it, so fast scrolling does not lose steps
private _pending = missionNamespace getVariable [QGVAR(spectrumZoomPending), []];
(if (_pending isEqualTo []) then {
	[
		missionNamespace getVariable ["#EM_FMin", 0],
		missionNamespace getVariable ["#EM_FMax", 0],
		missionNamespace getVariable ["#EM_SelMin", 0],
		missionNamespace getVariable ["#EM_SelMax", 0]
	]
} else {_pending}) params ["_fmin", "_fmax", "_selMin", "_selMax"];

// antenna range, the view must stay inside it
private _antenna = (handgunItems GVAR(trackerUnit)) param [0, ""];
([_antenna] call FUNC(getSpectrumDefaultFreq)) params ["_antennaMin", "_antennaMax"];
private _hasAntennaRange = _antennaMax > _antennaMin;

// initialize new values with current values
private _newMinFreq = _fmin;
private _newMaxFreq = _fmax;
private _selSpan = _selMax - _selMin;
private _selCenter = (_selMin + _selMax) / 2;


// zoom handling via Ctrl+mouse-wheel, around the center of the selection
if ( GVAR(spectrumCtrlKeyDown) ) then {
	private _anchor = (_selCenter max _fmin) min _fmax;

	// zoom out uses the inverse factor of zoom in, so the same number of steps in and out gets back to the start
	private _factor = if (_scroll > 0) then {
		(1 - _spanIncrement * _scroll) max 0.1
	} else {
		1 / ((1 + _spanIncrement * _scroll) max 0.1)
	};

	private _zoomMin = _anchor - (_anchor - _fmin) * _factor;
	private _zoomMax = _anchor + (_fmax - _anchor) * _factor;

	// cut at the antenna range
	if (_hasAntennaRange) then {
		_zoomMin = _zoomMin max _antennaMin;
		_zoomMax = _zoomMax min _antennaMax;
	};

	// don't zoom in further than the minimum span
	if (_zoomMax - _zoomMin >= _minSpan || {_zoomMax - _zoomMin > _fmax - _fmin}) then {
		_newMinFreq = _zoomMin;
		_newMaxFreq = _zoomMax;
		_selSpan = (_newMaxFreq - _newMinFreq) / 20;	// make selection span 1/20 of total span
		_selCenter = _anchor;
	};
};

// pan handling via Shift+mouse-wheel
if ( GVAR(spectrumShiftKeyDown) ) then {
	private _span = _newMaxFreq - _newMinFreq;
	private _offset = (_span * _spanIncrement * _scroll)/2;
	_newMinFreq = _newMinFreq + _offset;
	_newMaxFreq = _newMaxFreq + _offset;

	// stop at the antenna range, keeping the span
	if (_hasAntennaRange) then {
		if (_newMinFreq < _antennaMin) then {
			_newMinFreq = _antennaMin;
			_newMaxFreq = (_antennaMin + _span) min _antennaMax;
		};
		if (_newMaxFreq > _antennaMax) then {
			_newMaxFreq = _antennaMax;
			_newMinFreq = (_antennaMax - _span) max _antennaMin;
		};
	};
};

// keep the selection inside the view, without changing its width
_selSpan = _selSpan min (_newMaxFreq - _newMinFreq);
private _newSelMin = ((_selCenter - _selSpan/2) max _newMinFreq) min (_newMaxFreq - _selSpan);
private _newSelMax = _newSelMin + _selSpan;


// Vanilla Arma moves the selection on Shift+mouse-wheel too, a few frames after our function call.
// So we write our values now and again on each of the next frames, until vanilla is done.
// Each write is skipped if a newer scroll happened in the meantime, it writes its own values.
private _values = [_newMinFreq, _newMaxFreq, _newSelMin, _newSelMax];
missionNamespace setVariable [QGVAR(spectrumZoomPending), _values];

private _write = {
	params ["_values", "_last"];
	if !(missionNamespace getVariable [QGVAR(spectrumZoomPending), []] isEqualRef _values) exitWith {};

	_values params ["_newMinFreq", "_newMaxFreq", "_newSelMin", "_newSelMax"];
	missionNamespace setVariable ["#EM_FMin", _newMinFreq];
	missionNamespace setVariable ["#EM_FMax", _newMaxFreq];
	missionNamespace setVariable ["#EM_SelMin", _newSelMin];
	missionNamespace setVariable ["#EM_SelMax", _newSelMax];

	if (_last) then {
		missionNamespace setVariable [QGVAR(spectrumZoomPending), []];
	};
};

[_values, false] call _write;
for "_frame" from 1 to 5 do {
	[_write, [_values, _frame == 5], _frame] call CBA_fnc_execAfterNFrames;
};
