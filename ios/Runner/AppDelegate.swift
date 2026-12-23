import Flutter
import UIKit
import flutter_intelligence_sign3

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Sign3 SDK init, as per the fraud_sdk_flutter integration guide.
    if #available(iOS 15.0, *) {
      let flutterIntelligenceSign3Plugin = FlutterIntelligenceSign3Plugin()
      OptionsBuilder.build(
        clientId: "<SIGN3_CLIENT_ID>",
        secret: "<SIGN3_CLIENT_SECRET>",
        env: OptionsBuilder.ENV_DEV,
        sslPinning: false,
        baseUrl: "<BASE_URL>"
      )
      flutterIntelligenceSign3Plugin.initAsync()
    }

    // Plugins are registered in SceneDelegate: with the UIScene lifecycle the
    // app delegate has no window, so there is no Flutter view controller here.
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}

// iOS 27 terminates apps that have not adopted the UIScene lifecycle, and
// Flutter 3.32 has no FlutterSceneDelegate, so the app supplies its own.
// Info.plist (UIApplicationSceneManifest) points the window scene here.
class SceneDelegate: UIResponder, UIWindowSceneDelegate {
  var window: UIWindow?

  func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    guard let controller = window?.rootViewController as? FlutterViewController else { return }
    GeneratedPluginRegistrant.register(with: controller)
  }
}
