#include "script_component.hpp"
/*/////////////////////////////////////////////////
Author: b-mayr-1984 - Bernhard Mayr 

File: fnc_spectrumDeviceKeyUp.sqf
Parameters: as per https://community.bistudio.com/wiki/User_Interface_Event_Handlers#onKeyUp
Return: false 	to not consume the key press event

Called on event for key released

*///////////////////////////////////////////////
params ["_displayOrControl", "_key", "_shift", "_ctrl", "_alt"];

// Releasing the modifier key itself always clears it, whatever _shift/_ctrl report for that event.
// Releasing any other key corrects the saved state from _shift/_ctrl.
GVAR(spectrumShiftKeyDown) = _shift && {!(_key in [DIK_LSHIFT, DIK_RSHIFT])};	// used for zooming functions
GVAR(spectrumCtrlKeyDown) = _ctrl && {!(_key in [DIK_LCONTROL, DIK_RCONTROL])};	// used for zooming functions

false // don't consume the key press event
