//
//  BannerAdViewController.swift
//  ADGFormatsSample
//
//  Copyright © 2026 Supership Inc. All rights reserved.
//

import UIKit

import ADG

/// バナー広告の画面
final class BannerAdViewController: UIViewController {
    private let placementHeader = PlacementHeaderView(placementID: AdPlacement.banner)
    private let adContainerView = UIView()
    private let noteLabel = UILabel.rotationNote()
    private let logView = EventLogView()
    private var adg: ADGManagerViewController?
    private var receiveCounter = AdReceiveCounter()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        layoutViews()

        /*
         locationID:  管理画面から払い出された広告枠ID
         adType:      枠サイズ
                      adType_Sp:     320x50
                      adType_Large:  320x100
                      adType_Rect:   300x250
                      adType_Tablet: 728x90
                      adType_Free:   自由設定
         rootViewController: 広告を配置するViewController
         */
        let adg = ADGManagerViewController(locationID: AdPlacement.banner, adType: .adType_Sp,
                                           rootViewController: self)
        adg.addAdContainerView(adContainerView) // 広告Viewを配置するViewを指定
        adg.delegate = self
        // テストモードを有効にします（連携するアドネットワークの SDK に渡します）。リリース時は必ず false にしてください
        adg.isTestModeEnabled = true
        // SDK に設定したテストモードを、画面の上に出します
        placementHeader.showTestMode(adg.isTestModeEnabled)
        // ロードを始めます。この後の更新は、管理画面の広告枠に設定したローテーション間隔で SDK が自動で行います
        // 定期的に更新するために、タイマーやボタンから loadRequest() を繰り返し呼ばないでください。
        // ローテーションと二重になります（エラー時のリトライと、有効期限が切れたときは、下の delegate のように呼んでかまいません）
        adg.loadRequest() // 広告リクエスト
        self.adg = adg
        logView.append("ロードを始めました: \(AdPlacement.banner)")
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // 画面復帰時のローテーション再開
        adg?.resumeRefresh()
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        // 画面から離れたら、ローテーションを止めます
        adg?.pauseRefresh()
    }

    private func layoutViews() {
        placementHeader.translatesAutoresizingMaskIntoConstraints = false
        adContainerView.translatesAutoresizingMaskIntoConstraints = false
        noteLabel.translatesAutoresizingMaskIntoConstraints = false
        logView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(placementHeader)
        view.addSubview(adContainerView)
        view.addSubview(noteLabel)
        view.addSubview(logView)
        let guide = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            placementHeader.topAnchor.constraint(equalTo: guide.topAnchor, constant: 8),
            placementHeader.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 16),
            placementHeader.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -16),
            adContainerView.topAnchor.constraint(equalTo: placementHeader.bottomAnchor, constant: 8),
            adContainerView.centerXAnchor.constraint(equalTo: guide.centerXAnchor),
            adContainerView.widthAnchor.constraint(equalToConstant: 320),
            adContainerView.heightAnchor.constraint(equalToConstant: 50),
            noteLabel.topAnchor.constraint(equalTo: adContainerView.bottomAnchor, constant: 8),
            noteLabel.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 16),
            noteLabel.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -16),
            logView.topAnchor.constraint(equalTo: noteLabel.bottomAnchor, constant: 8),
            logView.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 16),
            logView.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -16),
            logView.bottomAnchor.constraint(equalTo: guide.bottomAnchor, constant: -16),
        ])
    }
}

extension BannerAdViewController: ADGManagerViewControllerDelegate {
    func adgManagerViewControllerReceiveAd(_ adgManagerViewController: ADGManagerViewController) {
        // ローテーションで新しい広告を受信したときも呼ばれます
        logView.append(receiveCounter.record())
    }

    func adgManagerViewControllerFailed(toReceiveAd adgManagerViewController: ADGManagerViewController,
                                        code: kADGErrorCode)
    {
        logView.append("広告の受信に失敗しました: code=\(code.rawValue)")
        // エラー時のリトライは特段の理由がない限り必ず記述するようにしてください
        switch code {
            case .adgErrorCodeNeedConnection, // ネットワーク不通
                 .adgErrorCodeExceedLimit, // エラー多発
                 .adgErrorCodeNoAd: // 広告レスポンスなし
                // 広告レスポンスなしのときは、広告枠にローテーションが設定されていれば、SDK がその間隔でもう一度ロードします
                break
            default:
                adgManagerViewController.loadRequest()
        }
    }

    func adgManagerViewControllerDidTapAd(_ adgManagerViewController: ADGManagerViewController) {
        logView.append("広告がタップされました")
    }

    func adgManagerViewControllerDidExpire(_ adgManagerViewController: ADGManagerViewController) {
        // 有効期限内にインプレッションが発生しませんでした。もう一度ロードしてください
        logView.append("有効期限が切れたため、もう一度ロードします")
        adgManagerViewController.loadRequest()
    }
}
