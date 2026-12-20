import Flutter
import UIKit
import fraud_sdk_flutter

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Sign3 SDK init, as per the fraud_sdk_flutter integration guide.
    if #available(iOS 15.0, *) {
      let fraudSdkFlutterPlugin = FraudSdkFlutterPlugin()
      OptionsBuilder.build(
        clientId: "<SIGN3_CLIENT_ID>",
        secret: "<SIGN3_CLIENT_SECRET>",
        env: OptionsBuilder.ENV_DEV,
        sslPinning: false,
        baseUrl: "https://intelligence-internal.sign3.in/"
      )
      fraudSdkFlutterPlugin.initAsync()
    }

    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
