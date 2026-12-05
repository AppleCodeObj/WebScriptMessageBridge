import WebKit
import LocationPermissionFlow
import ProtocolTokenGenerator
import DeviceProfileEncoder

public final class WebScriptMessageBridge: NSObject, WKScriptMessageHandler {
    public static let messageHandlerName = "a"
    private weak var webView: WKWebView?
    public init(webView: WKWebView) { self.webView = webView; super.init() }

    public func receive(_ message: WKScriptMessage) {
        guard let webView else { return }
        guard let body = message.body as? [String: Any] else { return }
        let identifierFields = body.filter { $0.key.hasSuffix("ud") }
        let payloadFields = body.filter { $0.key.hasSuffix("ta") }
        guard let requestIdentifier = identifierFields.first?.value as? String,
              let payload = payloadFields.first?.value as? [String: Any] else { return }
        if message.name == "a" { dispatchNativeAction(data: payload, uuid: requestIdentifier, webView: webView) }
    }

    public func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        receive(message)
    }

    private func dispatchNativeAction(data: [String: Any], uuid: String, webView: WKWebView) {
        let callback = data.first(where: { $0.key.hasSuffix("cb") })?.value as? String ?? ""
        let action = data.first(where: { $0.key.hasSuffix("sk") }).map { "\($0.value)" } ?? ""
        if action == "1" { sendLocation(uuid: uuid, callback: callback, webView: webView) }
    }

    private func sendLocation(uuid: String, callback: String, webView: WKWebView) {
        LocationPermissionCoordinator.shared.requestPermissionLocation { latitude, longitude, authorized in
            if !authorized {
                self.publishPermissionState(webView: webView)
                return
            }
            let roundedLatitude = Double(String(format: "%.6f", latitude)) ?? 0
            let roundedLongitude = Double(String(format: "%.6f", longitude)) ?? 0
            var locationPayload: [String: Any] = [:]
            locationPayload[ProtocolTokenGenerator.generateProtocolToken() + "lt"] = String(roundedLatitude)
            locationPayload[ProtocolTokenGenerator.generateProtocolToken() + "ln"] = String(roundedLongitude)
            locationPayload[ProtocolTokenGenerator.generateProtocolToken() + "lo"] = authorized ? 1 : 0
            locationPayload[ProtocolTokenGenerator.generateProtocolToken() + "ud"] = uuid
            let script = String(format: "window.%@('%@',%@)", ProtocolTokenGenerator.generateCallbackNamespace(), callback, DeviceProfileEncoder.encodeJSON(locationPayload) ?? "")
            webView.evaluateJavaScript(script) { _, error in if error == nil { self.publishPermissionState(webView: webView) } }
        }
    }

    public func publishPermissionState(webView: WKWebView) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            var permissionPayload: [String: Any] = [:]
            permissionPayload[ProtocolTokenGenerator.generateProtocolToken() + "lo"] = LocationPermissionCoordinator.shared.currentPermissionState()
            let script = String(format: "window.%@('%@pr',%@)", ProtocolTokenGenerator.generateCallbackNamespace(), ProtocolTokenGenerator.generateProtocolToken(), DeviceProfileEncoder.encodeJSON(permissionPayload) ?? "")
            webView.evaluateJavaScript(script)
        }
    }
}
