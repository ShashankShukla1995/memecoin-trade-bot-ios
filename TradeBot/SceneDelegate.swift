//
//  SceneDelegate.swift
//  TradeBot
//
//  Created by Shashank Shukla on 05/12/25.
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?


    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let wScene = (scene as? UIWindowScene) else { return }
        let window = UIWindow(windowScene: wScene)
        window.rootViewController = ViewController()
        self.window = window
        window.makeKeyAndVisible()
    }
}

