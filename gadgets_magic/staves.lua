local plant_list = {
    "default:junglegrass",
    "default:grass_1",
    "default:grass_2",
    "default:grass_3",
    "default:bush_sapling",
    "default:blueberry_bush_sapling",
    "default:marram_grass_1",
    "default:marram_grass_2",
    "default:marram_grass_3",
    "default:fern_1",
    "default:fern_2",
    "default:fern_3",
    "default:dry_grass_1",
    "default:dry_grass_2",
    "default:dry_grass_3",
    "default:dry_shrub",
}

gadgets.register_gadget({
    name = "gadgets_magic:staff_druid",
    description = "Druid's Staff",
    texture = "gadgets_magic_staff_druid.png",

    has_durability = true,
    uses = 64,
    custom_charge = true,

    repair_with = "magic_materials:februm_crystal",
    repair_uses = 8,

    use_sound = "gadgets_magic_earth_staff_cast",
    use_sound_gain = 1,

    custom_wear = true,
    custom_on_use = function(itemstack, user, pointed_thing)

        if type(user) ~= "userdata" then return end
        if not user:is_player() then return end

        local pos = core.get_pointed_thing_position(pointed_thing)
        if not pos then return end
        local node = core.get_node_or_nil(pos)
        if not node or node and core.is_protected(pos, user) then return end
        local success = false
        if node.name == "default:stone" then
            core.set_node(pos, {name = "default:cobble"})
            success = true
        elseif node.name == "default:cobble" then
            core.set_node(pos, {name = "default:gravel"})
            success = true
        elseif node.name == "default:gravel" then
            core.set_node(pos, {name = "default:sand"})
            success = true
        elseif node.name == "default:sand" then
            core.set_node(pos, {name = "default:dirt"})
            success = true
        elseif node.name == "default:dirt" then
            core.set_node(pos, {name = "default:dirt_with_grass"})
            success = true
        elseif node.name == "default:dirt_with_grass" then
            local above = {x = pos.x, y = pos. y + 1, z = pos.z}
            if core.is_protected(above, user) then return end
            local node_above = core.get_node_or_nil(above)
            if node_above and node_above.name == "air" then
                local new_node = plant_list[math.random(#plant_list)]
                core.set_node(above, {name = new_node})
            end
        end
        if success then
            local tile = core.registered_nodes[node.name] and core.registered_nodes[node.name].tiles and core.registered_nodes[node.name].tiles[1] or "tnt_smoke.png"
            core.add_particlespawner({
                amount = 32,
                time = 0.05,
                minpos = {x=pos.x-0.25, y=pos.y-0.25, z=pos.z-0.25},
                maxpos = {x=pos.x+0.25, y=pos.y+0.25, z=pos.z+0.25},
                minvel = {x=-1, y=0, z=-1},
                maxvel = {x=1, y=8, z=1},
                minacc = {x=0, y=-8, z=0},
                maxacc = {x=0, y=-8, z=0},
                minexptime = 1,
                maxexptime = 4,
                minsize = 1,
                maxsize = 3,
                texture = tile,
            })
            return true
        end
    end,
    recipe = {
        {
            {"magic_materials:magic_root", "magic_materials:magic_flower", "magic_materials:magic_root"},
            {"", "magic_materials:enchanted_staff", ""},
            {"", "magic_materials:earth_rune", ""}
        },
    },
})

local earth_staff_blacklist = {
    "df_underworld_items:slade_wall",
    "df_underworld_items:slade_brick",
    "df_underworld_items:slade",
    "default:obsidian",
    "default:obsidian_block",
    "default:obsidianbrick",
}


local function dig_node(user, pos)
    local playername = user:get_player_name()

    if core.is_protected(pos, playername) then
        return false
    end

    local node = core.get_node(pos)
    local nodename = node.name

    local nodeinfo = core.registered_nodes[nodename]
    if not nodeinfo then
        return false
    end

    if nodeinfo.on_dig then
        return nodeinfo.on_dig(pos, node, user)
    end

    -- will this ever happen
    local drops = core.get_node_drops(node)
    core.remove_node(pos)

    local inv = user:get_inventory()

    for _, item in ipairs(drops) do
        local leftover = inv:add_item("main", item)

        if not leftover:is_empty() then
            core.add_item(pos, leftover)
        end
    end

    return true
end

gadgets.register_gadget({
    name = "gadgets_magic:staff_earth",
    description = "Staff Of Earth",
    texture = "gadgets_magic_staff_earth.png",

    has_durability = true,
    uses = 64,
    custom_charge = true,

    repair_with = "magic_materials:februm_crystal",
    repair_uses = 8,

    use_sound = "gadgets_magic_earth_staff_cast",
    use_sound_gain = 1,

    custom_wear = true,
    custom_on_use = function(_, user, pointed_thing)

        if not user then return end
        if type(user) ~= "userdata" then return end
        if not user:is_player() then return end

        if not pointed_thing or pointed_thing and pointed_thing.type ~= "node" then
            return
        end

        local radius = 3
        local pos = core.get_pointed_thing_position(pointed_thing)
        local name = user:get_player_name()

        for x = -math.floor(radius/2), math.floor(radius/2) do
            for y = -math.floor(radius/2), math.floor(radius/2) do
                for z = -math.floor(radius/2), math.floor(radius/2) do
                    local t_pos = {x = pos.x + x, y = pos.y + y, z = pos.z + z}
                    if not core.is_protected(t_pos, name) then
                        local node = core.get_node_or_nil(t_pos)
                        if node and core.registered_nodes[node.name] and
                        (core.registered_nodes[node.name].liquidtype == "none" or
                        not core.registered_nodes[node.name].liquidtype) and
                        not earth_staff_blacklist[node.name] and
                        core.registered_nodes[node.name].diggable ~= false then
                            local tile = core.registered_nodes[node.name] and core.registered_nodes[node.name].tiles and core.registered_nodes[node.name].tiles[1] or "tnt_smoke.png"
                            local glow = core.registered_nodes[node.name].light_source or 0
                            core.dig_node(t_pos, user)
                            core.add_particlespawner({
                                amount = 16,
                                time = 0.05,
                                minpos = {x=t_pos.x-0.25, y=t_pos.y-0.25, z=t_pos.z-0.25},
                                maxpos = {x=t_pos.x+0.25, y=t_pos.y+0.25, z=t_pos.z+0.25},
                                minvel = {x=-1, y=-1, z=-1},
                                maxvel = {x=1, y=1, z=1},
                                minacc = {x=0, y=-8, z=0},
                                maxacc = {x=0, y=-8, z=0},
                                minexptime = 1,
                                maxexptime = 4,
                                minsize = 1,
                                maxsize = 2.5,
                                collision_detection = true,
                                glow = glow,
                                texture = tile,
                            })
                        end
                    end
                end
            end
        end
        return true
    end,
    recipe = {
        {
            {"default:steel_ingot", "magic_materials:earth_rune", "default:steel_ingot"},
            {"", "magic_materials:enchanted_staff", ""},
            {"", "magic_materials:fire_rune", ""},
        },
    }
})