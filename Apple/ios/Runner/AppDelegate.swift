import AppTrackingTransparency
import Flutter
import GameKit
import UIKit

/// Custom FlutterViewController that defers top/bottom/side iOS system edge gestures
/// (Control Center, Notification Center, Home Indicator) so the first edge swipe
/// bounces the bar and goes to the game instead of exiting.
///
/// NOTE: Do NOT add `@objc(GameFlutterViewController)` without module prefix,
/// because Main.storyboard references `Runner.GameFlutterViewController`.
class GameFlutterViewController: FlutterViewController {
  override var preferredScreenEdgesDeferringSystemGestures: UIRectEdge {
    // Yield edge-gesture deferral while a full-screen modal (AdMob Interstitial
    // or Game Center sheet) is presented so top-corner close buttons stay responsive.
    return presentedViewController == nil ? .all : []
  }

  override var prefersHomeIndicatorAutoHidden: Bool {
    return false
  }

  override var prefersStatusBarHidden: Bool {
    return true
  }

  override var childForScreenEdgesDeferringSystemGestures: UIViewController? {
    return nil
  }

  override var childForHomeIndicatorAutoHidden: UIViewController? {
    return nil
  }

  override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
    refreshSystemGestureDeferral()
  }

  override func viewDidLayoutSubviews() {
    super.viewDidLayoutSubviews()
    if presentedViewController == nil {
      refreshSystemGestureDeferral()
    }
  }

  override func viewWillTransition(
    to size: CGSize,
    with coordinator: UIViewControllerTransitionCoordinator
  ) {
    super.viewWillTransition(to: size, with: coordinator)
    coordinator.animate(alongsideTransition: nil) { [weak self] _ in
      guard let self = self, self.presentedViewController == nil else { return }
      self.refreshSystemGestureDeferral()
    }
  }

  func refreshSystemGestureDeferral() {
    setNeedsUpdateOfScreenEdgesDeferringSystemGestures()
    setNeedsUpdateOfHomeIndicatorAutoHidden()
    setNeedsStatusBarAppearanceUpdate()
  }
}

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var gameCenterBridge: GameCenterBridge?
  private var attChannel: FlutterMethodChannel?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let messenger = engineBridge.applicationRegistrar.messenger()
    self.gameCenterBridge = GameCenterBridge(messenger: messenger)

    let att = FlutterMethodChannel(
      name: "com.applegame.ten/att",
      binaryMessenger: messenger
    )
    att.setMethodCallHandler { call, result in
      if call.method == "requestTrackingAuthorization" {
        if #available(iOS 14, *) {
          ATTrackingManager.requestTrackingAuthorization { status in
            DispatchQueue.main.async {
              result(Int(status.rawValue))
            }
          }
        } else {
          result(3) // authorized
        }
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
    self.attChannel = att
  }
}

/// Native GameKit bridge for iOS Game Center auth & leaderboards.
private final class GameCenterBridge: NSObject, GKGameCenterControllerDelegate {
  private let channel: FlutterMethodChannel
  private var pendingAuthViewController: UIViewController?
  private var lastErrorMessage: String?
  private var authHandlerInstalled = false

  init(messenger: FlutterBinaryMessenger) {
    self.channel = FlutterMethodChannel(
      name: "com.applegame.ten/game_center",
      binaryMessenger: messenger
    )
    super.init()
    self.channel.setMethodCallHandler(handle)

    NotificationCenter.default.addObserver(
      self,
      selector: #selector(onAuthChangedNotification),
      name: .GKPlayerAuthenticationDidChangeNotificationName,
      object: nil
    )
  }

  deinit {
    NotificationCenter.default.removeObserver(self)
  }

  @objc private func onAuthChangedNotification() {
    DispatchQueue.main.async { [weak self] in
      guard let self = self else { return }
      if GKLocalPlayer.local.isAuthenticated {
        self.pendingAuthViewController = nil
        self.lastErrorMessage = nil
      }
      self.channel.invokeMethod("onAuthChanged", arguments: self.currentStatus())
    }
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getStatus":
      result(currentStatus())
    case "authenticate":
      let args = call.arguments as? [String: Any]
      let interactive = args?["interactive"] as? Bool ?? false
      authenticate(interactive: interactive, result: result)
    case "submitScore":
      guard let args = call.arguments as? [String: Any],
            let leaderboardId = args["leaderboardId"] as? String,
            let score = args["score"] as? Int else {
        result(FlutterError(code: "INVALID_ARGS", message: "Missing leaderboardId or score", details: nil))
        return
      }
      submitScore(leaderboardId: leaderboardId, score: score, result: result)
    case "showLeaderboard":
      let args = call.arguments as? [String: Any]
      let leaderboardId = args?["leaderboardId"] as? String
      showLeaderboard(leaderboardId: leaderboardId, result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func isGameCenterEntitlementMissingOnDevDevice() -> Bool {
    guard let url = Bundle.main.url(forResource: "embedded", withExtension: "mobileprovision"),
          let data = try? Data(contentsOf: url),
          let text = String(data: data, encoding: .isoLatin1) else {
      return false
    }
    return !text.contains("com.apple.developer.game-center")
  }

  private func currentStatus() -> [String: Any] {
    if isGameCenterEntitlementMissingOnDevDevice() {
      return [
        "supported": true,
        "authenticated": false,
        "displayName": NSNull(),
        "entitlementMissing": true,
        "error": "Game Center capability is missing in provisioning profile.",
      ]
    }
    let localPlayer = GKLocalPlayer.local
    return [
      "supported": true,
      "authenticated": localPlayer.isAuthenticated,
      "displayName": localPlayer.isAuthenticated ? localPlayer.displayName : NSNull(),
      "entitlementMissing": false,
      "error": lastErrorMessage ?? NSNull(),
    ]
  }

  private func authenticate(interactive: Bool, result: @escaping FlutterResult) {
    if isGameCenterEntitlementMissingOnDevDevice() {
      result(currentStatus())
      return
    }
    let localPlayer = GKLocalPlayer.local
    if localPlayer.isAuthenticated {
      lastErrorMessage = nil
      result(currentStatus())
      return
    }

    // If GameKit already gave us a sign-in UI earlier, present it now when interactive!
    if interactive, let pendingVC = pendingAuthViewController, let presenter = topViewController() {
      pendingAuthViewController = nil
      DispatchQueue.main.async { [weak self] in
        presenter.present(pendingVC, animated: true) {
          guard let self = self else { return }
          result(self.currentStatus())
        }
      }
      return
    }

    var completed = false
    let finishOnce: ([String: Any]) -> Void = { payload in
      DispatchQueue.main.async {
        guard !completed else { return }
        completed = true
        result(payload)
      }
    }

    // Safety timeout so Flutter never hangs if iOS declines to invoke handler
    DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) { [weak self] in
      guard let self = self else { return }
      finishOnce(self.currentStatus())
    }

    // Re-trigger authentication handler cleanly
    authHandlerInstalled = true
    localPlayer.authenticateHandler = { [weak self] viewController, error in
      guard let self = self else { return }
      if let vc = viewController {
        self.lastErrorMessage = nil
        if interactive, let presenter = self.topViewController() {
          DispatchQueue.main.async {
            presenter.present(vc, animated: true) {
              finishOnce(self.currentStatus())
            }
          }
        } else {
          self.pendingAuthViewController = vc
          finishOnce(self.currentStatus())
        }
        return
      }

      if let error = error {
        self.lastErrorMessage = error.localizedDescription
      } else {
        self.lastErrorMessage = nil
      }

      let status = self.currentStatus()
      DispatchQueue.main.async {
        self.channel.invokeMethod("onAuthChanged", arguments: status)
      }
      finishOnce(status)
    }

    // If handler was already installed previously and user explicitly tapped Sign In,
    // prompt iOS Game Center view if available so user isn't stuck on a no-op.
    if interactive && authHandlerInstalled && localPlayer.isAuthenticated {
      finishOnce(currentStatus())
    }
  }

  private func submitScore(leaderboardId: String, score: Int, result: @escaping FlutterResult) {
    if isGameCenterEntitlementMissingOnDevDevice() {
      result(false)
      return
    }
    let localPlayer = GKLocalPlayer.local
    guard localPlayer.isAuthenticated else {
      result(false)
      return
    }

    GKLeaderboard.submitScore(
      score,
      context: 0,
      player: localPlayer,
      leaderboardIDs: [leaderboardId]
    ) { error in
      DispatchQueue.main.async {
        result(error == nil)
      }
    }
  }

  private func showLeaderboard(leaderboardId: String?, result: @escaping FlutterResult) {
    if isGameCenterEntitlementMissingOnDevDevice() {
      result(false)
      return
    }
    let localPlayer = GKLocalPlayer.local
    guard localPlayer.isAuthenticated else {
      authenticate(interactive: true) { _ in
        result(false)
      }
      return
    }

    DispatchQueue.main.async { [weak self] in
      guard let self = self, let presenter = self.topViewController() else {
        result(false)
        return
      }
      let gcVC: GKGameCenterViewController
      if let id = leaderboardId, !id.isEmpty {
        gcVC = GKGameCenterViewController(
          leaderboardID: id,
          playerScope: .global,
          timeScope: .allTime
        )
      } else {
        gcVC = GKGameCenterViewController(state: .leaderboards)
      }
      gcVC.gameCenterDelegate = self
      presenter.present(gcVC, animated: true) {
        result(true)
      }
    }
  }

  func gameCenterViewControllerDidFinish(_ gameCenterViewController: GKGameCenterViewController) {
    gameCenterViewController.dismiss(animated: true)
  }

  private func topViewController() -> UIViewController? {
    let scenes = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .filter { $0.activationState == .foregroundActive }
    let window = scenes.first?.windows.first(where: { $0.isKeyWindow }) ?? scenes.first?.windows.first
    var vc = window?.rootViewController
    while let presented = vc?.presentedViewController {
      vc = presented
    }
    return vc
  }
}
