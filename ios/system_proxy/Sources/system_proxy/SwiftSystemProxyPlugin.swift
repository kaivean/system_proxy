import CFNetwork
import Flutter
import Foundation

public class SystemProxyPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "system_proxy", binaryMessenger: registrar.messenger())
    let instance = SystemProxyPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard call.method == "getProxySettings" else {
      result(FlutterMethodNotImplemented)
      return
    }

    let settings = CFNetworkCopySystemProxySettings()?.takeRetainedValue()
    result(settings.map { $0 as NSDictionary } ?? NSDictionary())
  }
}
