import Flutter
import UIKit
import background_downloader

class SceneDelegate: FlutterSceneDelegate {
  // The engine goes with the scene, and nobody answers on its channel any more: background_downloader
  // would wait for an answer to everything it tells. Without a channel it keeps that for the next one.
  override func sceneDidDisconnect(_ scene: UIScene) {
    super.sceneDidDisconnect(scene)
    BDPlugin.backgroundChannel = nil
  }
}
