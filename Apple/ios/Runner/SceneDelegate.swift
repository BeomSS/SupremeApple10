import Flutter
import UIKit

class SceneDelegate: FlutterSceneDelegate {
  override func sceneDidBecomeActive(_ scene: UIScene) {
    super.sceneDidBecomeActive(scene)
    if let gameVC = window?.rootViewController as? GameFlutterViewController {
      gameVC.refreshSystemGestureDeferral()
    } else {
      window?.rootViewController?.setNeedsUpdateOfScreenEdgesDeferringSystemGestures()
    }
  }
}
