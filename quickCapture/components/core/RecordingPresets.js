.pragma library

/**
 * RecordingPresets.js (fork)
 * Bundles of video settings picked from the compact toolbar or the Recording tab.
 * Picking a preset writes its values into the regular recording settings, so the
 * recorder itself knows nothing about presets. User edits live in the
 * "recordingPresets" setting ({ id: { key: value } }) on top of these defaults.
 */

const ids = ["light", "standard", "max"];

const defaults = {
    light: {
        recordingResolution: "1280x720",
        recordingFramerate: "30",
        recordingCodec: "h264",
        recordingBitrateMode: "cbr",
        recordingBitrate: 4,
        recordingQuality: "high"
    },
    standard: {
        recordingResolution: "1920x1080",
        recordingFramerate: "60",
        recordingCodec: "h264",
        recordingBitrateMode: "auto",
        recordingBitrate: 20,
        recordingQuality: "high"
    },
    max: {
        recordingResolution: "0x0",
        recordingFramerate: "60",
        recordingCodec: "hevc_10bit",
        recordingBitrateMode: "auto",
        recordingBitrate: 50,
        recordingQuality: "ultra"
    }
};

const keys = Object.keys(defaults.standard);

function all(userPresets) {
    const user = (userPresets && typeof userPresets === "object") ? userPresets : {};
    const result = {};
    for (const id of ids)
        result[id] = Object.assign({}, defaults[id], user[id] || {});
    return result;
}

function get(userPresets, id) {
    return all(userPresets)[id] || null;
}

// Value as stored in settings, falling back to the default bundle's notion of it
function norm(key, value) {
    if (key === "recordingFramerate")
        return String(value);
    if (key === "recordingBitrate")
        return parseInt(value, 10) || 0;
    return value;
}

function matches(preset, current) {
    if (!preset || !current)
        return false;
    for (const key of keys) {
        if (key === "recordingBitrate" && preset.recordingBitrateMode !== "cbr")
            continue;
        if (key === "recordingQuality" && preset.recordingBitrateMode === "cbr")
            continue;
        if (norm(key, preset[key]) !== norm(key, current(key)))
            return false;
    }
    return true;
}

// current: function(key) -> value currently in settings. Returns the id or "" (custom).
function activeId(userPresets, current) {
    const list = all(userPresets);
    for (const id of ids) {
        if (matches(list[id], current))
            return id;
    }
    return "";
}

function snapshot(current) {
    const result = {};
    for (const key of keys)
        result[key] = norm(key, current(key));
    return result;
}

function summary(preset) {
    if (!preset)
        return "";
    const res = preset.recordingResolution === "0x0" ? "orig" : (String(preset.recordingResolution).split("x")[1] || "") + "p";
    const codec = String(preset.recordingCodec).toUpperCase().replace("_10BIT", " 10-bit").replace("_HDR", " HDR");
    const q = preset.recordingBitrateMode === "cbr" ? preset.recordingBitrate + " Mbps" : String(preset.recordingQuality).replace("_", " ");
    return res + " · " + preset.recordingFramerate + " fps · " + codec + " · " + q;
}
