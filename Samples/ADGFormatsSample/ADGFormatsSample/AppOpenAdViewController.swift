//
//  AppOpenAdViewController.swift
//  ADGFormatsSample
//
//  Copyright © 2026 Supership Inc. All rights reserved.
//

import UIKit

/// App Open 広告の画面。
/// App Open 広告は、アプリが前面に戻ったときに SceneDelegate が表示します。この画面では、すぐに表示を試せます
final class AppOpenAdViewController: UIViewController {
    private let logView = EventLogView()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        layoutViews()
        AppOpenAdManager.shared.eventHandler = { [weak self] message in
            self?.logView.append(message)
        }
        if AdPlacement.isSet(AdPlacement.appOpen) {
            logView.append("アプリをバックグラウンドに移してから戻すと、ロード済みの広告を表示します")
        }
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        if isMovingFromParent {
            AppOpenAdManager.shared.eventHandler = nil
        }
    }

    private func layoutViews() {
        let loadButton = UIButton.sampleButton(title: "ロード", action: UIAction { [weak self] _ in
            if AppOpenAdManager.shared.loadAd() {
                self?.logView.append("ロードを始めました: \(AdPlacement.appOpen)")
            } else {
                self?.logView.append("ロード中か表示中のため、ロードを始めませんでした")
            }
        })
        let showButton = UIButton.sampleButton(title: "表示", action: UIAction { [weak self] _ in
            guard let self else { return }
            if !AppOpenAdManager.shared.showAdIfAvailable(from: self) {
                logView.append("表示中か、準備ができていないため、表示しませんでした（準備ができていないときは、ロードを始めます）")
            }
        })
        // 広告枠IDが未設定のときは、ボタンを押せなくします
        loadButton.isEnabled = AdPlacement.isSet(AdPlacement.appOpen)
        showButton.isEnabled = AdPlacement.isSet(AdPlacement.appOpen)
        let buttons = UIStackView(arrangedSubviews: [loadButton, showButton])
        buttons.axis = .horizontal
        buttons.spacing = 16
        buttons.distribution = .fillEqually

        let placementHeader = PlacementHeaderView(placementID: AdPlacement.appOpen)
        placementHeader.showTestMode(AppOpenAdManager.shared.isTestMode)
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
}
