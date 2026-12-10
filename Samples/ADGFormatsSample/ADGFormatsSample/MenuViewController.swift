//
//  MenuViewController.swift
//  ADGFormatsSample
//
//  Copyright © 2026 Supership Inc. All rights reserved.
//

import AppTrackingTransparency
import UIKit

import ADG

/// 広告のフォーマットを選ぶ画面
final class MenuViewController: UITableViewController {
    private enum Section: Int, CaseIterable {
        case formats
        case tracking
        case settings
    }

    private let formats: [(title: String, placementID: String, make: () -> UIViewController)] = [
        ("バナー広告", AdPlacement.banner, { BannerAdViewController() }),
        ("ネイティブ広告", AdPlacement.native, { NativeAdViewController() }),
        ("動画リワード", AdPlacement.rewarded, { RewardedAdViewController() }),
        ("App Open 広告", AdPlacement.appOpen, { AppOpenAdViewController() }),
    ]

    init() {
        super.init(style: .insetGrouped)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "ADG SDK \(ADG_SDK_VERSION)"
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        tableView.reloadData()
    }

    override func numberOfSections(in tableView: UITableView) -> Int {
        Section.allCases.count
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch Section(rawValue: section) {
            case .formats: formats.count
            case .tracking: 1
            case .settings: 1
            case nil: 0
        }
    }

    override func tableView(_ tableView: UITableView,
                            titleForHeaderInSection section: Int) -> String?
    {
        switch Section(rawValue: section) {
            case .formats: "広告のフォーマット"
            case .tracking: "トラッキングの許可（ATT）"
            case .settings: "SDK の設定"
            case nil: nil
        }
    }

    override func tableView(_ tableView: UITableView,
                            cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        var content = UIListContentConfiguration.valueCell()
        cell.selectionStyle = .default
        switch Section(rawValue: indexPath.section) {
            case .formats:
                let format = formats[indexPath.row]
                content.text = format.title
                // 広告枠IDが未設定のフォーマットは、右側に赤字で「未設定」と出します
                if !AdPlacement.isSet(format.placementID) {
                    content.secondaryText = "未設定"
                    content.secondaryTextProperties.color = .systemRed
                }
                cell.accessoryType = .disclosureIndicator
            case .tracking:
                content.text = "状態: \(trackingStatusText())"
                cell.accessoryType = .none
            case .settings:
                // AppDelegate で設定したデバッグログの設定を、SDK から読んで出します
                content.text = "デバッグログ"
                content.secondaryText = ADGSettings.isDebugLogging ? "ON" : "OFF"
                cell.accessoryType = .none
                cell.selectionStyle = .none
            case nil:
                break
        }
        cell.contentConfiguration = content
        cell.accessibilityIdentifier = content.text
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        switch Section(rawValue: indexPath.section) {
            case .formats:
                let viewController = formats[indexPath.row].make()
                viewController.title = formats[indexPath.row].title
                navigationController?.pushViewController(viewController, animated: true)
            case .tracking:
                Task {
                    // まだ選ばれていなければ、許可を求めるダイアログを出します
                    _ = await ATTrackingManager.requestTrackingAuthorization()
                    tableView.reloadData()
                }
            case .settings, nil:
                break
        }
    }

    private func trackingStatusText() -> String {
        switch ATTrackingManager.trackingAuthorizationStatus {
            case .authorized: "許可"
            case .denied: "拒否"
            case .restricted: "制限"
            case .notDetermined: "未選択（タップで選ぶ）"
            @unknown default: "不明"
        }
    }
}
