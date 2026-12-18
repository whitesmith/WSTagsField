//
//  SceneDelegate.swift
//  WSTagsFieldExample
//
//  Copyright © 2026 Whitesmith. All rights reserved.
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    /// Set by UIKit from the scene's storyboard (`UISceneStoryboardFile` in Info.plist).
    var window: UIWindow?

    func scene(_ scene: UIScene,
               willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        guard scene is UIWindowScene else {
            return
        }
        // The window and its root view controller come from `Main.storyboard`.
    }

}
