(function () {
    "use strict";

    // Dota always writes the KV numbers into an item's tooltip. Artur's swag grows with
    // his level, so for this one item the stat lines are replaced with the real ones.
    const ITEM = "item_swag_artur";
    const LABEL = "ArturSwagStats";
    const BASE = {
        magic: 25, armor: 4, stats: 4, speed: 25, mana: 300, health: 175,
        active_speed: 20, active_armor: 5, active_attack: 60, barrier: 400, duration: 9,
    };
    const root = $.GetContextPanel();
    let tooltip = null;

    function Percent() {
        const unit = Players.GetLocalPlayerPortraitUnit();
        for (let slot = 0; slot < 17; slot++) {
            const item = Entities.GetItemInSlot(unit, slot);
            if (item !== -1 && Abilities.GetAbilityName(item) === ITEM) return Items.GetCurrentCharges(item);
        }
        return 10;
    }

    function Text(percent) {
        let text = $.Localize("#artur_swag_stats").replace("$percent", String(percent));
        for (const name in BASE) {
            text = text.replace("$" + name + "$", String(Math.round(BASE[name] * percent / 10) / 10));
        }
        return text;
    }

    function Refresh(details) {
        const original = details && details.FindChildTraverse("AbilityAttributes");
        if (!original) return;
        const image = details.FindChildTraverse("ItemImage");
        const ours = !!image && image.itemname === ITEM;
        let label = details.FindChildTraverse(LABEL);
        if (!ours) {
            if (label) {
                label.DeleteAsync(0);
                label.SetParent(root);
                original.visible = true;
            }
            return;
        }
        if (!label) {
            label = $.CreatePanel("Label", root, LABEL, { html: "true" });
            label.style.color = "#7a8a99";
            label.style.fontSize = "16px";
            label.style.margin = "4px 14px 8px 14px";
            label.style.width = "100%";
            label.SetParent(original.GetParent());
            original.GetParent().MoveChildBefore(label, original);
        }
        original.visible = false;
        const text = Text(Percent());
        if (label.text !== text) label.text = text;
    }

    function Think() {
        if (!root.IsValid()) return;
        if (!tooltip || !tooltip.IsValid()) tooltip = FindDotaHudElement("DOTAAbilityTooltip");
        if (tooltip) {
            Refresh(tooltip.FindChildTraverse("AbilityDetails"));
            Refresh(tooltip.FindChildTraverse("AbilityDetailsV2"));
        }
        $.Schedule(0.05, Think);
    }
    Think();
})();
