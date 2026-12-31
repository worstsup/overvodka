const DotaHUD = GetDotaHud()
let Fixed = false
const HEROES_TO_DELETE = [
    "npc_dota_hero_pudge",
    "npc_dota_hero_kunkka",
    "npc_dota_hero_tinker",
    "npc_dota_hero_invoker",
    "npc_dota_hero_meepo",
    "npc_dota_hero_axe",
    "npc_dota_hero_phoenix",
    "npc_dota_hero_bounty_hunter",
    "npc_dota_hero_ursa",
    "npc_dota_hero_zuus",
    "npc_dota_hero_tidehunter",
    "npc_dota_hero_earthshaker",
    "npc_dota_hero_furion",
    "npc_dota_hero_clinkz",
    "npc_dota_hero_ogre_magi",
    "npc_dota_hero_ancient_apparition",
    "npc_dota_hero_bloodseeker",
    "npc_dota_hero_juggernaut",
    "npc_dota_hero_skeleton_king",
    "npc_dota_hero_rattletrap",
    "npc_dota_hero_storm_spirit",
    "npc_dota_hero_necrolyte",
    "npc_dota_hero_morphling",
    "npc_dota_hero_faceless_void",
    "npc_dota_hero_slark",
    "npc_dota_hero_weaver",
    "npc_dota_hero_riki",
    "npc_dota_hero_brewmaster",
    "npc_dota_hero_lion",
    "npc_dota_hero_omniknight",
    "npc_dota_hero_void_spirit",
    "npc_dota_hero_mars",
    "npc_dota_hero_phantom_lancer",
    "npc_dota_hero_ringmaster",
    "npc_dota_hero_primal_beast",
    "npc_dota_hero_warlock",
    "npc_dota_hero_spirit_breaker",
    "npc_dota_hero_templar_assassin",
    "npc_dota_hero_spectre",
    "npc_dota_hero_winter_wyvern",
    "npc_dota_hero_puck",
    "npc_dota_hero_abaddon",
    "npc_dota_hero_sniper",
    "npc_dota_hero_tusk",
    "npc_dota_hero_undying",
    "npc_dota_hero_ember_spirit",
    "npc_dota_hero_nyx_assassin",
    "npc_dota_hero_hoodwink",
    "npc_dota_hero_slardar",
    "npc_dota_hero_beastmaster",
    "npc_dota_hero_bristleback",
    "npc_dota_hero_rubick",
    "npc_dota_hero_antimage",
    "npc_dota_hero_pangolier",
    "npc_dota_hero_broodmother",
    "npc_dota_hero_sven",
    "npc_dota_hero_silencer",
    "npc_dota_hero_marci",
    "npc_dota_hero_windrunner",
    "npc_dota_hero_dark_seer",
]

function FixModelScene() {
    if (Fixed || !Game.GameStateIsBefore(DOTA_GameState.DOTA_GAMERULES_STATE_PRE_GAME)) {
        return;
    }

    const heroName = Game.GetPlayerInfo(LocalPIDPlayer)?.player_selected_hero;
    const strategyScreen = DotaHUD.FindChildTraverse("StrategyScreen");
    const preview = strategyScreen?.FindChildTraverse("Preview");
    const heroScene = preview?.FindChildTraverse("Preview3DItems");
    if (!heroScene || !HEROES_TO_DELETE.includes(heroName)) {
        $.Schedule(0.1, FixModelScene);
        return;
    }

    let royaleScene;
    if (heroName === "npc_dota_hero_warlock") {
        const sceneParent = heroScene.GetParent();
        royaleScene = sceneParent.FindChild("RoyaleKingPreview");
        if (!royaleScene) {
            heroScene.style.opacity = "0";
            royaleScene = $.CreatePanel("DOTAScenePanel", sceneParent, "RoyaleKingPreview", {
                unit: "npc_royale_king_preview",
                drawbackground: "false",
                particleonly: "false",
                renderdeferred: "false",
                allowrotation: "true",
                style: "width: 100%; height: 100%; opacity: 0; transform: translateX(8px) translateY(-63px) scale3d(0.87, 0.87, 1);"
            });
            sceneParent.MoveChildBefore(royaleScene, heroScene);
        }
        if (!royaleScene.BHasClass("SceneLoaded")) {
            $.Schedule(0.05, FixModelScene);
            return;
        }

    }

    if (!heroScene.BHasClass("SceneLoaded")) {
        $.Schedule(0.1, FixModelScene);
        return;
    }

    Fixed = true;
    heroScene.FireEntityInput("*", "RunScriptCode", `
        if thisEntity:GetClassname() == 'dota_item_wearable' then
            thisEntity:SetContextThink('delete',function() UTIL_Remove(thisEntity) end,0)
        end
    `);

    if (royaleScene) {
        $.Schedule(0, () => {
            if (heroScene.IsValid() && royaleScene.IsValid()) {
                heroScene.style.visibility = "collapse";
                royaleScene.style.opacity = "1";
            }
        });
    }
}

FixModelScene()