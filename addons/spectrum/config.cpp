#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        units[] = {
            "crowsew_ctrack_effect",
            "crowsew_ctrack_effect_3km",
            "crowsew_ctrack_effect_6km",
            "crowsew_ctrack_effect_9km"
        };
        weapons[] = {
            "crowsew_tfar_icom", 
            "crowsew_ctrack",
            "crowsew_ctrack_6km",
            "crowsew_ctrack_9km",
            "crowsew_cmotion"
        };
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {"crowsEW_main", "crowsEW_zeus", "A3_Data_F_AoW_Loadorder"};
        author = "Crowdedlight";
        VERSION_CONFIG;
    };
};

PRELOAD_ADDONS;

#include "CfgEventhandlers.hpp"
#include "CfgSounds.hpp"

#include "radio_ids.hpp"
#include "CfgWeapons.hpp"
#include "CfgVehicles.hpp"
