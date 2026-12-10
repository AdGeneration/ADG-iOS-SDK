//
//  EventLogView.swift
//  ADGFormatsSample
//
//  Copyright © 2026 Supership Inc. All rights reserved.
//

import UIKit

/// 広告のイベントを画面に表示するビュー
final class EventLogView: UITextView {
    init() {
        super.init(frame: .zero, textContainer: nil)
        isEditable = false
        font = .monospacedSystemFont(ofSize: 12, weight: .regular)
        backgroundColor = .secondarySystemBackground
        accessibilityIdentifier = "eventLog"
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func append(_ message: String) {
        print("[ADGFormatsSample] \(message)")
        text = text.isEmpty ? message : text + "\n" + message
        scrollRangeToVisible(NSRange(location: (text as NSString).length, length: 0))
    }
}

/// 広告を受信した回数と、前回の受信からの経過秒数を数えます
struct AdReceiveCounter {
    private var count = 0
    private var lastReceivedAt: Date?

    /// 受信を 1 回数え、ログに出す文を返します
    /// 経過秒数は実測の値です。ローテーションによる受信なら、管理画面で設定した間隔に、ロードにかかった時間などが加わります。
    /// 画面を離れていた時間も含みます。エラー時のリトライや、有効期限切れの再ロードの後の受信では、設定の間隔と関係ありません
    mutating func record() -> String {
        let receivedAt = Date()
        count += 1
        let previous = lastReceivedAt
        lastReceivedAt = receivedAt
        guard let previous else {
            return "広告を受信しました（\(count) 回目）"
        }
        let seconds = Int(receivedAt.timeIntervalSince(previous).rounded())
        return "広告を受信しました（\(count) 回目、前回の受信から約 \(seconds) 秒）"
    }
}

extension UILabel {
    /// 広告の下に、自動で更新されることの説明を出すラベルを作ります
    static func rotationNote() -> UILabel {
        let label = UILabel()
        label.text = "広告枠にローテーションが設定されていれば、広告は自動で更新されます。"
            + "間隔は管理画面の広告枠の設定で決まります"
        label.font = .preferredFont(forTextStyle: .footnote)
        label.textColor = .secondaryLabel
        label.numberOfLines = 0
        return label
    }
}

extension UIButton {
    /// 画面の操作に使うボタンを作ります
    static func sampleButton(title: String, action: UIAction) -> UIButton {
        var configuration = UIButton.Configuration.filled()
        configuration.title = title
        let button = UIButton(configuration: configuration, primaryAction: action)
        button.accessibilityIdentifier = title
        return button
    }
}

/// 画面の上に、広告枠IDとテストモードの ON / OFF を横に並べて出す行です。ログが増えても見えるように、ログの外に置きます
final class PlacementHeaderView: UIStackView {
    private let placementLabel = UILabel()
    private let testModeLabel = UILabel()

    init(placementID: String) {
        super.init(frame: .zero)
        axis = .horizontal
        alignment = .firstBaseline
        spacing = 8

        placementLabel.font = .preferredFont(forTextStyle: .footnote)
        placementLabel.numberOfLines = 0
        // 広告枠IDが未設定のときは、気付けるように赤字で出します
        if AdPlacement.isSet(placementID) {
            placementLabel.text = "広告枠ID: \(placementID)"
            placementLabel.textColor = .secondaryLabel
        } else {
            placementLabel.text = "広告枠ID: 未設定（AdPlacement.swift）"
            placementLabel.textColor = .systemRed
        }
        placementLabel.accessibilityIdentifier = "placementID"

        testModeLabel.font = .preferredFont(forTextStyle: .footnote)
        testModeLabel.accessibilityIdentifier = "testMode"
        // 幅が足りないときは、テストモードは縮めず、広告枠IDのほうを折り返します
        testModeLabel.setContentHuggingPriority(.required, for: .horizontal)
        testModeLabel.setContentCompressionResistancePriority(.required, for: .horizontal)

        addArrangedSubview(placementLabel)
        addArrangedSubview(testModeLabel)
    }

    @available(*, unavailable)
    required init(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// テストモードの ON / OFF を出します。
    /// テストモードのままリリースすると収益が発生しない場合があるため、ON のときは気付けるようにオレンジで出します
    func showTestMode(_ isTestMode: Bool) {
        testModeLabel.text = isTestMode ? "テストモード: ON" : "テストモード: OFF"
        testModeLabel.textColor = isTestMode ? .systemOrange : .secondaryLabel
    }
}
