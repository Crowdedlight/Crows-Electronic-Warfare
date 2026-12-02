#include "script_component.hpp"
/*/////////////////////////////////////////////////
Author: b-mayr-1984 - Bernhard Mayr 

File: fnc_spectrumDeviceKeyDown.sqf
Parameters: as per https://community.bistudio.com/wiki/User_Interface_Event_Handlers#onKeyDown
Return: false 	to not consume the key press event

Called on event for key pressed

*///////////////////////////////////////////////
params ["_displayOrControl", "_key", "_shift", "_ctrl", "_alt"];

// _shift/_ctrl tell if the modifier is held during this event, so every key press corrects the saved state.
// The key code covers pressing the modifier key itself.
GVAR(spectrumShiftKeyDown) = _shift || {_key in [DIK_LSHIFT, DIK_RSHIFT]};	// used for zooming functions
GVAR(spectrumCtrlKeyDown) = _ctrl || {_key in [DIK_LCONTROL, DIK_RCONTROL]};	// used for zooming functions

false // don't consume the key press event
