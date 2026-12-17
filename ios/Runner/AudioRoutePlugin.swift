import AVFoundation
import Flutter

/// Reports the active audio output via AVAudioSession.currentRoute.
/// Read-only: never scans for or pairs Bluetooth devices.
final class AudioRoutePlugin: NSObject, FlutterPlugin {
    private let channel: FlutterMethodChannel

    private init(channel: FlutterMethodChannel) {
        self.channel = channel
    }

    static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(
            name: "earythm/audio_route",
            binaryMessenger: registrar.messenger()
        )
        let instance = AudioRoutePlugin(channel: channel)
        registrar.addMethodCallDelegate(instance, channel: channel)
    }

    func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "getActiveOutput":
            result(describeActiveOutput())
        case "startWatching":
            NotificationCenter.default.addObserver(
                self,
                selector: #selector(routeChanged),
                name: AVAudioSession.routeChangeNotification,
                object: nil
            )
            result(nil)
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    @objc private func routeChanged(_ note: Notification) {
        guard let payload = describeActiveOutput() else { return }
        channel.invokeMethod("routeChanged", arguments: payload)
    }

    private func describeActiveOutput() -> [String: Any]? {
        let session = AVAudioSession.sharedInstance()
        try? session.setActive(true)
        guard let output = session.currentRoute.outputs.first else { return nil }

        let (category, connection): (String, String)
        switch output.portType {
        case .bluetoothA2DP, .bluetoothHFP, .bluetoothLE:
            category = "bluetoothEarbuds"
            connection = "bluetooth"
        case .headphones, .headsetMic:
            category = "wiredHeadphones"
            connection = "wired"
        case .usbHeadset:
            category = "usbHeadphones"
            connection = "usb"
        case .builtInSpeaker:
            category = "phoneSpeaker"
            connection = "speaker"
        default:
            category = "unknown"
            connection = "unknown"
        }

        return [
            "name": output.portName.isEmpty ? "Audio output" : output.portName,
            "category": category,
            "connection": connection,
            "sampleRate": Int(session.sampleRate),
        ]
    }
}
