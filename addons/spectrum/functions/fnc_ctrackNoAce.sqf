#include "script_component.hpp"
/*/////////////////////////////////////////////////
Author: Crowdedlight
			   
File: fnc_ctrackNoAce.sqf
Parameters: _unit
Return: none

*///////////////////////////////////////////////
// devices that can be used without ACE: item, range, suffix for the attach actions
// non-ace is hardcoded to 5km for the 3km device for now
private _devices = [
	["crowsew_ctrack", 5000, ""],
	["crowsew_ctrack_6km", 6000, " (6km)"],
	["crowsew_ctrack_9km", 9000, " (9km)"]
];

// GUI selection 
GVAR(ctrackAskFreqOnConfirmNoAce) =
{
	params ["_dialogResult","_in"];
	_dialogResult params
	[
		"_freq"
	];
	//Get in params again
	_in params [["_unit",objNull,[objNull]], ["_item","crowsew_ctrack",[""]], ["_range",5000,[0]]];

	// broadcast event to all clients and JIP	
	[QGVAR(addBeacon), [_unit, _freq, _range, "ctrack"]] call CBA_fnc_serverEvent;

	// save variables on unit, the item is given back when it is detached
	_unit setVariable[QGVAR(ctrack_attached_item), _item, true];
	_unit setVariable[QGVAR(ctrack_attached_frequency), _freq, true];
};

GVAR(AskFreqCtrack) = {
	// get range from GVAR
	private _signalRange = GVAR(spectrumDeviceFrequencyRange)#1;
	private _half = _signalRange#0 + _signalRange#2/2;
	[
		localize "STR_CROWSEW_Spectrum_ctrack_no_ace_freq", 
		[
			["SLIDER",localize "STR_CROWSEW_Spectrum_ctrack_no_ace_freq_slider",[_signalRange#0,_signalRange#1,_half,1]] //min freq to max, default midpoint and showing 1 decimal
		],
		GVAR(ctrackAskFreqOnConfirmNoAce),
		{},
		_this
	] call zen_dialog_fnc_create;
};

// function to check if ctrack is in inventory
GVAR(hasCtrackCondition) = {
	// check for item in inventory
	params ["_caller", "_item"];

	private _unitUniqueItems = uniqueUnitItems [_caller, 0, 2, 2, 0, false];
	private _ctrackNum = _unitUniqueItems getOrDefault [_item, 0];
	(_ctrackNum > 0)
};

GVAR(hasVehicleInFrontCondition) = {
	params ["_caller"];
	// return true if player is looking at vehicle in front of them
	((!isNull cursorTarget) && { (cursorTarget distance _caller < 5) && {!(cursorTarget isKindOf "CAManBase")}})
};

GVAR(hasBeaconAlreadyCondition) = {
	params ["_caller"];
	((_caller getVariable[QGVAR(ctrack_attached_frequency), 0]) != 0)
};

GVAR(targetHasBeaconAlreadyCondition) = {
	params ["_caller"];
	private _target = cursorTarget;
	((_target getVariable[QGVAR(ctrack_attached_frequency), 0]) != 0)
};

// function for attaching 
GVAR(ctrackAttachToSelf) = {
	params ["_target", "_caller", "_actionId", "_arguments"];

	_arguments params ["_item", "_range"];

	// add beacon to self
	[_caller, _item, _range] call GVAR(AskFreqCtrack);

	// remove item from _caller
	_caller removeItem _item;
};
GVAR(ctrackAttachToTarget) = {
	params ["_target", "_caller", "_actionId", "_arguments"];

	// get vehicle player is pointing at
	private _target = cursorTarget;

	_arguments params ["_item", "_range"];

	// add beacon
	[_target, _item, _range] call GVAR(AskFreqCtrack);

	// remove item from _caller
	_caller removeItem _item;
};

GVAR(ctrackDetachFromSelf) = {
	params ["_target", "_caller", "_actionId", "_arguments"];

	//detach from self by removing the beacon
	[QGVAR(removeBeacon), [_caller, "ctrack"]] call CBA_fnc_serverEvent;

	// add item back into inventory 
	_caller addItem (_caller getVariable[QGVAR(ctrack_attached_item), "crowsew_ctrack"]);

	// remove local var 
	_caller setVariable[QGVAR(ctrack_attached_frequency), 0, true];
};
GVAR(ctrackDetachFromTarget) = {
	params ["_target", "_caller", "_actionId", "_arguments"];

	// get vehicle player is pointing at
	_target = cursorTarget;

	//detach from target by removing the beacon
	[QGVAR(removeBeacon), [_target, "ctrack"]] call CBA_fnc_serverEvent;

	// add item back into inventory 
	_caller addItem (_target getVariable[QGVAR(ctrack_attached_item), "crowsew_ctrack"]);

	// remove local var 
	_target setVariable[QGVAR(ctrack_attached_frequency), 0, true];
};

// add scroll wheel for "attaching ctrack to target" and "attaching ctrack to self". 
{
	_x params ["_item", "_range", "_suffix"];
	player addAction [(localize "STR_CROWSEW_Spectrum_ctrack_no_ace_attach_self") + _suffix, {_this call GVAR(ctrackAttachToSelf);}, [_item, _range], 1, false, true, "", format [QUOTE(([ARR_2(_this,'%1')] call GVAR(hasCtrackCondition)) && {!([_this] call GVAR(hasBeaconAlreadyCondition))}), _item]];
} forEach _devices;
// add scroll wheel for "detaching ctrack from self"
player addAction [localize "STR_CROWSEW_Spectrum_ctrack_no_ace_detach_self", {_this call GVAR(ctrackDetachFromSelf);}, nil, 1, false, true, "", QUOTE([_this] call GVAR(hasBeaconAlreadyCondition))];

// add scroll wheel for adding ctrack to vehicles/objects
{
	_x params ["_item", "_range", "_suffix"];
	player addAction [(localize "STR_CROWSEW_Spectrum_ctrack_no_ace_attach_vic") + _suffix, {_this call GVAR(ctrackAttachToTarget);}, [_item, _range], 1, false, true, "", format [QUOTE(([ARR_2(_this,'%1')] call GVAR(hasCtrackCondition)) && { ([_this] call GVAR(hasVehicleInFrontCondition)) && {!([_this] call GVAR(targetHasBeaconAlreadyCondition))}}), _item]];
} forEach _devices;
// add scroll wheel for detaching ctrack to vehicles/objects
player addAction [localize "STR_CROWSEW_Spectrum_ctrack_no_ace_detach_vic", {_this call GVAR(ctrackDetachFromTarget);}, nil, 1, false, true, "", QUOTE(([_this] call GVAR(hasVehicleInFrontCondition)) && {([_this] call GVAR(targetHasBeaconAlreadyCondition))})];

