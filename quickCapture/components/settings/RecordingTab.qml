import QtQuick
import qs.Common
import qs.DCommon.Widgets
import qs.Modals.FileBrowser
import qs.Modules.Settings.Widgets
import "../core" as Core
import "../core/Defaults.js" as Defaults
import "../core/RecordingPresets.js" as RecordingPresets

Column {
    id: root

    property QtObject config: null
    property var settings: null
    property var daemon: null

    width: parent ? parent.width : 0
    spacing: Theme.spacingM

    property string recordingDirectory: Core.CapturePaths.defaultRecordingDirectory
    property string recordingBackend: Defaults.values.recordingBackend
    property string recordingScreenTarget: Defaults.values.recordingScreenTarget
    property string recordingFormat: Defaults.values.recordingFormat
    property string recordingGifFramerate: String(Defaults.values.recordingGifFramerate)
    property string recordingFramerate: String(Defaults.values.recordingFramerate)
    property string recordingQuality: Defaults.values.recordingQuality
    property string recordingCodec: Defaults.values.recordingCodec
    property string recordingBitrateMode: Defaults.values.recordingBitrateMode
    property int recordingBitrate: Defaults.values.recordingBitrate
    property string recordingFramerateMode: Defaults.values.recordingFramerateMode
    property string recordingResolution: Defaults.values.recordingResolution
    property string recordingTune: Defaults.values.recordingTune
    property string recordingColorRange: Defaults.values.recordingColorRange
    property string audioBitrate: String(Defaults.values.audioBitrate)
    // Filled from `gpu-screen-recorder --info`; empty = probe failed, offer everything
    property var gpuCodecs: []
    property var recordingPresets: null
    readonly property var presetList: RecordingPresets.all(recordingPresets)
    readonly property string activePreset: {
        void recordingResolution; void recordingFramerate; void recordingCodec; void recordingBitrateMode; void recordingBitrate; void recordingQuality;
        return RecordingPresets.activeId(recordingPresets, key => root[key]);
    }

    function applyPreset(id) {
        const preset = RecordingPresets.get(recordingPresets, id);
        if (!preset)
            return;
        for (const key of RecordingPresets.keys) {
            root[key] = key === "recordingBitrate" ? (parseInt(preset[key], 10) || Defaults.values.recordingBitrate) : (key === "recordingFramerate" ? String(preset[key]) : preset[key]);
            save(key, preset[key]);
        }
    }

    function savePreset(id) {
        const user = Object.assign({}, (recordingPresets && typeof recordingPresets === "object") ? recordingPresets : {});
        user[id] = RecordingPresets.snapshot(key => root[key]);
        recordingPresets = user;
        save("recordingPresets", user);
    }

    function resetPresets() {
        recordingPresets = null;
        save("recordingPresets", null);
    }
    property bool recordCursor: Defaults.values.recordCursor
    property bool recordingSkipConfirm: Defaults.values.recordingSkipConfirm

    property bool recordSystemAudio: Defaults.values.recordSystemAudio
    property string systemAudioDevice: Defaults.values.systemAudioDevice
    property bool recordMic: Defaults.values.recordMic
    property string micDevice: Defaults.values.micDevice
    property string audioCodec: Defaults.values.audioCodec
    property string recordingStatusLocation: Defaults.values.recordingStatusLocation
    property bool showPillBorder: Defaults.values.showPillBorder
    property bool dimUnfocusedRecordingPill: Defaults.values.dimUnfocusedRecordingPill
    property bool showRecordingDot: Defaults.values.showRecordingDot
    property bool blinkRecordDot: Defaults.values.blinkRecordDot
    property bool showRecordingTimer: Defaults.values.showRecordingTimer
    property bool showRecordingControls: Defaults.values.showRecordingControls
    property bool showRegionBorder: Defaults.values.showRegionBorder

    readonly property bool gpuBackend: recordingBackend !== "wf-recorder"
    readonly property var allCodecOptions: [
        { label: I18n.trFor("quickCapture", "Auto"), value: "auto" },
        { label: "H.264", value: "h264" },
        { label: "HEVC (H.265)", value: "hevc" },
        { label: "HEVC 10-bit", value: "hevc_10bit" },
        { label: "HEVC HDR", value: "hevc_hdr" },
        { label: "AV1", value: "av1" },
        { label: "AV1 10-bit", value: "av1_10bit" },
        { label: "AV1 HDR", value: "av1_hdr" },
        { label: "VP8", value: "vp8" },
        { label: "VP9", value: "vp9" }
    ]
    readonly property var codecOptions: allCodecOptions.filter(o => o.value === "auto" || o.value === root.recordingCodec || root.gpuCodecs.length === 0 || root.gpuCodecs.indexOf(o.value) >= 0)
    readonly property bool codecAdjusted: (recordingFormat === "webm" && !/^(auto|av1|vp8|vp9)/.test(recordingCodec)) || (recordingFormat === "flv" && recordingCodec !== "auto" && recordingCodec !== "h264") || (recordingFormat === "mov" && /^(av1|vp8|vp9)/.test(recordingCodec))
    readonly property var fallbackInputs: [
        {
            label: I18n.trFor("quickCapture", "Default Microphone"),
            value: "default_input"
        }
    ]
    readonly property var fallbackOutputs: [
        {
            label: I18n.trFor("quickCapture", "Default Output"),
            value: "default_output"
        }
    ]
    readonly property var screenTargetOptions: root.config ? root.config.screenOptions([
        {
            label: I18n.trFor("quickCapture", "Primary Screen"),
            value: "screen"
        },
        {
            label: I18n.trFor("quickCapture", "Focused Screen"),
            value: "focused"
        }
    ]) : [
        {
            label: I18n.trFor("quickCapture", "Primary Screen"),
            value: "screen"
        },
        {
            label: I18n.trFor("quickCapture", "Focused Screen"),
            value: "focused"
        }
    ]
    readonly property var outputDeviceOptions: (root.daemon && root.daemon.audioOutputsList) ? root.daemon.audioOutputsList : root.fallbackOutputs
    readonly property var inputDeviceOptions: (root.daemon && root.daemon.audioInputsList) ? root.daemon.audioInputsList : root.fallbackInputs

    function cleanPath(url) {
        let path = url.toString();
        if (path.startsWith("file://"))
            path = path.substring(7);
        if (path.length > 1 && path.endsWith("/"))
            path = path.substring(0, path.length - 1);
        return path;
    }

    function loadValue() {
        if (!settings)
            return;
        recordingDirectory = settings.loadValue("recordingDirectory", Core.CapturePaths.defaultRecordingDirectory);
        recordingBackend = settings.loadValue("recordingBackend", Defaults.values.recordingBackend);
        recordingScreenTarget = settings.loadValue("recordingScreenTarget", Defaults.values.recordingScreenTarget);
        recordingFormat = settings.loadValue("recordingFormat", Defaults.values.recordingFormat);
        recordingGifFramerate = String(settings.loadValue("recordingGifFramerate", Defaults.values.recordingGifFramerate));
        recordingFramerate = String(settings.loadValue("recordingFramerate", Defaults.values.recordingFramerate));
        recordingQuality = settings.loadValue("recordingQuality", Defaults.values.recordingQuality);
        recordingCodec = settings.loadValue("recordingCodec", Defaults.values.recordingCodec);
        recordingBitrateMode = settings.loadValue("recordingBitrateMode", Defaults.values.recordingBitrateMode);
        recordingBitrate = parseInt(settings.loadValue("recordingBitrate", Defaults.values.recordingBitrate), 10) || Defaults.values.recordingBitrate;
        recordingFramerateMode = settings.loadValue("recordingFramerateMode", Defaults.values.recordingFramerateMode);
        recordingResolution = settings.loadValue("recordingResolution", Defaults.values.recordingResolution);
        recordingTune = settings.loadValue("recordingTune", Defaults.values.recordingTune);
        recordingColorRange = settings.loadValue("recordingColorRange", Defaults.values.recordingColorRange);
        audioBitrate = String(settings.loadValue("audioBitrate", Defaults.values.audioBitrate));
        recordingPresets = settings.loadValue("recordingPresets", null);
        recordCursor = settings.loadValue("recordCursor", Defaults.values.recordCursor);
        recordingSkipConfirm = settings.loadValue("recordingSkipConfirm", Defaults.values.recordingSkipConfirm);

        recordSystemAudio = settings.loadValue("recordSystemAudio", Defaults.values.recordSystemAudio);
        systemAudioDevice = settings.loadValue("systemAudioDevice", Defaults.values.systemAudioDevice);
        recordMic = settings.loadValue("recordMic", Defaults.values.recordMic);
        micDevice = settings.loadValue("micDevice", Defaults.values.micDevice);
        audioCodec = settings.loadValue("audioCodec", Defaults.values.audioCodec);
        recordingStatusLocation = settings.loadValue("recordingStatusLocation", Defaults.values.recordingStatusLocation);
        showPillBorder = settings.loadValue("showPillBorder", Defaults.values.showPillBorder);
        dimUnfocusedRecordingPill = settings.loadValue("dimUnfocusedRecordingPill", Defaults.values.dimUnfocusedRecordingPill);
        showRecordingDot = settings.loadValue("showRecordingDot", Defaults.values.showRecordingDot);
        blinkRecordDot = settings.loadValue("blinkRecordDot", Defaults.values.blinkRecordDot);
        showRecordingTimer = settings.loadValue("showRecordingTimer", Defaults.values.showRecordingTimer);
        showRecordingControls = settings.loadValue("showRecordingControls", Defaults.values.showRecordingControls);
        showRegionBorder = settings.loadValue("showRegionBorder", Defaults.values.showRegionBorder);
    }

    function save(key, val) {
        if (settings)
            settings.saveValue(key, val);
    }

    onSettingsChanged: loadValue()
    Component.onCompleted: {
        loadValue();
        if (daemon)
            daemon.refreshAudioDevices();
        Proc.runCommand("quickCapture.listGpuCodecs", ["sh", "-c", "{ gpu-screen-recorder --info 2>/dev/null || flatpak run --command=gpu-screen-recorder com.dec05eba.gpu_screen_recorder --info 2>/dev/null; } | awk '/^section=/{s=$0; next} s==\"section=video_codecs\"{print}'"], (stdout, exitCode) => {
            root.gpuCodecs = (stdout || "").split("\n").map(s => s.trim()).filter(s => s !== "");
        }, 0);
    }

    Column {
        width: parent.width
        spacing: 0

        SettingsSectionLabel {
            width: parent.width
            text: I18n.trFor("quickCapture", "General")
        }

        SettingsGroup {
            width: parent.width
            slotColor: SettingsMetrics.controlColor

            SettingsTextFieldRow {
                id: recordingDirectoryField
                text: I18n.trFor("quickCapture", "Recording Folder")
                placeholderText: Core.CapturePaths.defaultRecordingDirectory
                value: root.recordingDirectory
                modified: root.recordingDirectory !== Core.CapturePaths.defaultRecordingDirectory
                onResetRequested: {
                    root.recordingDirectory = Core.CapturePaths.defaultRecordingDirectory;
                    recordingDirectoryField.value = Core.CapturePaths.defaultRecordingDirectory;
                    root.save("recordingDirectory", Core.CapturePaths.defaultRecordingDirectory);
                }
                onValueEdited: val => {
                    root.recordingDirectory = val;
                    root.save("recordingDirectory", val);
                }
                actions: DActionButton {
                    iconName: "folder_open"
                    tooltipText: I18n.trFor("quickCapture", "Browse")
                    onClicked: recordingDirBrowser.open()
                }
            }

            SettingsDropdownRow {
                text: I18n.trFor("quickCapture", "Recording Backend")
                description: I18n.trFor("quickCapture", "Auto prefers GPU and falls back to %1 (no pause support).").arg("wf-recorder")
                options: [
                    I18n.trFor("quickCapture", "Auto"),
                    "GPU Screen Recorder (NVENC / VA-API)",
                    "GPU Screen Recorder (Flatpak)",
                    "wf-recorder (CPU libx264 - no pause)"
                ]
                optionValues: ["auto", "gpu-screen-recorder", "gpu-screen-recorder-flatpak", "wf-recorder"]
                currentValue: root.recordingBackend
                modified: root.recordingBackend !== Defaults.values.recordingBackend
                resetByKeys: false
                onResetRequested: {
                    root.recordingBackend = Defaults.values.recordingBackend;
                    root.save("recordingBackend", Defaults.values.recordingBackend);
                }
                onValueChanged: val => {
                    root.recordingBackend = val;
                    root.save("recordingBackend", val);
                }
            }

            SettingsDropdownRow {
                text: I18n.trFor("quickCapture", "Fullscreen Target")
                description: I18n.trFor("quickCapture", "Choose which monitor to capture during full screen recording.")
                options: root.screenTargetOptions.map(o => o.label)
                optionValues: root.screenTargetOptions.map(o => o.value)
                currentValue: root.recordingScreenTarget
                modified: root.recordingScreenTarget !== Defaults.values.recordingScreenTarget
                resetByKeys: false
                onResetRequested: {
                    root.recordingScreenTarget = Defaults.values.recordingScreenTarget;
                    root.save("recordingScreenTarget", Defaults.values.recordingScreenTarget);
                }
                onValueChanged: val => {
                    root.recordingScreenTarget = val;
                    root.save("recordingScreenTarget", val);
                }
            }

            SettingsToggleRow {
                text: I18n.trFor("quickCapture", "Include Cursor")
                checked: root.recordCursor
                modified: root.recordCursor !== Defaults.values.recordCursor
                resetByKeys: false
                onResetRequested: {
                    root.recordCursor = Defaults.values.recordCursor;
                    root.save("recordCursor", Defaults.values.recordCursor);
                }
                onToggled: isChecked => {
                    root.recordCursor = isChecked;
                    root.save("recordCursor", isChecked);
                }
            }

            SettingsToggleRow {
                text: I18n.trFor("quickCapture", "Skip confirmation")
                checked: root.recordingSkipConfirm
                modified: root.recordingSkipConfirm !== Defaults.values.recordingSkipConfirm
                resetByKeys: false
                onResetRequested: {
                    root.recordingSkipConfirm = Defaults.values.recordingSkipConfirm;
                    root.save("recordingSkipConfirm", Defaults.values.recordingSkipConfirm);
                }
                onToggled: isChecked => {
                    root.recordingSkipConfirm = isChecked;
                    root.save("recordingSkipConfirm", isChecked);
                }
            }
        }
    }

    Column {
        width: parent.width
        spacing: 0

        SettingsSectionLabel {
            width: parent.width
            text: I18n.trFor("quickCapture", "Video")
        }

        SettingsGroup {
            width: parent.width
            slotColor: SettingsMetrics.controlColor

            SettingsButtonGroupRow {
                visible: root.gpuBackend
                text: I18n.trFor("quickCapture", "Preset")
                description: root.activePreset !== "" ? RecordingPresets.summary(root.presetList[root.activePreset]) : I18n.trFor("quickCapture", "Custom — the settings below match no preset.")
                model: [I18n.trFor("quickCapture", "Light"), I18n.trFor("quickCapture", "Standard"), I18n.trFor("quickCapture", "Max")]
                values: ["light", "standard", "max"]
                value: root.activePreset
                modified: false
                resetByKeys: false
                onValueSelected: val => root.applyPreset(val)
            }

            SettingsButtonGroupRow {
                visible: root.gpuBackend
                text: I18n.trFor("quickCapture", "Save Current Settings to Preset")
                description: I18n.trFor("quickCapture", "Overwrites the preset with size, framerate, codec and quality set below. The same presets are on the Print toolbar.")
                model: [I18n.trFor("quickCapture", "Light"), I18n.trFor("quickCapture", "Standard"), I18n.trFor("quickCapture", "Max")]
                values: ["light", "standard", "max"]
                value: ""
                modified: root.recordingPresets !== null && root.recordingPresets !== undefined
                resetByKeys: false
                onResetRequested: root.resetPresets()
                onValueSelected: val => root.savePreset(val)
            }

            SettingsDropdownRow {
                text: I18n.trFor("quickCapture", "Container Format")
                options: ["MP4", "MKV", "MOV", "WebM", "FLV", "GIF"]
                optionValues: ["mp4", "mkv", "mov", "webm", "flv", "gif"]
                currentValue: root.recordingFormat
                modified: root.recordingFormat !== Defaults.values.recordingFormat
                resetByKeys: false
                onResetRequested: {
                    root.recordingFormat = Defaults.values.recordingFormat;
                    root.save("recordingFormat", Defaults.values.recordingFormat);
                }
                onValueChanged: val => {
                    root.recordingFormat = val;
                    root.save("recordingFormat", val);
                }
            }

            SettingsDropdownRow {
                visible: root.recordingFormat === "gif"
                text: I18n.trFor("quickCapture", "GIF Framerate")
                options: ["10 FPS", "15 FPS", "24 FPS", "30 FPS"]
                optionValues: ["10", "15", "24", "30"]
                currentValue: root.recordingGifFramerate
                modified: root.recordingGifFramerate !== String(Defaults.values.recordingGifFramerate)
                resetByKeys: false
                onResetRequested: {
                    root.recordingGifFramerate = String(Defaults.values.recordingGifFramerate);
                    root.save("recordingGifFramerate", Defaults.values.recordingGifFramerate);
                }
                onValueChanged: val => {
                    root.recordingGifFramerate = val;
                    root.save("recordingGifFramerate", val);
                }
            }

            SettingsDropdownRow {
                text: I18n.trFor("quickCapture", "Framerate")
                description: I18n.trFor("quickCapture", "For variable frame rate this is the maximum.")
                options: ["24 FPS", "30 FPS", "60 FPS", "90 FPS", "120 FPS", "144 FPS", "165 FPS", "240 FPS", "360 FPS"]
                optionValues: ["24", "30", "60", "90", "120", "144", "165", "240", "360"]
                currentValue: root.recordingFramerate
                modified: root.recordingFramerate !== String(Defaults.values.recordingFramerate)
                resetByKeys: false
                onResetRequested: {
                    root.recordingFramerate = String(Defaults.values.recordingFramerate);
                    root.save("recordingFramerate", Defaults.values.recordingFramerate);
                }
                onValueChanged: val => {
                    root.recordingFramerate = val;
                    root.save("recordingFramerate", val);
                }
            }

            SettingsButtonGroupRow {
                visible: root.gpuBackend
                text: I18n.trFor("quickCapture", "Frame Rate Mode")
                description: I18n.trFor("quickCapture", "Constant frame rate is easier for video editors; variable skips frames when nothing changes.")
                model: [I18n.trFor("quickCapture", "Variable"), I18n.trFor("quickCapture", "Constant")]
                values: ["vfr", "cfr"]
                value: root.recordingFramerateMode
                modified: root.recordingFramerateMode !== Defaults.values.recordingFramerateMode
                resetByKeys: false
                onResetRequested: {
                    root.recordingFramerateMode = Defaults.values.recordingFramerateMode;
                    root.save("recordingFramerateMode", Defaults.values.recordingFramerateMode);
                }
                onValueSelected: val => {
                    root.recordingFramerateMode = val;
                    root.save("recordingFramerateMode", val);
                }
            }

            SettingsDropdownRow {
                visible: root.gpuBackend
                text: I18n.trFor("quickCapture", "Resolution Limit")
                description: I18n.trFor("quickCapture", "Downscales on the GPU, keeping the aspect ratio.")
                options: [I18n.trFor("quickCapture", "Original"), "2160p", "1440p", "1080p", "720p", "480p"]
                optionValues: ["0x0", "3840x2160", "2560x1440", "1920x1080", "1280x720", "854x480"]
                currentValue: root.recordingResolution
                modified: root.recordingResolution !== Defaults.values.recordingResolution
                resetByKeys: false
                onResetRequested: {
                    root.recordingResolution = Defaults.values.recordingResolution;
                    root.save("recordingResolution", Defaults.values.recordingResolution);
                }
                onValueChanged: val => {
                    root.recordingResolution = val;
                    root.save("recordingResolution", val);
                }
            }

            SettingsDropdownRow {
                visible: root.gpuBackend
                text: I18n.trFor("quickCapture", "Bitrate Mode")
                description: I18n.trFor("quickCapture", "Constant quality keeps detail in motion; bitrate modes keep the file size predictable.")
                options: [I18n.trFor("quickCapture", "Constant Quality"), I18n.trFor("quickCapture", "Variable Bitrate"), I18n.trFor("quickCapture", "Constant Bitrate")]
                optionValues: ["auto", "vbr", "cbr"]
                currentValue: root.recordingBitrateMode
                modified: root.recordingBitrateMode !== Defaults.values.recordingBitrateMode
                resetByKeys: false
                onResetRequested: {
                    root.recordingBitrateMode = Defaults.values.recordingBitrateMode;
                    root.save("recordingBitrateMode", Defaults.values.recordingBitrateMode);
                }
                onValueChanged: val => {
                    root.recordingBitrateMode = val;
                    root.save("recordingBitrateMode", val);
                }
            }

            SettingsDropdownRow {
                visible: !root.gpuBackend || root.recordingBitrateMode !== "cbr"
                text: I18n.trFor("quickCapture", "Quality")
                options: [I18n.trFor("quickCapture", "Ultra"), I18n.trFor("quickCapture", "Very High"), I18n.trFor("quickCapture", "High"), I18n.trFor("quickCapture", "Medium")]
                optionValues: ["ultra", "very_high", "high", "medium"]
                currentValue: root.recordingQuality
                modified: root.recordingQuality !== Defaults.values.recordingQuality
                resetByKeys: false
                onResetRequested: {
                    root.recordingQuality = Defaults.values.recordingQuality;
                    root.save("recordingQuality", Defaults.values.recordingQuality);
                }
                onValueChanged: val => {
                    root.recordingQuality = val;
                    root.save("recordingQuality", val);
                }
            }

            SettingsSliderRow {
                visible: root.gpuBackend && root.recordingBitrateMode === "cbr"
                text: I18n.trFor("quickCapture", "Video Bitrate")
                value: root.recordingBitrate
                minimum: 2
                maximum: 150
                step: 1
                unit: " Mbps"
                modified: root.recordingBitrate !== Defaults.values.recordingBitrate
                resetByKeys: false
                onResetRequested: {
                    root.recordingBitrate = Defaults.values.recordingBitrate;
                    root.save("recordingBitrate", Defaults.values.recordingBitrate);
                }
                onSliderDragFinished: finalValue => {
                    root.recordingBitrate = finalValue;
                    root.save("recordingBitrate", finalValue);
                }
            }

            SettingsDropdownRow {
                visible: root.gpuBackend && root.recordingFormat !== "gif"
                text: I18n.trFor("quickCapture", "Video Codec")
                description: I18n.trFor("quickCapture", "Only codecs your GPU can encode are listed. 10-bit reduces banding; HDR needs HDR enabled on the monitor.")
                options: root.codecOptions.map(o => o.label)
                optionValues: root.codecOptions.map(o => o.value)
                currentValue: root.recordingCodec
                modified: root.recordingCodec !== Defaults.values.recordingCodec
                resetByKeys: false
                onResetRequested: {
                    root.recordingCodec = Defaults.values.recordingCodec;
                    root.save("recordingCodec", Defaults.values.recordingCodec);
                }
                onValueChanged: val => {
                    root.recordingCodec = val;
                    root.save("recordingCodec", val);
                }
            }

            SettingsNoteRow {
                visible: root.gpuBackend && root.codecAdjusted
                noteIconName: "info"
                tint: Theme.primary
                tintBackground: Theme.withAlpha(Theme.primary, 0.08)
                text: root.recordingFormat === "webm" ? I18n.trFor("quickCapture", "WebM holds only AV1, VP8 or VP9: AV1 will be used.") : root.recordingFormat === "mov" ? I18n.trFor("quickCapture", "MOV does not hold AV1 or VP8/VP9: HEVC will be used.") : I18n.trFor("quickCapture", "FLV holds only H.264: H.264 will be used.")
            }

            SettingsButtonGroupRow {
                visible: root.gpuBackend
                text: I18n.trFor("quickCapture", "Encoder Tune")
                description: I18n.trFor("quickCapture", "Quality spends more GPU time per frame (NVIDIA only).")
                model: [I18n.trFor("quickCapture", "Performance"), I18n.trFor("quickCapture", "Quality")]
                values: ["performance", "quality"]
                value: root.recordingTune
                modified: root.recordingTune !== Defaults.values.recordingTune
                resetByKeys: false
                onResetRequested: {
                    root.recordingTune = Defaults.values.recordingTune;
                    root.save("recordingTune", Defaults.values.recordingTune);
                }
                onValueSelected: val => {
                    root.recordingTune = val;
                    root.save("recordingTune", val);
                }
            }

            SettingsButtonGroupRow {
                visible: root.gpuBackend
                text: I18n.trFor("quickCapture", "Color Range")
                description: I18n.trFor("quickCapture", "Full range may look wrong in some players and websites.")
                model: [I18n.trFor("quickCapture", "Limited"), I18n.trFor("quickCapture", "Full")]
                values: ["limited", "full"]
                value: root.recordingColorRange
                modified: root.recordingColorRange !== Defaults.values.recordingColorRange
                resetByKeys: false
                onResetRequested: {
                    root.recordingColorRange = Defaults.values.recordingColorRange;
                    root.save("recordingColorRange", Defaults.values.recordingColorRange);
                }
                onValueSelected: val => {
                    root.recordingColorRange = val;
                    root.save("recordingColorRange", val);
                }
            }
        }
    }

    Column {
        width: parent.width
        spacing: 0

        SettingsSectionLabel {
            width: parent.width
            text: I18n.trFor("quickCapture", "Audio")
        }

        SettingsGroup {
            width: parent.width
            slotColor: SettingsMetrics.controlColor

            SettingsNoteRow {
                visible: !root.gpuBackend
                noteIconName: "info"
                tint: Theme.primary
                tintBackground: Theme.withAlpha(Theme.primary, 0.08)
                text: I18n.trFor("quickCapture", "Audio recording is disabled when using the %1 backend.").arg("wf-recorder (CPU)")
            }

            SettingsToggleRow {
                visible: root.gpuBackend
                text: I18n.trFor("quickCapture", "Record System Audio")
                checked: root.recordSystemAudio
                modified: root.recordSystemAudio !== Defaults.values.recordSystemAudio
                resetByKeys: false
                onResetRequested: {
                    root.recordSystemAudio = Defaults.values.recordSystemAudio;
                    root.save("recordSystemAudio", Defaults.values.recordSystemAudio);
                }
                onToggled: isChecked => {
                    root.recordSystemAudio = isChecked;
                    root.save("recordSystemAudio", isChecked);
                }
            }

            SettingsDropdownRow {
                visible: root.gpuBackend && root.recordSystemAudio
                text: I18n.trFor("quickCapture", "System Audio Device")
                options: root.outputDeviceOptions.map(o => o.label)
                optionValues: root.outputDeviceOptions.map(o => o.value)
                currentValue: root.systemAudioDevice
                modified: root.systemAudioDevice !== Defaults.values.systemAudioDevice
                resetByKeys: false
                onResetRequested: {
                    root.systemAudioDevice = Defaults.values.systemAudioDevice;
                    root.save("systemAudioDevice", Defaults.values.systemAudioDevice);
                }
                onValueChanged: val => {
                    root.systemAudioDevice = val;
                    root.save("systemAudioDevice", val);
                }
            }

            SettingsToggleRow {
                visible: root.gpuBackend
                text: I18n.trFor("quickCapture", "Record Microphone")
                checked: root.recordMic
                modified: root.recordMic !== Defaults.values.recordMic
                resetByKeys: false
                onResetRequested: {
                    root.recordMic = Defaults.values.recordMic;
                    root.save("recordMic", Defaults.values.recordMic);
                }
                onToggled: isChecked => {
                    root.recordMic = isChecked;
                    root.save("recordMic", isChecked);
                }
            }

            SettingsDropdownRow {
                visible: root.gpuBackend && root.recordMic
                text: I18n.trFor("quickCapture", "Microphone Device")
                options: root.inputDeviceOptions.map(o => o.label)
                optionValues: root.inputDeviceOptions.map(o => o.value)
                currentValue: root.micDevice
                modified: root.micDevice !== Defaults.values.micDevice
                resetByKeys: false
                onResetRequested: {
                    root.micDevice = Defaults.values.micDevice;
                    root.save("micDevice", Defaults.values.micDevice);
                }
                onValueChanged: val => {
                    root.micDevice = val;
                    root.save("micDevice", val);
                }
            }

            SettingsButtonGroupRow {
                visible: root.gpuBackend
                text: I18n.trFor("quickCapture", "Audio Codec")
                model: ["Opus", "AAC", "FLAC"]
                values: ["opus", "aac", "flac"]
                value: root.audioCodec
                modified: root.audioCodec !== Defaults.values.audioCodec
                resetByKeys: false
                onResetRequested: {
                    root.audioCodec = Defaults.values.audioCodec;
                    root.save("audioCodec", Defaults.values.audioCodec);
                }
                onValueSelected: val => {
                    root.audioCodec = val;
                    root.save("audioCodec", val);
                }
            }

            SettingsDropdownRow {
                visible: root.gpuBackend && (root.recordSystemAudio || root.recordMic)
                text: I18n.trFor("quickCapture", "Audio Bitrate")
                options: [I18n.trFor("quickCapture", "Auto"), "96 kbps", "128 kbps", "160 kbps", "192 kbps", "256 kbps", "320 kbps"]
                optionValues: ["0", "96", "128", "160", "192", "256", "320"]
                currentValue: root.audioBitrate
                modified: root.audioBitrate !== String(Defaults.values.audioBitrate)
                resetByKeys: false
                onResetRequested: {
                    root.audioBitrate = String(Defaults.values.audioBitrate);
                    root.save("audioBitrate", Defaults.values.audioBitrate);
                }
                onValueChanged: val => {
                    root.audioBitrate = val;
                    root.save("audioBitrate", val);
                }
            }
        }
    }

    Column {
        width: parent.width
        spacing: 0

        SettingsSectionLabel {
            width: parent.width
            text: I18n.trFor("quickCapture", "Recording Interface")
        }

        SettingsGroup {
            width: parent.width
            slotColor: SettingsMetrics.controlColor

            Item {
                width: parent.width
                height: interfacePreview.implicitHeight + Theme.spacingS * 2

                RecordingInterfacePreview {
                    id: interfacePreview
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.leftMargin: Theme.spacingS
                    anchors.rightMargin: Theme.spacingS
                    recordingStatusLocation: root.recordingStatusLocation
                    showPillBorder: root.showPillBorder
                    dimUnfocusedRecordingPill: root.dimUnfocusedRecordingPill
                    showRecordingDot: root.showRecordingDot
                    blinkRecordDot: root.blinkRecordDot
                    showRecordingTimer: root.showRecordingTimer
                    showRecordingControls: root.showRecordingControls
                    showRegionBorder: root.showRegionBorder
                }
            }

            SettingsDropdownRow {
                text: I18n.trFor("quickCapture", "Recording Status Location")
                description: I18n.trFor("quickCapture", "Where recording status and controls appear. Auto prefers DankBar.")
                options: [
                    I18n.trFor("quickCapture", "Auto"),
                    I18n.trFor("quickCapture", "DankBar"),
                    I18n.trFor("quickCapture", "Floating Pill"),
                    I18n.trFor("quickCapture", "Both")
                ]
                optionValues: ["auto", "bar", "floating", "both"]
                currentValue: root.recordingStatusLocation
                modified: root.recordingStatusLocation !== Defaults.values.recordingStatusLocation
                resetByKeys: false
                onResetRequested: {
                    root.recordingStatusLocation = Defaults.values.recordingStatusLocation;
                    root.save("recordingStatusLocation", Defaults.values.recordingStatusLocation);
                }
                onValueChanged: val => {
                    root.recordingStatusLocation = val;
                    root.save("recordingStatusLocation", val);
                }
            }

            SettingsToggleRow {
                visible: root.recordingStatusLocation !== "bar"
                text: I18n.trFor("quickCapture", "Show Pill Border")
                checked: root.showPillBorder
                modified: root.showPillBorder !== Defaults.values.showPillBorder
                resetByKeys: false
                onResetRequested: {
                    root.showPillBorder = Defaults.values.showPillBorder;
                    root.save("showPillBorder", Defaults.values.showPillBorder);
                }
                onToggled: isChecked => {
                    root.showPillBorder = isChecked;
                    root.save("showPillBorder", isChecked);
                }
            }

            SettingsToggleRow {
                visible: root.recordingStatusLocation !== "bar"
                text: I18n.trFor("quickCapture", "Dim Pill When Unhovered")
                description: I18n.trFor("quickCapture", "Fade the floating pill when not hovered.")
                checked: root.dimUnfocusedRecordingPill
                modified: root.dimUnfocusedRecordingPill !== Defaults.values.dimUnfocusedRecordingPill
                resetByKeys: false
                onResetRequested: {
                    root.dimUnfocusedRecordingPill = Defaults.values.dimUnfocusedRecordingPill;
                    root.save("dimUnfocusedRecordingPill", Defaults.values.dimUnfocusedRecordingPill);
                }
                onToggled: isChecked => {
                    root.dimUnfocusedRecordingPill = isChecked;
                    root.save("dimUnfocusedRecordingPill", isChecked);
                }
            }

            SettingsToggleRow {
                text: I18n.trFor("quickCapture", "Show Recording Dot")
                checked: root.showRecordingDot
                modified: root.showRecordingDot !== Defaults.values.showRecordingDot
                resetByKeys: false
                onResetRequested: {
                    root.showRecordingDot = Defaults.values.showRecordingDot;
                    root.save("showRecordingDot", Defaults.values.showRecordingDot);
                }
                onToggled: isChecked => {
                    root.showRecordingDot = isChecked;
                    root.save("showRecordingDot", isChecked);
                }
            }

            SettingsToggleRow {
                visible: root.showRecordingDot
                text: I18n.trFor("quickCapture", "Blink Recording Dot")
                checked: root.blinkRecordDot
                modified: root.blinkRecordDot !== Defaults.values.blinkRecordDot
                resetByKeys: false
                onResetRequested: {
                    root.blinkRecordDot = Defaults.values.blinkRecordDot;
                    root.save("blinkRecordDot", Defaults.values.blinkRecordDot);
                }
                onToggled: isChecked => {
                    root.blinkRecordDot = isChecked;
                    root.save("blinkRecordDot", isChecked);
                }
            }

            SettingsToggleRow {
                text: I18n.trFor("quickCapture", "Show Recording Timer")
                checked: root.showRecordingTimer
                modified: root.showRecordingTimer !== Defaults.values.showRecordingTimer
                resetByKeys: false
                onResetRequested: {
                    root.showRecordingTimer = Defaults.values.showRecordingTimer;
                    root.save("showRecordingTimer", Defaults.values.showRecordingTimer);
                }
                onToggled: isChecked => {
                    root.showRecordingTimer = isChecked;
                    root.save("showRecordingTimer", isChecked);
                }
            }

            SettingsToggleRow {
                text: I18n.trFor("quickCapture", "Show Recording Controls")
                checked: root.showRecordingControls
                modified: root.showRecordingControls !== Defaults.values.showRecordingControls
                resetByKeys: false
                onResetRequested: {
                    root.showRecordingControls = Defaults.values.showRecordingControls;
                    root.save("showRecordingControls", Defaults.values.showRecordingControls);
                }
                onToggled: isChecked => {
                    root.showRecordingControls = isChecked;
                    root.save("showRecordingControls", isChecked);
                }
            }

            SettingsToggleRow {
                text: I18n.trFor("quickCapture", "Show Region Border")
                checked: root.showRegionBorder
                modified: root.showRegionBorder !== Defaults.values.showRegionBorder
                resetByKeys: false
                onResetRequested: {
                    root.showRegionBorder = Defaults.values.showRegionBorder;
                    root.save("showRegionBorder", Defaults.values.showRegionBorder);
                }
                onToggled: isChecked => {
                    root.showRegionBorder = isChecked;
                    root.save("showRegionBorder", isChecked);
                }
            }
        }
    }

    FileBrowserSurfaceModal {
        id: recordingDirBrowser
        browserTitle: I18n.trFor("quickCapture", "Recording Folder")
        browserType: "folder_picker"
        folderMode: true
        saveMode: false
        fileExtensions: []
        revealPath: root.recordingDirectory
        onAccepted: paths => {
            if (paths && paths.length > 0) {
                const cleaned = root.cleanPath(paths[0]);
                root.recordingDirectory = cleaned;
                recordingDirectoryField.value = cleaned;
                root.save("recordingDirectory", cleaned);
            }
        }
    }
}
