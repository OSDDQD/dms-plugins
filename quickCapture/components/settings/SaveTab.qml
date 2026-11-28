import QtQuick
import qs.Common
import qs.DCommon.Widgets
import qs.Modals.FileBrowser
import qs.Modules.Settings.Widgets
import "../core" as Core
import "../core/Defaults.js" as Defaults

Column {
    id: root

    property QtObject config: null
    property var settings: null

    width: parent ? parent.width : 0
    spacing: Theme.spacingM

    property string doneAction: Defaults.values.doneAction
    property string saveDirectory: Core.CapturePaths.defaultSaveDirectory
    property string saveFilenamePattern: Defaults.values.saveFilenamePattern
    property string outputFormat: Defaults.values.outputFormat
    property int jpegQuality: Defaults.values.jpegQuality
    property int webpQuality: Defaults.values.webpQuality
    property string postNotification: Defaults.values.postNotification
    property string uploadProvider: Defaults.values.uploadProvider
    property string upload0x0Url: Defaults.values.upload0x0Url
    property string upload0x0Token: Defaults.values.upload0x0Token
    property bool upload0x0Secret: Defaults.values.upload0x0Secret
    property string uploadRcloneRemote: Defaults.values.uploadRcloneRemote
    property string uploadRcloneRcSocket: Defaults.values.uploadRcloneRcSocket
    property string uploadLitterboxTime: Defaults.values.uploadLitterboxTime
    property string uploadCustomCommand: Defaults.values.uploadCustomCommand
    property string uploadProxy: Defaults.values.uploadProxy
    property bool uploadCopyUrl: Defaults.values.uploadCopyUrl
    property bool uploadKeepLocal: Defaults.values.uploadKeepLocal
    property bool uploadRecordings: Defaults.values.uploadRecordings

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
        doneAction = settings.loadValue("doneAction", Defaults.values.doneAction);
        saveDirectory = settings.loadValue("saveDirectory", Core.CapturePaths.defaultSaveDirectory);
        saveFilenamePattern = settings.loadValue("saveFilenamePattern", Defaults.values.saveFilenamePattern);
        outputFormat = settings.loadValue("outputFormat", Defaults.values.outputFormat);
        jpegQuality = settings.loadValue("jpegQuality", Defaults.values.jpegQuality);
        webpQuality = settings.loadValue("webpQuality", Defaults.values.webpQuality);
        postNotification = settings.loadValue("postNotification", Defaults.values.postNotification);
        uploadProvider = settings.loadValue("uploadProvider", Defaults.values.uploadProvider);
        upload0x0Url = settings.loadValue("upload0x0Url", Defaults.values.upload0x0Url);
        upload0x0Token = settings.loadValue("upload0x0Token", Defaults.values.upload0x0Token);
        upload0x0Secret = settings.loadValue("upload0x0Secret", Defaults.values.upload0x0Secret);
        uploadRcloneRemote = settings.loadValue("uploadRcloneRemote", Defaults.values.uploadRcloneRemote);
        uploadRcloneRcSocket = settings.loadValue("uploadRcloneRcSocket", Defaults.values.uploadRcloneRcSocket);
        uploadLitterboxTime = settings.loadValue("uploadLitterboxTime", Defaults.values.uploadLitterboxTime);
        uploadCustomCommand = settings.loadValue("uploadCustomCommand", Defaults.values.uploadCustomCommand);
        uploadProxy = settings.loadValue("uploadProxy", Defaults.values.uploadProxy);
        uploadCopyUrl = settings.loadValue("uploadCopyUrl", Defaults.values.uploadCopyUrl);
        uploadKeepLocal = settings.loadValue("uploadKeepLocal", Defaults.values.uploadKeepLocal);
        uploadRecordings = settings.loadValue("uploadRecordings", Defaults.values.uploadRecordings);
    }

    function save(key, val) {
        if (settings)
            settings.saveValue(key, val);
    }

    onSettingsChanged: loadValue()
    Component.onCompleted: loadValue()

    Column {
        width: parent.width
        spacing: 0

        SettingsSectionLabel {
            width: parent.width
            text: I18n.trFor("quickCapture", "Save")
        }

        SettingsGroup {
            width: parent.width
            slotColor: SettingsMetrics.controlColor

            SettingsButtonGroupRow {
                text: I18n.trFor("quickCapture", "Action on %1").arg("Enter")
                model: [
                    I18n.trFor("quickCapture", "Copy"),
                    I18n.trFor("quickCapture", "Save"),
                    I18n.trFor("quickCapture", "Copy & Save"),
                    I18n.trFor("quickCapture", "Upload")
                ]
                values: ["clipboard", "file", "both", "upload"]
                value: root.doneAction
                modified: root.doneAction !== Defaults.values.doneAction
                resetByKeys: false
                onResetRequested: {
                    root.doneAction = Defaults.values.doneAction;
                    root.save("doneAction", Defaults.values.doneAction);
                }
                onValueSelected: val => {
                    root.doneAction = val;
                    root.save("doneAction", val);
                }
            }

            SettingsTextFieldRow {
                id: saveDirectoryField
                text: I18n.trFor("quickCapture", "Screenshot Folder")
                placeholderText: Core.CapturePaths.defaultSaveDirectory
                value: root.saveDirectory
                modified: root.saveDirectory !== Core.CapturePaths.defaultSaveDirectory
                onResetRequested: {
                    root.saveDirectory = Core.CapturePaths.defaultSaveDirectory;
                    saveDirectoryField.value = Core.CapturePaths.defaultSaveDirectory;
                    root.save("saveDirectory", Core.CapturePaths.defaultSaveDirectory);
                }
                onValueEdited: val => {
                    root.saveDirectory = val;
                    root.save("saveDirectory", val);
                }
                actions: DActionButton {
                    iconName: "folder_open"
                    tooltipText: I18n.trFor("quickCapture", "Browse")
                    onClicked: saveDirBrowser.open()
                }
            }

            SettingsTextFieldRow {
                id: saveFilenamePatternField
                text: I18n.trFor("quickCapture", "Filename Pattern")
                placeholderText: Defaults.values.saveFilenamePattern
                value: root.saveFilenamePattern
                modified: root.saveFilenamePattern !== Defaults.values.saveFilenamePattern
                onResetRequested: {
                    root.saveFilenamePattern = Defaults.values.saveFilenamePattern;
                    saveFilenamePatternField.value = Defaults.values.saveFilenamePattern;
                    root.save("saveFilenamePattern", Defaults.values.saveFilenamePattern);
                }
                onValueEdited: val => {
                    root.saveFilenamePattern = val;
                    root.save("saveFilenamePattern", val);
                }
            }

            SettingsNoteRow {
                noteIconName: "info"
                tint: Theme.primary
                tintBackground: Theme.withAlpha(Theme.primary, 0.08)
                text: I18n.trFor("quickCapture", "Format tokens: %Y (Year), %y (2-digit year), %m (Month), %d (Day), %H (Hour), %M (Minute), %S (Second), {zzz} (Ms)")
            }

            SettingsDropdownRow {
                text: I18n.trFor("quickCapture", "Output Format")
                options: ["PNG", "JPEG", "WebP", "PDF", "PPM"]
                optionValues: ["png", "jpg", "webp", "pdf", "ppm"]
                currentValue: root.outputFormat
                modified: root.outputFormat !== Defaults.values.outputFormat
                resetByKeys: false
                onResetRequested: {
                    root.outputFormat = Defaults.values.outputFormat;
                    root.save("outputFormat", Defaults.values.outputFormat);
                }
                onValueChanged: val => {
                    root.outputFormat = val;
                    root.save("outputFormat", val);
                }
            }

            SettingsNoteRow {
                noteIconName: "info"
                tint: Theme.primary
                tintBackground: Theme.withAlpha(Theme.primary, 0.08)
                text: I18n.trFor("quickCapture", "Output format applies only to disk saves. Clipboard copies are always PNG.")
            }

            SettingsSliderRow {
                visible: root.outputFormat === "jpg"
                text: I18n.trFor("quickCapture", "JPEG Quality")
                value: root.jpegQuality
                minimum: 1
                maximum: 100
                step: 5
                unit: "%"
                modified: root.jpegQuality !== Defaults.values.jpegQuality
                resetByKeys: false
                onResetRequested: {
                    root.jpegQuality = Defaults.values.jpegQuality;
                    root.save("jpegQuality", Defaults.values.jpegQuality);
                }
                onSliderDragFinished: finalValue => {
                    root.jpegQuality = finalValue;
                    root.save("jpegQuality", finalValue);
                }
            }

            SettingsSliderRow {
                visible: root.outputFormat === "webp"
                text: I18n.trFor("quickCapture", "WebP Quality")
                value: root.webpQuality
                minimum: 1
                maximum: 100
                step: 5
                unit: "%"
                modified: root.webpQuality !== Defaults.values.webpQuality
                resetByKeys: false
                onResetRequested: {
                    root.webpQuality = Defaults.values.webpQuality;
                    root.save("webpQuality", Defaults.values.webpQuality);
                }
                onSliderDragFinished: finalValue => {
                    root.webpQuality = finalValue;
                    root.save("webpQuality", finalValue);
                }
            }
        }
    }

    Column {
        width: parent.width
        spacing: 0

        SettingsSectionLabel {
            width: parent.width
            text: I18n.trFor("quickCapture", "Upload")
        }

        SettingsGroup {
            width: parent.width
            slotColor: SettingsMetrics.controlColor

            SettingsDropdownRow {
                text: I18n.trFor("quickCapture", "Upload Provider")
                description: I18n.trFor("quickCapture", "Where Ctrl+U and the upload button send the image. The link is copied to the clipboard.")
                options: [
                    I18n.trFor("quickCapture", "0x0.st (or compatible)"),
                    "catbox.moe",
                    I18n.trFor("quickCapture", "litterbox (temporary)"),
                    I18n.trFor("quickCapture", "rclone (OneDrive, Google Drive, S3...)"),
                    I18n.trFor("quickCapture", "Custom command")
                ]
                optionValues: ["0x0", "catbox", "litterbox", "rclone", "custom"]
                currentValue: root.uploadProvider
                modified: root.uploadProvider !== Defaults.values.uploadProvider
                resetByKeys: false
                onResetRequested: {
                    root.uploadProvider = Defaults.values.uploadProvider;
                    root.save("uploadProvider", Defaults.values.uploadProvider);
                }
                onValueChanged: val => {
                    root.uploadProvider = val;
                    root.save("uploadProvider", val);
                }
            }

            SettingsTextFieldRow {
                visible: root.uploadProvider === "0x0"
                id: upload0x0UrlField
                text: I18n.trFor("quickCapture", "0x0 Instance")
                placeholderText: "https://0x0.st"
                value: root.upload0x0Url
                modified: root.upload0x0Url !== Defaults.values.upload0x0Url
                onResetRequested: {
                    root.upload0x0Url = Defaults.values.upload0x0Url;
                    upload0x0UrlField.value = Defaults.values.upload0x0Url;
                    root.save("upload0x0Url", Defaults.values.upload0x0Url);
                }
                onValueEdited: val => {
                    root.upload0x0Url = val;
                    root.save("upload0x0Url", val);
                }
            }

            SettingsNoteRow {
                visible: root.uploadProvider === "0x0"
                noteIconName: "info"
                tint: Theme.primary
                tintBackground: Theme.withAlpha(Theme.primary, 0.08)
                text: I18n.trFor("quickCapture", "Any The Null Pointer compatible host, e.g. https://0x0.st or https://x0.at. Files expire after days to months depending on size.")
            }

            SettingsTextFieldRow {
                visible: root.uploadProvider === "0x0"
                id: upload0x0TokenField
                text: I18n.trFor("quickCapture", "Upload Token (optional)")
                placeholderText: ""
                value: root.upload0x0Token
                modified: root.upload0x0Token !== Defaults.values.upload0x0Token
                onResetRequested: {
                    root.upload0x0Token = Defaults.values.upload0x0Token;
                    upload0x0TokenField.value = Defaults.values.upload0x0Token;
                    root.save("upload0x0Token", Defaults.values.upload0x0Token);
                }
                onValueEdited: val => {
                    root.upload0x0Token = val;
                    root.save("upload0x0Token", val);
                }
            }

            SettingsNoteRow {
                visible: root.uploadProvider === "0x0"
                noteIconName: "info"
                tint: Theme.primary
                tintBackground: Theme.withAlpha(Theme.primary, 0.08)
                text: I18n.trFor("quickCapture", "Sent as the X-Upload-Token header — for a private instance that only accepts uploads carrying it.")
            }

            SettingsToggleRow {
                visible: root.uploadProvider === "0x0"
                text: I18n.trFor("quickCapture", "Hard-to-Guess Links")
                description: I18n.trFor("quickCapture", "Adds a random secret to the link (/s/<secret>/<name>), so files cannot be found by trying short names.")
                checked: root.upload0x0Secret
                modified: root.upload0x0Secret !== Defaults.values.upload0x0Secret
                resetByKeys: false
                onResetRequested: {
                    root.upload0x0Secret = Defaults.values.upload0x0Secret;
                    root.save("upload0x0Secret", Defaults.values.upload0x0Secret);
                }
                onToggled: isChecked => {
                    root.upload0x0Secret = isChecked;
                    root.save("upload0x0Secret", isChecked);
                }
            }

            SettingsTextFieldRow {
                visible: root.uploadProvider === "rclone"
                id: uploadRcloneRemoteField
                text: I18n.trFor("quickCapture", "rclone Destination")
                placeholderText: "OneDrive:Pictures/Screenshots"
                value: root.uploadRcloneRemote
                modified: root.uploadRcloneRemote !== Defaults.values.uploadRcloneRemote
                onResetRequested: {
                    root.uploadRcloneRemote = Defaults.values.uploadRcloneRemote;
                    uploadRcloneRemoteField.value = Defaults.values.uploadRcloneRemote;
                    root.save("uploadRcloneRemote", Defaults.values.uploadRcloneRemote);
                }
                onValueEdited: val => {
                    root.uploadRcloneRemote = val;
                    root.save("uploadRcloneRemote", val);
                }
            }

            SettingsNoteRow {
                visible: root.uploadProvider === "rclone"
                noteIconName: "info"
                tint: Theme.primary
                tintBackground: Theme.withAlpha(Theme.primary, 0.08)
                text: I18n.trFor("quickCapture", "Remote and folder from `rclone config`. The public link comes from `rclone link` (view-only, anyone with the link).")
            }

            SettingsTextFieldRow {
                visible: root.uploadProvider === "rclone"
                id: uploadRcloneRcSocketField
                text: I18n.trFor("quickCapture", "rclone RC Socket (optional)")
                placeholderText: "/run/user/1000/rclone-onedrive.sock"
                value: root.uploadRcloneRcSocket
                modified: root.uploadRcloneRcSocket !== Defaults.values.uploadRcloneRcSocket
                onResetRequested: {
                    root.uploadRcloneRcSocket = Defaults.values.uploadRcloneRcSocket;
                    uploadRcloneRcSocketField.value = Defaults.values.uploadRcloneRcSocket;
                    root.save("uploadRcloneRcSocket", Defaults.values.uploadRcloneRcSocket);
                }
                onValueEdited: val => {
                    root.uploadRcloneRcSocket = val;
                    root.save("uploadRcloneRcSocket", val);
                }
            }

            SettingsNoteRow {
                visible: root.uploadProvider === "rclone"
                noteIconName: "info"
                tint: Theme.primary
                tintBackground: Theme.withAlpha(Theme.primary, 0.08)
                text: I18n.trFor("quickCapture", "Unix socket of a running rclone (e.g. your `rclone mount`) started with `--rc --rc-addr unix://<path> --rc-no-auth`. Reuses its warm connection: uploads take seconds instead of tens of seconds. Falls back to plain rclone if the socket is missing.")
            }

            SettingsButtonGroupRow {
                visible: root.uploadProvider === "litterbox"
                text: I18n.trFor("quickCapture", "Expires After")
                model: ["1h", "12h", "24h", "72h"]
                values: ["1h", "12h", "24h", "72h"]
                value: root.uploadLitterboxTime
                modified: root.uploadLitterboxTime !== Defaults.values.uploadLitterboxTime
                resetByKeys: false
                onResetRequested: {
                    root.uploadLitterboxTime = Defaults.values.uploadLitterboxTime;
                    root.save("uploadLitterboxTime", Defaults.values.uploadLitterboxTime);
                }
                onValueSelected: val => {
                    root.uploadLitterboxTime = val;
                    root.save("uploadLitterboxTime", val);
                }
            }

            SettingsTextFieldRow {
                visible: root.uploadProvider === "custom"
                id: uploadCustomCommandField
                text: I18n.trFor("quickCapture", "Upload Command")
                placeholderText: "curl -fsS -H 'authorization: TOKEN' -F file=@\"$1\" https://zipline.example/api/upload | jq -r '.files[0].url'"
                value: root.uploadCustomCommand
                modified: root.uploadCustomCommand !== Defaults.values.uploadCustomCommand
                onResetRequested: {
                    root.uploadCustomCommand = Defaults.values.uploadCustomCommand;
                    uploadCustomCommandField.value = Defaults.values.uploadCustomCommand;
                    root.save("uploadCustomCommand", Defaults.values.uploadCustomCommand);
                }
                onValueEdited: val => {
                    root.uploadCustomCommand = val;
                    root.save("uploadCustomCommand", val);
                }
            }

            SettingsNoteRow {
                visible: root.uploadProvider === "custom"
                noteIconName: "info"
                tint: Theme.primary
                tintBackground: Theme.withAlpha(Theme.primary, 0.08)
                text: I18n.trFor("quickCapture", "Runs with sh: $1 is the file, $2 its name. The last URL printed is used.")
            }

            SettingsTextFieldRow {
                visible: root.uploadProvider !== "rclone"
                id: uploadProxyField
                text: I18n.trFor("quickCapture", "Upload Proxy (optional)")
                placeholderText: "socks5h://127.0.0.1:1080"
                value: root.uploadProxy
                modified: root.uploadProxy !== Defaults.values.uploadProxy
                onResetRequested: {
                    root.uploadProxy = Defaults.values.uploadProxy;
                    uploadProxyField.value = Defaults.values.uploadProxy;
                    root.save("uploadProxy", Defaults.values.uploadProxy);
                }
                onValueEdited: val => {
                    root.uploadProxy = val;
                    root.save("uploadProxy", val);
                }
            }

            SettingsNoteRow {
                visible: root.uploadProvider !== "rclone"
                noteIconName: "info"
                tint: Theme.primary
                tintBackground: Theme.withAlpha(Theme.primary, 0.08)
                text: I18n.trFor("quickCapture", "Some hosts reject uploads from certain networks with 403. Route uploads through a proxy (curl syntax).")
            }

            SettingsToggleRow {
                text: I18n.trFor("quickCapture", "Copy Link to Clipboard")
                checked: root.uploadCopyUrl
                modified: root.uploadCopyUrl !== Defaults.values.uploadCopyUrl
                resetByKeys: false
                onResetRequested: {
                    root.uploadCopyUrl = Defaults.values.uploadCopyUrl;
                    root.save("uploadCopyUrl", Defaults.values.uploadCopyUrl);
                }
                onToggled: isChecked => {
                    root.uploadCopyUrl = isChecked;
                    root.save("uploadCopyUrl", isChecked);
                }
            }

            SettingsToggleRow {
                text: I18n.trFor("quickCapture", "Also Save to Screenshot Folder")
                description: I18n.trFor("quickCapture", "Keep a local copy of every uploaded screenshot.")
                checked: root.uploadKeepLocal
                modified: root.uploadKeepLocal !== Defaults.values.uploadKeepLocal
                resetByKeys: false
                onResetRequested: {
                    root.uploadKeepLocal = Defaults.values.uploadKeepLocal;
                    root.save("uploadKeepLocal", Defaults.values.uploadKeepLocal);
                }
                onToggled: isChecked => {
                    root.uploadKeepLocal = isChecked;
                    root.save("uploadKeepLocal", isChecked);
                }
            }

            SettingsToggleRow {
                text: I18n.trFor("quickCapture", "Upload Recordings Automatically")
                description: I18n.trFor("quickCapture", "Upload every finished screen recording and copy its link.")
                checked: root.uploadRecordings
                modified: root.uploadRecordings !== Defaults.values.uploadRecordings
                resetByKeys: false
                onResetRequested: {
                    root.uploadRecordings = Defaults.values.uploadRecordings;
                    root.save("uploadRecordings", Defaults.values.uploadRecordings);
                }
                onToggled: isChecked => {
                    root.uploadRecordings = isChecked;
                    root.save("uploadRecordings", isChecked);
                }
            }
        }
    }

    Column {
        width: parent.width
        spacing: 0

        SettingsSectionLabel {
            width: parent.width
            text: I18n.trFor("quickCapture", "Notifications")
        }

        SettingsGroup {
            width: parent.width
            slotColor: SettingsMetrics.controlColor

            SettingsDropdownRow {
                text: I18n.trFor("quickCapture", "Post-Capture Notification")
                description: I18n.trFor("quickCapture", "Choose notifications shown after copy or save.")
                options: [
                    I18n.trFor("quickCapture", "Notification"),
                    I18n.trFor("quickCapture", "Toast"),
                    I18n.trFor("quickCapture", "Both"),
                    I18n.trFor("quickCapture", "None")
                ]
                optionValues: ["notification", "toast", "both", "none"]
                currentValue: root.postNotification
                modified: root.postNotification !== Defaults.values.postNotification
                resetByKeys: false
                onResetRequested: {
                    root.postNotification = Defaults.values.postNotification;
                    root.save("postNotification", Defaults.values.postNotification);
                }
                onValueChanged: val => {
                    root.postNotification = val;
                    root.save("postNotification", val);
                }
            }
        }
    }

    FileBrowserSurfaceModal {
        id: saveDirBrowser
        browserTitle: I18n.trFor("quickCapture", "Screenshot Folder")
        browserType: "folder_picker"
        folderMode: true
        saveMode: false
        fileExtensions: []
        revealPath: root.saveDirectory
        onAccepted: paths => {
            if (paths && paths.length > 0) {
                const cleaned = root.cleanPath(paths[0]);
                root.saveDirectory = cleaned;
                saveDirectoryField.value = cleaned;
                root.save("saveDirectory", cleaned);
            }
        }
    }
}
