//
//  RewardedAdViewController.swift
//  ADGFormatsSample
//
//  Copyright © 2026 Supership Inc. All rights reserved.
//

import UIKit

import ADG

/// 動画リワードの画面
final class RewardedAdViewController: UIViewController {
    private let placementID = AdPlacement.rewarded
    // テストモード。ロードのリクエストに渡し、画面の上にも出します。リリース時は必ず false にしてください
    private let isTestMode = true
    private let logView = EventLogView()
    // 表示中の広告。前の表示の遅れて届く通知と区別するために使います
    private var showingAd: ADGRewardedAd?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        layoutViews()
    }

    private func layoutViews() {
        let loadButton = UIButton.sampleButton(title: "ロード", action: UIAction { [weak self] _ in
            self?.loadAd()
        })
        let showButton = UIButton.sampleButton(title: "表示", action: UIAction { [weak self] _ in
            self?.showAd()
        })
        // 広告枠IDが未設定のときは、ボタンを押せなくします
        loadButton.isEnabled = AdPlacement.isSet(placementID)
        showButton.isEnabled = AdPlacement.isSet(placementID)
        let buttons = UIStackView(arrangedSubviews: [loadButton, showButton])
        buttons.axis = .horizontal
        buttons.spacing = 16
        buttons.distribution = .fillEqually

        let placementHeader = PlacementHeaderView(placementID: placementID)
        placementHeader.showTestMode(isTestMode)
        placementHeader.translatesAutoresizingMaskIntoConstraints = false
        buttons.translatesAutoresizingMaskIntoConstraints = false
        logView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(placementHeader)
        view.addSubview(buttons)
        view.addSubview(logView)
        let guide = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            placementHeader.topAnchor.constraint(equalTo: guide.topAnchor, constant: 8),
            placementHeader.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 16),
            placementHeader.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -16),
            buttons.topAnchor.constraint(equalTo: placementHeader.bottomAnchor, constant: 8),
            buttons.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 16),
            buttons.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -16),
            logView.topAnchor.constraint(equalTo: buttons.bottomAnchor, constant: 16),
            logView.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 16),
            logView.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -16),
            logView.bottomAnchor.constraint(equalTo: guide.bottomAnchor, constant: -16),
        ])
    }

    private func loadAd() {
        let request = ADGRewardedAdRequest()
        request.isTestMode = isTestMode
        ADGRewardedAd.load(withPlacementID: placementID, request: request, delegate: self)
        logView.append("ロードを始めました: \(placementID)")
    }

    private func showAd() {
        // 表示中は、次の表示を始めません
        guard showingAd == nil else { return }
        // ロード済みの広告を取得します。ロードが完了していない場合は nil です
        guard let rewardedAd = ADGRewardedAd(ofPlacementID: placementID) else {
            logView.append("表示できる広告がありません。先にロードしてください")
            return
        }
        // 動画リワードの表示中は、App Open 広告を表示しません
        AppOpenAdManager.shared.isShowingOtherFullscreenAd = true
        showingAd = rewardedAd
        // delegate は弱参照で保持されます。アドネットワークによっては、閉じた後に視聴完了（rewardedAdDidComplete）が届きます。
        // このサンプルは画面を delegate にしています。実際のアプリでは、閉じた直後に画面を離れても報酬を付与できるよう、
        // 画面より長く残るオブジェクト（報酬を管理するクラスなど）を delegate にしてください
        rewardedAd.show(from: self, delegate: self)
    }

    private func finishShowing() {
        showingAd = nil
        AppOpenAdManager.shared.isShowingOtherFullscreenAd = false
    }
}

// Swift 6 の言語モードで、メインスレッドで動くクラスを SDK の delegate に準拠させるため、@preconcurrency を付けます
extension RewardedAdViewController: @preconcurrency ADGRewardedAdLoadDelegate {
    func rewardedAdDidReceive(withPlacementID placementID: String) {
        // 広告を表示できる状態になりました
        let responseInfo = ADGRewardedAd(ofPlacementID: placementID)?.responseInfo
        logView.append("ロードに成功しました: adNetwork=\(responseInfo?.adNetworkName ?? "-")")
    }

    func rewardedAdDidFailToLoad(withPlacementID placementID: String, error: ADGRewardedAdError) {
        logView.append("ロードに失敗しました: code=\(error.code.rawValue) \(error.localizedDescription)")
    }

    func rewardedAdDidExpire(withPlacementID placementID: String) {
        // ロード済みの広告の有効期限が切れました。表示するには再度ロードしてください
        logView.append("有効期限が切れました。もう一度ロードしてください")
    }
}

extension RewardedAdViewController: @preconcurrency ADGRewardedAdShowDelegate {
    func rewardedAdDidOpen(_ rewardedAd: ADGRewardedAd) {
        logView.append("表示しました")
    }

    func rewardedAdDidComplete(_ rewardedAd: ADGRewardedAd) {
        // 視聴が完了しました。ここで報酬を付与してください。閉じた通知より後に届くことがあります
        logView.append("視聴が完了しました。報酬を付与します")
    }

    func rewardedAd(_ rewardedAd: ADGRewardedAd, didCloseWithClickedFlag adClicked: Bool) {
        // 広告が閉じられました。報酬の付与はここで判定しないでください
        // 前の表示の遅れて届く通知は無視します
        guard rewardedAd === showingAd else { return }
        finishShowing()
        logView.append("閉じました: clicked=\(adClicked)")
    }

    func rewardedAd(_ rewardedAd: ADGRewardedAd, didFailToShowWithError error: ADGRewardedAdError) {
        guard rewardedAd === showingAd else { return }
        finishShowing()
        logView.append("表示に失敗しました: code=\(error.code.rawValue) \(error.localizedDescription)")
    }
}
