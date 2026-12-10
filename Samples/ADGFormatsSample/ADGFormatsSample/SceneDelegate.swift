//
//  SceneDelegate.swift
//  ADGFormatsSample
//
//  Copyright © 2026 Supership Inc. All rights reserved.
//

import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
    // バックグラウンドから戻ったときだけ App Open 広告を出すために使います
    private var didEnterBackground = false

    func scene(_ scene: UIScene,
               willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions)
    {
        guard let windowScene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = UINavigationController(rootViewController: MenuViewController())
        window.makeKeyAndVisible()
        self.window = window
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        didEnterBackground = true
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        // バックグラウンドから前面に戻ったときに App Open 広告を表示します。
        // 起動した直後と、ATT のダイアログや通知センターを閉じたときは表示しません。
        // このサンプルは確かめやすいよう、戻るたびに表示します。実際のアプリでは、前回の表示から時間を空けるなどして、
        // 表示する頻度を抑えてください（戻るたびに表示すると、ユーザーの体験を損ないます）
        guard didEnterBackground else { return }
        didEnterBackground = false
        guard var viewController = window?.rootViewController else { return }
        while let presented = viewController.presentedViewController {
            viewController = presented
        }
        AppOpenAdManager.shared.showAdIfAvailable(from: viewController)
    }
}
