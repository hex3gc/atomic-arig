H3_ARIG_RECYCLING = nil

if mods["recycler"] then
    H3_ARIG_RECYCLING = require("__recycler__/recycling")
end

local function doesTableContain(table, doIExist)
    for _, val in pairs(table) do
        if val == doIExist then
            return true;
        end
    end
    return false;
end

local function removeItemFromRecipe(recipeName, itemName)
    for i, ingredient in pairs(data.raw["recipe"][recipeName].ingredients) do
        if ingredient.name == itemName then
            table.remove(data.raw["recipe"][recipeName].ingredients, i);
        end
    end
end

local function removeItemFromRecipeResults(recipeName, itemName)
    for i, ingredient in pairs(data.raw["recipe"][recipeName].results) do
        if ingredient.name == itemName then
            table.remove(data.raw["recipe"][recipeName].results, i);
        end
    end
end

local function addItemToRecipe(recipeName, itemName, quantity)
    table.insert(data.raw["recipe"][recipeName].ingredients, {type = "item", name = itemName, amount = quantity});
end

local function addFluidToRecipe(recipeName, fluidName, quantity)
    table.insert(data.raw["recipe"][recipeName].ingredients, {type = "fluid", name = fluidName, amount = quantity});
end

local function removePackFromTech(techName, itemName)
    for i, ingredient in pairs(data.raw["technology"][techName].unit.ingredients) do
        if ingredient[1] == itemName then
            table.remove(data.raw["technology"][techName].unit.ingredients, i);
        end
    end
end

local function addPackToTech(techName, itemName, quantity)
    for i, ingredient in pairs(data.raw["technology"][techName].unit.ingredients) do
        if ingredient[1] == itemName then
            return;
        end
    end
    table.insert(data.raw["technology"][techName].unit.ingredients, {itemName, quantity});
end

-- #region PLANET

-- Add uranium ore to Arig
data.raw["planet"]["arig"].map_gen_settings.autoplace_controls =
{
    ["arig_sand"] = {
          size = 1,
          frequency = 1,
          },
    ["arig_stone"] = {},
    ["uranium-ore"] = -- Add uranium ore
    {
        richness = 1,
        frequency = 6,
        Size = 1,
    },
    ["arig_cliff"] = {},
    ["arig_rocks"] = {},
    ["arig_crash"] = {},
    ["heavy-oil-geyser"] = 
    {
        richness = 2,
        frequency = 10,
        Size = 4,
    },
};
data.raw["planet"]["arig"].map_gen_settings.autoplace_settings =
{
    ["tile"] =
    {
        settings =
        {
            ["arig-sand"] = {},
            ["arig-deep-sand"] = {},
            ["arig-stable-sand"] = {},
            ["planetaris-sandstone-1"] = {},
            ["planetaris-sandstone-2"] = {},
            ["planetaris-sandstone-3"] = {},
            ["planetaris-arig-rock"] = {},
        }
    },
    ["decorative"] =
    {
        settings =
        {
            ["arig-red-desert-decal"] = {},
            ["arig-sand-decal"] = {},
            ["arig-brown-fluff"] = {},
            ["arig-brown-fluff-dry"] = {},
            ["arig-small-sand-rock"] = {},
            ["arig-crack-decal"] = {},
            ["arig-crack-decal-large"] = {},
            ["arig-tiny-rock-cluster"] = {},
            ["arig-dune-decal"] = {},
            ["arig-pumice-relief-decal"] = {},

        }
    },
    ["entity"] =
    {
        settings =
        {
            ["stone"] = {},
            ["uranium-ore"] = {},
            ["arig-big-sand-rock"] = {},
            ["arig-medium-sand-rock"] = {},
            ["planetaris-cactus-plant"] = {},
            ["heavy-oil-geyser"] = {},
            ["arig-crash"] = {},
        }
    }
};

-- Change space location params
data.raw["planet"]["arig"].orientation = 0.40;
if data.raw["space-connection"]["vulcanus-arig"] ~= nil then
    data.raw["space-connection"]["vulcanus-arig"].length = 25000;
end

-- Remove uranium ore from Nauvis
for i, autoplace in pairs(data.raw["planet"]["nauvis"].map_gen_settings.autoplace_controls) do
    if i == "uranium-ore" then
        data.raw["planet"]["nauvis"].map_gen_settings.autoplace_controls[i] = nil;
    end
end
for i, autoplace in pairs(data.raw["planet"]["nauvis"].map_gen_settings.autoplace_settings["entity"].settings) do
    if i == "uranium-ore" then
        data.raw["planet"]["nauvis"].map_gen_settings.autoplace_settings["entity"].settings[i] = nil;
    end
end

-- #endregion

-- #region TECHNOLOGY

-- Replace nuclear science pack with compression science
for i, technology in pairs(data.raw["technology"]) do
    if technology.prerequisites then
        for j = #technology.prerequisites, 1, -1 do
            local prerequisite = technology.prerequisites[j]
            if prerequisite == "nuclear-science-pack" then
                table.remove(technology.prerequisites, j);
                if not doesTableContain(technology.prerequisites, "planetaris-compression-science") then
                    table.insert(technology.prerequisites, "planetaris-compression-science");
                end
            elseif prerequisite == "planetaris-heavy-glass" or prerequisite == "planetaris-glass" then -- Remove glass prereqs
                table.remove(technology.prerequisites, j);
                if not doesTableContain(technology.prerequisites, "planetaris-sand-sifting") then
                    table.insert(technology.prerequisites, "planetaris-sand-sifting");
                end
            end
        end
    end
    if technology.unit and technology.unit.ingredients then
        local newIngredients = {};
        local foundCompressionPack = false;
        for _, ingredient in ipairs(technology.unit.ingredients) do
            local packName = ingredient[1];
            if packName == "nuclear-science-pack" then
                packName = "planetaris-compression-science-pack";
            end
            if packName ~= "planetaris-compression-science-pack" then
                table.insert(newIngredients, ingredient);
            elseif foundCompressionPack == false then
                table.insert(newIngredients, {packName, ingredient[2]});
                foundCompressionPack = true;
            end
        end
        technology.unit.ingredients = newIngredients;
    end
end

for _, lab in pairs(data.raw["lab"]) do
    for i = #(lab.inputs or {}), 1, -1 do
        if lab.inputs[i] == "nuclear-science-pack" then
            table.remove(lab.inputs, i);
        end
    end
end

-- Prereqs
table.insert(data.raw["technology"]["uranium-processing"].prerequisites, "planetaris-compression");
table.insert(data.raw["technology"]["planetaris-compression-science"].prerequisites, "uranium-processing");
data.raw["technology"]["planetaris-compression"].prerequisites = {"planetaris-sand-sifting"};
data.raw["technology"]["planetaris-advanced-solar-panel"].prerequisites = {"planetaris-silica-processing"};

-- Fix Kovarex
if data.raw["technology"]["kovarex-enrichment-process"].unit ~= nil then
    data.raw["technology"]["kovarex-enrichment-process"].unit.count = 1000;
    data.raw["technology"]["kovarex-enrichment-process"].unit.time = 60;
    data.raw["technology"]["kovarex-enrichment-process"].unit.ingredients = 
    {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"space-science-pack", 1},
        {"planetaris-compression-science-pack", 1}
    }
end

-- Remove nuclear science
data.raw["technology"]["nuclear-science-pack"] = nil;

-- Remove glass research, combine into sifting. Also move sandstone brick back
data.raw["technology"]["planetaris-glass"] = nil;
data.raw["technology"]["planetaris-heavy-glass"] = nil;
table.insert(data.raw["technology"]["planetaris-sand-sifting"].effects, {type = "unlock-recipe", recipe = "planetaris-glass-panel"});
table.insert(data.raw["technology"]["planetaris-sand-sifting"].effects, {type = "unlock-recipe", recipe = "planetaris-heavy-glass"});
table.insert(data.raw["technology"]["planetaris-sand-sifting"].effects, {type = "unlock-recipe", recipe = "planetaris-sandstone-brick"});

for i, effect in pairs(data.raw["technology"]["planetaris-compression"].effects) do
    if effect.recipe == "planetaris-sandstone-brick" then
        table.remove(data.raw["technology"]["planetaris-compression"].effects, i);
    end
end

-- Remove Vulcanus requirement from Arig
data.raw["technology"]["planet-discovery-arig"].prerequisites = {"space-platform-thruster"};
removePackFromTech("planet-discovery-arig", "metallurgic-science-pack");

-- Add simple calcite processes to Arig
table.insert(data.raw["technology"]["planetaris-sand-sifting"].effects, {type = "unlock-recipe", recipe = "steam-condensation"});
table.insert(data.raw["technology"]["planetaris-advanced-sand-sifting"].effects, {type = "unlock-recipe", recipe = "simple-coal-liquefaction"});

-- Add concrete sandstone to compression tech
table.insert(data.raw["technology"]["planetaris-compression"].effects, {type = "unlock-recipe", recipe = "h3-arig-sandstone-brick-concrete"});
table.insert(data.raw["technology"]["planetaris-compression"].effects, {type = "unlock-recipe", recipe = "h3-arig-sandstone-brick-refined-concrete"});

-- Add simulating units to reactors
--data.raw["technology"]["nuclear-power"].prerequisites = {"planetaris-simulating-unit"};

-- Raw quartz productivity localized to Arig
removePackFromTech("planetaris-raw-quartz-productivity", "metallurgic-science-pack");

-- Remove vulcanus from advanced solar panels
removePackFromTech("planetaris-advanced-solar-panel", "metallurgic-science-pack");

-- Quantum processor simulating unit prereq
--table.insert(data.raw["technology"]["quantum-processor"].prerequisites, "planetaris-simulating-unit");

-- Remove production science from some techs, balancing out the progression a bit more
if data.raw["technology"]["kovarex-enrichment-process"].unit ~= nil then
    removePackFromTech("kovarex-enrichment-process", "production-science-pack");
end
data.raw["technology"]["kovarex-enrichment-process"].prerequisites = {"planetaris-compression-science"};
removePackFromTech("planetaris-sandstone-foundation", "production-science-pack");
data.raw["technology"]["planetaris-sandstone-foundation"].prerequisites = {"planetaris-compression-science"};
removePackFromTech("planetaris-silica-processing", "production-science-pack");
data.raw["technology"]["planetaris-silica-processing"].prerequisites = {"planetaris-compression-science"};
removePackFromTech("planetaris-advanced-solar-panel", "production-science-pack");
--removePackFromTech("planetaris-simulating-unit", "production-science-pack");
addPackToTech("nuclear-power", "space-science-pack", 1);

-- change water harvesting prereqs
data.raw["technology"]["planetaris-water-harvesting"].prerequisites = {"planetaris-sand-sifting"};

-- vulcanus science pack embargo
removePackFromTech("planetaris-supported-solar-panel", "metallurgic-science-pack");

-- vulcanus science pack embargo 2
removePackFromTech("planetaris-arig-roboport", "metallurgic-science-pack");
removePackFromTech("planetaris-big-chest", "metallurgic-science-pack");

-- I don't mind the container anymore
--[[
if settings.startup["h3-arig-removeContainer"].value == true then
    data.raw["technology"]["planetaris-big-chest"] = nil;
end
]]

-- Anything done to belts must be done without Hyarion, since that changes too much
if not mods["planetaris-hyarion"] then
    -- Optionally make belts higher tech and more difficult to craft
    if settings.startup["h3-arig-difficultBelts"].value == true then
        -- Tech
        data.raw["technology"]["planetaris-hyper-transport-belt"].prerequisites = {"carbon-fiber", "electromagnetic-science-pack", "planetaris-silica-processing", "turbo-transport-belt"};
        addPackToTech("planetaris-hyper-transport-belt", "agricultural-science-pack", 1);
        addPackToTech("planetaris-hyper-transport-belt", "electromagnetic-science-pack", 1);

        -- Recipe
        removeItemFromRecipe("planetaris-hyper-transport-belt", "planetaris-silica");
        addItemToRecipe("planetaris-hyper-transport-belt", "planetaris-silica", 1);
        addItemToRecipe("planetaris-hyper-transport-belt", "carbon-fiber", 1);
        addItemToRecipe("planetaris-hyper-transport-belt", "superconductor", 1);

        removeItemFromRecipe("planetaris-hyper-underground-belt", "planetaris-silica");
        addItemToRecipe("planetaris-hyper-underground-belt", "planetaris-silica", 5);
        addItemToRecipe("planetaris-hyper-underground-belt", "carbon-fiber", 5);
        addItemToRecipe("planetaris-hyper-underground-belt", "superconductor", 5);

        removeItemFromRecipe("planetaris-hyper-splitter", "planetaris-silica");
        addItemToRecipe("planetaris-hyper-splitter", "carbon-fiber", 2);
        addItemToRecipe("planetaris-hyper-splitter", "superconductor", 2);

        if H3_ARIG_RECYCLING ~= nil then
            H3_ARIG_RECYCLING.generate_recycling_recipe(data.raw["recipe"]["planetaris-hyper-transport-belt"])
            H3_ARIG_RECYCLING.generate_recycling_recipe(data.raw["recipe"]["planetaris-hyper-underground-belt"])
            H3_ARIG_RECYCLING.generate_recycling_recipe(data.raw["recipe"]["planetaris-hyper-splitter"])
        end

        -- Entity
        data.raw["transport-belt"]["planetaris-hyper-transport-belt"].speed = 0.1875;
        data.raw["underground-belt"]["planetaris-hyper-underground-belt"].speed = 0.1875;
        data.raw["splitter"]["planetaris-hyper-splitter"].speed = 0.1875;
    end
end

-- #endregion

-- #region RECIPE

-- Change heavy glass to contain steel because all my homies hate Vulcanus
removeItemFromRecipe("planetaris-heavy-glass", "tungsten-plate");
removeItemFromRecipe("planetaris-heavy-glass", "planetaris-glass-panel");
addItemToRecipe("planetaris-heavy-glass", "steel-plate", 4);
addItemToRecipe("planetaris-heavy-glass", "copper-plate", 4);
addItemToRecipe("planetaris-heavy-glass", "planetaris-glass-panel", 2);

-- Add uranium to planetaris science
removeItemFromRecipe("planetaris-compression-science-pack", "planetaris-sandstone-brick");
addItemToRecipe("planetaris-compression-science-pack", "uranium-238", 1);

-- Add uranium ore to sand sifting, and extra sulfur to compensate for additional costs elsewhere
removeItemFromRecipeResults("planetaris-sand-sifting", "sulfur");
table.insert(data.raw["recipe"]["planetaris-sand-sifting"].results, {type = "item", name = "uranium-ore", amount = 1,  independent_probability = 0.04, show_details_in_recipe_tooltip = false});
table.insert(data.raw["recipe"]["planetaris-sand-sifting"].results, {type = "item", name = "sulfur", amount = 1,  independent_probability = 0.04, show_details_in_recipe_tooltip = false});
table.insert(data.raw["recipe"]["planetaris-advanced-sand-sifting"].results, {type = "item", name = "uranium-ore", amount = 1,  independent_probability = 0.2, show_details_in_recipe_tooltip = false});

-- Double sandstone brick usage in quartz to compensate for its removal from science
removeItemFromRecipe("planetaris-raw-quartz", "planetaris-sandstone-brick");
addItemToRecipe("planetaris-raw-quartz", "planetaris-sandstone-brick", 4);

-- Assembler 4 recipe: Add nuclear components, remove tungsten, remove EM plant
--[[
data.raw["recipe"]["planetaris-assembling-machine-4"].ingredients =
{
    {type = "item", name = "planetaris-simulating-unit", amount = 10},
    {type = "item", name = "assembling-machine-3", amount = 2},
    {type = "item", name = "uranium-fuel-cell", amount = 4},
};
data.raw["recipe"]["planetaris-assembling-machine-4"].category = "crafting";
]]

-- Atom forge recipe: Add simulating unit and nuclear components
data.raw["recipe"]["atan-atom-forge"].ingredients =
{
    {type = "item", name = "centrifuge", amount = 2},
    {type = "item", name = "processing-unit", amount = 40},
    {type = "item", name = "planetaris-heavy-glass", amount = 20},
    {type = "item", name = "refined-concrete", amount = 100},
    {type = "item", name = "uranium-fuel-cell", amount = 24},
};
data.raw["recipe"]["atan-atom-forge"].surface_conditions =
{
    {
        property = "planetaris-dust-concentration",
        min = 50,
        max = 100,
    }
};

-- Make simulating units cheaper on heavy glass, remove EM plant restriction because why
--[[
removeItemFromRecipe("planetaris-simulating-unit", "planetaris-heavy-glass");
removeItemFromRecipe("planetaris-simulating-unit", "planetaris-silica");
addItemToRecipe("planetaris-simulating-unit", "planetaris-heavy-glass", 2);
addItemToRecipe("planetaris-simulating-unit", "planetaris-silica", 5);
addFluidToRecipe("planetaris-simulating-unit", "sulfuric-acid", 5);
data.raw["recipe"]["planetaris-simulating-unit"].category = "electronics";
]]

-- EM -> Metallurgy for belts
if not mods["planetaris-hyarion"] then
    data.raw["recipe"]["planetaris-hyper-transport-belt"].categories = { "metallurgy" };
    data.raw["recipe"]["planetaris-hyper-underground-belt"].categories = { "metallurgy" };
    data.raw["recipe"]["planetaris-hyper-splitter"].categories = { "metallurgy" };
    data.raw["recipe"]["planetaris-hyper-transport-belt"].surface_conditions =
    {
        {
            property = "pressure",
            min = 4000,
            max = 4000,
        }
    };
    data.raw["recipe"]["planetaris-hyper-underground-belt"].surface_conditions =
    {
        {
            property = "pressure",
            min = 4000,
            max = 4000,
        }
    };
    data.raw["recipe"]["planetaris-hyper-splitter"].surface_conditions =
    {
        {
            property = "pressure",
            min = 4000,
            max = 4000,
        }
    };
end

-- Change centrifuge
removeItemFromRecipe("centrifuge", "steel-plate");
addItemToRecipe("centrifuge", "planetaris-heavy-glass", 20);

-- Change reactor recipes
removeItemFromRecipe("nuclear-reactor", "advanced-circuit");
removeItemFromRecipe("nuclear-reactor", "steel-plate");
removeItemFromRecipe("nuclear-reactor", "copper-plate");
addItemToRecipe("nuclear-reactor", "steel-plate", 100);
addItemToRecipe("nuclear-reactor", "copper-plate", 100);
addItemToRecipe("nuclear-reactor", "planetaris-heavy-glass", 100);
addItemToRecipe("nuclear-reactor", "processing-unit", 100);
addItemToRecipe("fission-reactor-equipment", "planetaris-glass-panel", 20);

--removeItemFromRecipe("quantum-processor", "processing-unit");
--addItemToRecipe("quantum-processor", "planetaris-simulating-unit", 1);

-- Simple recipe for sandstone, might serve as a stone sink
data.raw["recipe"]["planetaris-sandstone-brick"].categories = { "crafting-with-fluid" };
removeItemFromRecipe("planetaris-sandstone-brick", "planetaris-pure-sand");
addFluidToRecipe("planetaris-sandstone-brick", "planetaris-pure-sand", 500);
addItemToRecipe("planetaris-sandstone-brick", "stone", 40);
removeItemFromRecipe("planetaris-glass-panel", "planetaris-pure-sand-barrel");
removeItemFromRecipeResults("planetaris-glass-panel", "barrel");
addItemToRecipe("planetaris-glass-panel", "planetaris-sandstone-brick", 2);

-- Add advanced recipe to press tech
table.insert(data.raw["technology"]["planetaris-compression"].effects, {type = "unlock-recipe", recipe = "h3-arig-sandstone-brick-compression"});

-- Press gains heavy glass requirement
removeItemFromRecipe("planetaris-press", "steel-plate");
addItemToRecipe("planetaris-press", "planetaris-heavy-glass", 20);

-- Change heavy glass graphics
data.raw["item"]["planetaris-heavy-glass"].icon = "__atomic-arig__/graphics/icons/h3-arig-heavy-glass.png";
data.raw["recipe"]["planetaris-heavy-glass"].icon = "__atomic-arig__/graphics/icons/h3-arig-heavy-glass.png";

-- Optional: All Press recipes use lubricant as a running cost, with efficiency gains for some of the chemical recipes
--[[
if settings.startup["h3-arig-lubricatedPress"].value == true then

    -- Efficiency gains not needed due to 50% productivity (i forgot)
    removeItemFromRecipe("planetaris-plastic-bar", "petroleum-gas");
    addFluidToRecipe("planetaris-plastic-bar", "petroleum-gas", 20);

    removeItemFromRecipe("solid-fuel-from-heavy-oil", "heavy-oil");
    addFluidToRecipe("solid-fuel-from-heavy-oil", "heavy-oil", 5);

    removeItemFromRecipe("solid-fuel-from-light-oil", "light-oil");
    addFluidToRecipe("solid-fuel-from-light-oil", "light-oil", 5);

    removeItemFromRecipe("solid-fuel-from-petroleum-gas", "petroleum-gas");
    addFluidToRecipe("solid-fuel-from-petroleum-gas", "petroleum-gas", 15);

    -- Generic running cost
    local pressCategories = data.raw["assembling-machine"]["planetaris-press"].crafting_categories;
    for recipeName, recipe in pairs(data.raw["recipe"]) do
        local isPressRecipe = false;
        for _, category in pairs(recipe.categories or { recipe.category or "crafting" }) do
            if doesTableContain(pressCategories, category) then
                isPressRecipe = true;
            end
        end

        if isPressRecipe and recipe.ingredients then
            local fluidCount = 0;
            local hasLubricant = false;
            for _, ingredient in pairs(recipe.ingredients) do
                if ingredient.type == "fluid" then
                    fluidCount = fluidCount + 1;
                    hasLubricant = hasLubricant or ingredient.name == "lubricant";
                end
            end

            -- The Press only has two fluid inputs
            if fluidCount < 2 and not hasLubricant then
                addFluidToRecipe(recipeName, "lubricant", 5);
            end
        end
    end
end
]]

-- Optional: Make water harvesting much less efficient (We are on a dry planet after all)
if settings.startup["h3-arig-harderWater"].value == true then
    data.raw["recipe"]["planetaris-water-harvesting"].results = {{type="fluid", name="water", amount=10}};
end

if H3_ARIG_RECYCLING ~= nil then
    H3_ARIG_RECYCLING.generate_recycling_recipe(data.raw["recipe"]["planetaris-heavy-glass"])
    H3_ARIG_RECYCLING.generate_recycling_recipe(data.raw["recipe"]["atan-atom-forge"])
    H3_ARIG_RECYCLING.generate_recycling_recipe(data.raw["recipe"]["centrifuge"])
    H3_ARIG_RECYCLING.generate_recycling_recipe(data.raw["recipe"]["nuclear-reactor"])
    H3_ARIG_RECYCLING.generate_recycling_recipe(data.raw["recipe"]["fission-reactor-equipment"])
    H3_ARIG_RECYCLING.generate_recycling_recipe(data.raw["recipe"]["planetaris-sandstone-brick"])
    H3_ARIG_RECYCLING.generate_recycling_recipe(data.raw["recipe"]["planetaris-glass-panel"])
    H3_ARIG_RECYCLING.generate_recycling_recipe(data.raw["recipe"]["planetaris-press"])
end

-- #endregion

-- #region ENTITY

-- Modify Assembler 4, slight nerf to put it below the advanced assembler from AoP
--data.raw["assembling-machine"]["planetaris-assembling-machine-4"].energy_source = {type = "void"};
--data.raw["assembling-machine"]["planetaris-assembling-machine-4"].allowed_effects = {"speed", "productivity", "quality"};

--[[
data.raw["assembling-machine"]["planetaris-assembling-machine-4"].crafting_speed = 1.75;
data.raw["item"]["planetaris-assembling-machine-4"].weight = data.raw["item"]["assembling-machine-3"].weight; -- only 3 could fit on a rocket for some reason
data.raw["assembling-machine"]["planetaris-assembling-machine-4"].energy_usage = "232kW";
]]

-- Modify Atom Forge, halved energy usage to justify higher crafting costs
--data.raw["assembling-machine"]["atan-atom-forge"].energy_source = {type = "void"};
--data.raw["assembling-machine"]["atan-atom-forge"].allowed_effects = {"speed", "productivity", "quality"};
table.insert(data.raw["assembling-machine"]["atan-atom-forge"].crafting_categories, "compressing-or-crafting");
data.raw["assembling-machine"]["atan-atom-forge"].energy_usage = "1250kW";
--[[
data.raw["assembling-machine"]["atan-atom-forge"].surface_conditions =
{
    {
        property = "planetaris-dust-concentration",
        min = 50,
        max = 100,
    }
};
]]

-- Add Arig science crafting category to machines
for i, machine in pairs(data.raw["assembling-machine"]) do
    if doesTableContain(machine.crafting_categories, "crafting") or doesTableContain(machine.crafting_categories, "compressing") then
        table.insert(machine.crafting_categories, "compressing-or-crafting");
    end
end
data.raw["recipe"]["planetaris-compression-science-pack"].categories = { "compressing-or-crafting" };

-- Reverse change to furnaces because we killed pure sand barrels
local stone_furnace = data.raw["furnace"]["stone-furnace"]
if stone_furnace then
  if stone_furnace.result_inventory_size == 2 then
    stone_furnace.result_inventory_size = 1
  end
end

local steel_furnace = data.raw["furnace"]["steel-furnace"]
if steel_furnace then
  if steel_furnace.result_inventory_size == 2 then
    steel_furnace.result_inventory_size = 1
  end
end

local electric_furnace = data.raw["furnace"]["electric-furnace"]
if electric_furnace then
  if electric_furnace.result_inventory_size == 2 then
    electric_furnace.result_inventory_size = 1
  end
end

-- #endregion

-- #region MOD COMPAT

-- Paracelsin: Add new concrete recipes to productivity research
if mods["Paracelsin"] then
    table.insert(data.raw["technology"]["concrete-productivity"].effects, { type = "change-recipe-productivity", recipe = "h3-arig-sandstone-brick-concrete", change = 0.1});
    table.insert(data.raw["technology"]["concrete-productivity"].effects, { type = "change-recipe-productivity", recipe = "h3-arig-sandstone-brick-refined-concrete", change = 0.1});
end

-- Maraxsis: Glass productivity also affects Arig glasses
if mods["maraxsis"] then
    -- table.insert(data.raw["technology"]["maraxsis-glass-productivity"].effects, { type = "change-recipe-productivity", recipe = "planetaris-glass-panel", change = 0.1});
    table.insert(data.raw["technology"]["maraxsis-glass-productivity"].effects, { type = "change-recipe-productivity", recipe = "planetaris-heavy-glass", change = 0.1});
    addPackToTech("maraxsis-glass-productivity", "planetaris-compression-science-pack", 1);
    table.insert(data.raw["technology"]["maraxsis-glass-productivity"].prerequisites, "planetaris-compression-science");
end

-- Atomic robots: Add to Arig tech progression, adjust stats so that power draw is reduced but not entirely removed
if mods["AtomicRobotsFix2Boost"] then
    -- Recipe
    data.raw["recipe"]["atomic-logistic-robot"].categories = { "advanced-centrifuging-or-crafting" };
    removeItemFromRecipe("atomic-logistic-robot", "fission-reactor-equipment");
    addItemToRecipe("atomic-logistic-robot", "uranium-fuel-cell", 1);
    addItemToRecipe("atomic-logistic-robot", "planetaris-raw-diamond", 1);
    addItemToRecipe("atomic-logistic-robot", "supercapacitor", 2);
    addItemToRecipe("atomic-logistic-robot", "low-density-structure", 1);

    data.raw["recipe"]["atomic-construction-robot"].categories = { "advanced-centrifuging-or-crafting" };
    removeItemFromRecipe("atomic-construction-robot", "fission-reactor-equipment");
    addItemToRecipe("atomic-construction-robot", "uranium-fuel-cell", 1);
    addItemToRecipe("atomic-construction-robot", "planetaris-raw-diamond", 1);
    addItemToRecipe("atomic-construction-robot", "superconductor", 2);
    addItemToRecipe("atomic-construction-robot", "low-density-structure", 1);

    if H3_ARIG_RECYCLING ~= nil then
        H3_ARIG_RECYCLING.generate_recycling_recipe(data.raw["recipe"]["atomic-logistic-robot"])
        H3_ARIG_RECYCLING.generate_recycling_recipe(data.raw["recipe"]["atomic-construction-robot"])
    end

    -- Tech
    data.raw["technology"]["atomic-logistic-robots"].prerequisites = {"utility-science-pack", "planetaris-compression-science", "electromagnetic-science-pack"};
    addPackToTech("atomic-logistic-robots", "utility-science-pack", 1);
    addPackToTech("atomic-logistic-robots", "space-science-pack", 1);
    addPackToTech("atomic-logistic-robots", "planetaris-compression-science-pack", 1);
    addPackToTech("atomic-logistic-robots", "electromagnetic-science-pack", 1);

    data.raw["technology"]["atomic-construction-robots"].prerequisites = {"utility-science-pack", "planetaris-compression-science", "electromagnetic-science-pack"};
    addPackToTech("atomic-construction-robots", "utility-science-pack", 1);
    addPackToTech("atomic-construction-robots", "space-science-pack", 1);
    addPackToTech("atomic-construction-robots", "planetaris-compression-science-pack", 1);
    addPackToTech("atomic-construction-robots", "electromagnetic-science-pack", 1);

    -- Entity
    data.raw["construction-robot"]["atomic-construction-robot"].speed = 0.09;
    data.raw["construction-robot"]["atomic-construction-robot"].max_payload_size = 2;
    data.raw["construction-robot"]["atomic-construction-robot"].max_energy = "3MJ";
    data.raw["construction-robot"]["atomic-construction-robot"].energy_per_tick = "0.01kJ";
    data.raw["construction-robot"]["atomic-construction-robot"].speed_multiplier_when_out_of_energy = 0.5;
    data.raw["construction-robot"]["atomic-construction-robot"].energy_per_move = "1kJ";

    data.raw["logistic-robot"]["atomic-logistic-robot"].speed = 0.09;
    data.raw["logistic-robot"]["atomic-logistic-robot"].max_payload_size = 2;
    data.raw["logistic-robot"]["atomic-logistic-robot"].max_energy = "3MJ";
    data.raw["logistic-robot"]["atomic-logistic-robot"].energy_per_tick = "0.01kJ";
    data.raw["logistic-robot"]["atomic-logistic-robot"].speed_multiplier_when_out_of_energy = 0.5;
    data.raw["logistic-robot"]["atomic-logistic-robot"].energy_per_move = "1kJ";
end

-- #endregion
