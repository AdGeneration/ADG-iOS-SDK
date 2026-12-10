//
//  AppOpenAdManager.swift
//  ADGFormatsSample
//
//  Copyright © 2026 Supership Inc. All rights reserved.
//

import UIKit

import ADG

/// App Open 広告のロードと表示を管理します
@MainActor
final class AppOpenAdManager: NSObject {
    static let shared = AppOpenAdManager()

    private let placementID = AdPlacement.appOpen
    // テストモード。ロードのリクエストに渡し、App Open の画面の上にも出します。リリース時は必ず false にしてください
    let isTestMode = true
    private var isLoading = false
    private(set) var isShowing = false
    // 表示中の広告。前の表示の遅れて届く通知と区別するために使います
    private var showingAd: ADGAppOpenAd?
    // 動画リワードなど、ほかの全画面広告の表示中は true にします
    var isShowingOtherFullscreenAd = false
    // App Open の画面を開いている間、画面にイベントを表示するために使います
    var eventHandler: ((String) -> Void)?

    /// ロードを始めたときは true を返します。広告枠IDが未設定のとき、ロード中か表示中のときは false を返します
    @discardableResult
    func loadAd() -> Bool {
        // 広告枠IDが未設定のときは、ロードしません
        guard AdPlacement.isSet(placementID), !isLoading, !isShowing else { return false }
        isLoading = true
        let request = ADGAppOpenAdRequest()
        request.isTestMode = isTestMode
        ADGAppOpenAd.load(withPlacementID: placementID, request: request, delegate: self)
        return true
    }

    /// 表示を始めたときは true を返します。表示中のとき、動画リワードなどほかの全画面広告の表示中、準備ができていないときは false を返します
    @discardableResult
    func showAdIfAvailable(from viewController: UIViewController) -> Bool {
        guard !isShowing, !isShowingOtherFullscreenAd else { return false }
        guard let appOpenAd = ADGAppOpenAd(ofPlacementID: placementID) else {
            // 準備ができていなければ、次回用にロードだけ行います
            loadAd()
            return false
        }
        // 表示失敗が show から戻る前に届くことがあるため、先に状態を変えます
        isShowing = true
        showingAd = appOpenAd
        appOpenAd.show(from: viewController, delegate: self)
        return true
    }

    private func finishShowing() {
        showingAd = nil
        isShowing = false
        loadAd()
    }

    /// イベントをログに出します。起動時や復帰時のロードの結果も見えるよう、App Open の画面を開いていないときは標準出力に出します
    private func log(_ message: String) {
        if let eventHandler {
            // 画面のログ（EventLogView）が、標準出力にも出します
            eventHandler(message)
        } else {
            print("[ADGFormatsSample] App Open: \(message)")
        }
    }
}

// Swift 6 の言語モードで、メインスレッドで動くクラスを SDK の delegate に準拠させるため、@preconcurrency を付けます
extension AppOpenAdManager: @preconcurrency ADGAppOpenAdLoadDelegate {
    func appOpenAdDidReceive(withPlacementID placementID: String) {
        isLoading = false
        log("ロードに成功しました")
    }

    func appOpenAdDidFailToLoad(withPlacementID placementID: String, error: ADGAppOpenAdError) {
        isLoading = false
        log("ロードに失敗しました: code=\(error.code.rawValue) \(error.localizedDescription)")
    }
}

extension AppOpenAdManager: @preconcurrency ADGAppOpenAdShowDelegate {
    func appOpenAdDidOpen(_ appOpenAd: ADGAppOpenAd) {
        log("表示しました")
    }

    func appOpenAd(_ appOpenAd: ADGAppOpenAd, didCloseWithClickedFlag adClicked: Bool) {
        // 表示失敗の後に届くクローズは、次の表示の最中に届くことがあります。前の表示の通知は無視します
        guard appOpenAd === showingAd else { return }
        log("閉じました: clicked=\(adClicked)")
        finishShowing()
    }

    func appOpenAd(_ appOpenAd: ADGAppOpenAd, didFailToShowWithError error: ADGAppOpenAdError) {
        guard appOpenAd === showingAd else { return }
        log("表示に失敗しました: code=\(error.code.rawValue) \(error.localizedDescription)")
        finishShowing()
    }
}
