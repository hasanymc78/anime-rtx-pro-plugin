local msg = require "mp.msg"
local options = require "mp.options"

local opts = {
    auto_start = true, default_res_mode = "auto", atmosphere_enabled = true,
    spatial_3d_enabled = true, spatial_3d_level = 2, night_audio_enabled = true,
    cas_enabled = true, color_enabled = true, grain_enabled = true,
    cas_strength = 0.12, contrast_boost = 3, saturation_boost = 5, gamma_boost = 1, grain_amount = 24,
    key_master_all = "7", key_res_auto = "F5", key_res_auto_alt = "1",
    key_res_480 = "F6", key_res_720 = "F7", key_res_1080 = "F8",
    key_res_lite = "2", key_res_off = "3", key_atmo = "F1", key_compare = "F2", key_perf = "F3",
    key_3d_audio = "8", key_3d_level = "9", key_night_audio = "4",
    key_cas = "5", key_color = "6", key_grain = "g",
    key_ab_loop = "l", key_next_ep = "n", key_prev_ep = "p", key_ontop = "t", key_status = "0"
}
options.read_options(opts, "anime_rtx_pro")

local function exists(n)
    local f = io.open(mp.command_native({"expand-path", "~~/shaders/" .. n}), "r")
    if f then f:close() return true end
    return false
end

local function chain(l)
    local v = {}
    for _, n in ipairs(l) do if exists(n) then table.insert(v, "~~/shaders/" .. n) end end
    return table.concat(v, ":")
end

local art_hq = exists("ArtCNN_C4F32_DS.glsl") and "ArtCNN_C4F32_DS.glsl" or "ArtCNN_C4F32.glsl"
local chains = {
    ["480p"] = chain({"Anime4K_Clamp_Highlights.glsl","Anime4K_Restore_CNN_Soft_VL.glsl","Anime4K_Upscale_Denoise_CNN_x2_VL.glsl","Anime4K_AutoDownscalePre_x2.glsl","Anime4K_AutoDownscalePre_x4.glsl","Anime4K_Restore_CNN_Soft_M.glsl","CfL_Prediction.glsl"}),
    ["720p"] = chain({"Anime4K_Clamp_Highlights.glsl","Anime4K_Restore_CNN_VL.glsl",art_hq,"Anime4K_Darken_HQ.glsl","CfL_Prediction.glsl"}),
    ["1080p"] = chain({"Anime4K_Clamp_Highlights.glsl",art_hq,"Anime4K_Thin_HQ.glsl","CfL_Prediction.glsl"}),
    ["lite"] = chain({"ArtCNN_C4F16.glsl","CfL_Prediction.glsl"})
}

local atmo_s = exists("master_atmosphere_v7.glsl") and "~~/shaders/master_atmosphere_v7.glsl" or ""
local st = {
    res = opts.auto_start and opts.default_res_mode or "off",
    tier = "720p",
    atmo = opts.auto_start and opts.atmosphere_enabled or false,
    s3d = opts.auto_start and opts.spatial_3d_enabled or false,
    lvl = opts.spatial_3d_level,
    night = opts.auto_start and opts.night_audio_enabled or false,
    cas = opts.auto_start and opts.cas_enabled or false,
    col = opts.auto_start and opts.color_enabled or false,
    grain = opts.auto_start and opts.grain_enabled or false,
    master = opts.auto_start
}

local sp = {
    [1] = { n = "Light",    f = "extrastereo=m=1.25:c=0,aecho=0.8:0.85:12:0.10" },
    [2] = { n = "Balanced", f = "extrastereo=m=1.45:c=0,aecho=0.8:0.88:18:0.18" },
    [3] = { n = "Wide",     f = "extrastereo=m=1.70:c=0,aecho=0.8:0.90:26:0.25" }
}

local function det()
    local h = mp.get_property_number("video-params/h", 0)
    local fps = mp.get_property_number("container-fps", 24)
    if h == 0 then h = mp.get_property_number("height", 720) end
    if h >= 1440 or (h >= 1080 and fps > 48) then return "lite" end
    if h > 0 and h <= 576 then return "480p"
    elseif h > 576 and h <= 800 then return "720p"
    else return "1080p" end
end

local function reb(sil)
    if st.res == "off" then st.tier = "off" elseif st.res == "auto" then st.tier = det() else st.tier = st.res end
    local l = {}
    if st.tier ~= "off" and chains[st.tier] ~= "" then table.insert(l, chains[st.tier]) end
    if st.atmo and atmo_s ~= "" then table.insert(l, atmo_s) end
    mp.set_property("glsl-shaders", table.concat(l, ":"))
    if not sil then mp.osd_message("4K Upscale: " .. (st.tier == "off" and "OFF" or (st.tier .. " ON")), 2.5) end
end

local function aud()
    local af = {}
    if st.s3d then table.insert(af, "lavfi=[" .. (sp[st.lvl] or sp[2]).f .. "]") end
    if st.night then table.insert(af, "lavfi=[acompressor=threshold=-20dB:ratio=4:attack=20:release=250:makeup=2]") end
    mp.commandv("af", "set", #af > 0 and table.concat(af, ",") or "")
end

local function stat()
    return string.format("4K:%s(%s) | Atmo:%s | 3D:%s | Night:%s | CAS:%s | Color:%s",
        st.tier == "off" and "OFF" or "ON", st.tier,
        st.atmo and "ON" or "OFF",
        st.s3d and (sp[st.lvl] or sp[2]).n or "OFF",
        st.night and "ON" or "OFF",
        st.cas and "ON" or "OFF",
        st.col and "ON" or "OFF")
end

local function perf_osd()
    local fps = mp.get_property_number("estimated-vf-fps", 0)
    local drop = mp.get_property_number("frame-drop-count", 0)
    local w = mp.get_property_number("video-params/w", 0)
    local h = mp.get_property_number("video-params/h", 0)
    mp.osd_message(string.format("RTX 4050 Telemetry | %dx%d -> 4K [%s] | %.1f FPS | Dropped: %d", w, h, st.tier, fps, drop), 3.5)
end

local function set_r(m) if m == "off" or st.res == m then st.res = "off"; st.master = false else st.res = m end reb(false) end
local function t_atmo() st.atmo = not st.atmo; if not st.atmo then st.master = false end reb(true); mp.osd_message("Atmosphere v7: " .. (st.atmo and "ON" or "OFF"), 2.5) end
local function t_3d() st.s3d = not st.s3d; if not st.s3d then st.master = false end aud(); mp.osd_message("3D Audio: " .. (st.s3d and "ON" or "OFF"), 2.5) end
local function c_3d() st.lvl = (st.lvl % 3) + 1; st.s3d = true; aud(); mp.osd_message("3D Level: " .. sp[st.lvl].n, 2.5) end
local function t_night() st.night = not st.night; if not st.night then st.master = false end aud(); mp.osd_message("Night Audio: " .. (st.night and "ON" or "OFF"), 2.5) end
local function t_cas() st.cas = not st.cas; if not st.cas then st.master = false end mp.commandv("vf", "set", st.cas and ("cas=" .. opts.cas_strength) or ""); mp.osd_message("CAS: " .. (st.cas and "ON" or "OFF"), 2.5) end
local function t_col() st.col = not st.col; if not st.col then st.master = false end mp.set_property("contrast", st.col and opts.contrast_boost or 0); mp.set_property("saturation", st.col and opts.saturation_boost or 0); mp.set_property("gamma", st.col and opts.gamma_boost or 0); mp.osd_message("Color: " .. (st.col and "ON" or "OFF"), 2.5) end
local function t_grn() st.grain = not st.grain; mp.set_property_number("deband-grain", st.grain and opts.grain_amount or 0); mp.osd_message("Film Grain: " .. (st.grain and "ON" or "OFF"), 2.5) end

local function t_all()
    st.master = not st.master; st.res = st.master and "auto" or "off"
    st.atmo = st.master; reb(true); st.night = st.master; st.s3d = st.master; aud()
    st.cas = st.master; mp.commandv("vf", "set", st.master and ("cas=" .. opts.cas_strength) or "")
    st.col = st.master; mp.set_property("contrast", st.master and opts.contrast_boost or 0); mp.set_property("saturation", st.master and opts.saturation_boost or 0); mp.set_property("gamma", st.master and opts.gamma_boost or 0)
    mp.osd_message("MASTER: " .. (st.master and "ON" or "OFF") .. " | " .. stat(), 3.0)
end

local function capture_comparison()
    local was_paused = mp.get_property_bool("pause")
    mp.set_property_bool("pause", true)
    mp.osd_message("Capturing AFTER (RTX Pro)...", 1.0)
    mp.commandv("screenshot", "video")
    mp.add_timeout(0.25, function()
        local s_sh, s_vf = mp.get_property("glsl-shaders"), mp.get_property("vf")
        local s_c, s_s, s_g = mp.get_property("contrast"), mp.get_property("saturation"), mp.get_property("gamma")
        mp.set_property("glsl-shaders", ""); mp.commandv("vf", "set", "")
        mp.set_property("contrast", 0); mp.set_property("saturation", 0); mp.set_property("gamma", 0)
        mp.add_timeout(0.20, function()
            mp.commandv("screenshot", "video")
            mp.set_property("glsl-shaders", s_sh); mp.commandv("vf", "set", s_vf)
            mp.set_property("contrast", s_c); mp.set_property("saturation", s_s); mp.set_property("gamma", s_g)
            mp.set_property_bool("pause", was_paused)
            mp.osd_message("Saved AFTER & BEFORE screenshots!", 3.0)
        end)
    end)
end

local function ab() mp.command("ab-loop"); local a, b = mp.get_property("ab-loop-a"), mp.get_property("ab-loop-b"); mp.osd_message(a == "no" and "A-B Loop: OFF" or (b == "no" and "Point A Set" or "A-B Loop: ON"), 2.0) end
local function bnd(k, n, f) if k and k ~= "" and k ~= "none" and k ~= "no" then mp.add_key_binding(k, n, f) end end

mp.observe_property("video-params/h", "number", function(_, v) if v and v > 0 and st.res == "auto" then reb(true) end end)
mp.register_event("file-loaded", function()
    reb(true); aud()
    if st.cas then mp.commandv("vf", "set", "cas=" .. opts.cas_strength) end
    if st.col then mp.set_property("contrast", opts.contrast_boost); mp.set_property("saturation", opts.saturation_boost); mp.set_property("gamma", opts.gamma_boost) end
    mp.set_property_number("deband-grain", st.grain and opts.grain_amount or 0)
    mp.osd_message("RTX 4050 STUDIO v1.3 ON | " .. stat(), 3.0)
end)

bnd(opts.key_master_all, "rtx-all", t_all); bnd(opts.key_res_auto, "rtx-auto", function() set_r("auto") end); bnd(opts.key_res_auto_alt, "rtx-auto2", function() set_r("auto") end)
bnd(opts.key_res_480, "rtx-480", function() set_r("480p") end); bnd(opts.key_res_720, "rtx-720", function() set_r("720p") end); bnd(opts.key_res_1080, "rtx-1080", function() set_r("1080p") end)
bnd(opts.key_res_lite, "rtx-lite", function() set_r("lite") end); bnd(opts.key_res_off, "rtx-off", function() set_r("off") end); bnd(opts.key_atmo, "rtx-atmo", t_atmo)
bnd(opts.key_compare, "rtx-cmp", capture_comparison); bnd(opts.key_perf, "rtx-perf", perf_osd); bnd(opts.key_3d_audio, "rtx-3d", t_3d); bnd(opts.key_3d_level, "rtx-3dl", c_3d)
bnd(opts.key_night_audio, "rtx-ngt", t_night); bnd(opts.key_cas, "rtx-cas", t_cas); bnd(opts.key_color, "rtx-col", t_col)
bnd(opts.key_grain, "rtx-grn", t_grn); bnd(opts.key_ab_loop, "rtx-ab", ab); bnd(opts.key_status, "rtx-st", function() mp.osd_message(stat(), 3.5) end)
bnd(opts.key_next_ep, "rtx-nxt", function() mp.command("playlist-next") end); bnd(opts.key_prev_ep, "rtx-prv", function() mp.command("playlist-prev") end); bnd(opts.key_ontop, "rtx-top", function() mp.command("cycle ontop") end)
