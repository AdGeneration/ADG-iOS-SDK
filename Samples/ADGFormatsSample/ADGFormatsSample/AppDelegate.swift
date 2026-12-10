//
//  AppDelegate.swift
//  ADGFormatsSample
//
//  Copyright © 2026 Supership Inc. All rights reserved.
//

import UIKit

import ADG

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?)
        -> Bool
    {
        // デバッグログを出力します。リリース時は必ず false にしてください
        ADGSettings.isDebugLogging = true

        // SDK の版（ADG・SSCore など）と、端末・アプリの情報をログに出力します
        ADGDebugUtils.logSDKDetails()

        // App Open 広告は、起動したときにロードを始めておきます。広告枠IDが未設定のときはロードしません。
        // このサンプルは、起動した直後には表示しません。起動した直後にも表示するときは、読み込み画面を出し、
        // その間にロードが終わった場合だけ表示します。読み込み画面の後に準備ができても、その場では表示しません
        // （マニュアル「App Open 広告」の「コールドスタートと読み込み画面」
        // https://docs.sdk.ad-generation.jp/ad-generation/platforms/ios/app_open_ad_ios ）
        // このサンプルは ATT の許可をメニューの「トラッキングの許可（ATT）」から求めるため、起動時のロードは許可を求める前になります。
        // 実際のアプリでは、最初の広告リクエストの前に ATT の許可を求めることを検討してください
        AppOpenAdManager.shared.loadAd()
        return true
    }

    func application(_ application: UIApplication,
                     configurationForConnecting connectingSceneSession: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration
    {
        UISceneConfiguration(name: "Default Configuration",
                             sessionRole: connectingSceneSession.role)
    }
}
