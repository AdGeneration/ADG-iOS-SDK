//
//  AdPlacement.swift
//  ADGFormatsSample
//
//  Copyright © 2026 Supership Inc. All rights reserved.
//

import Foundation

/// 管理画面から払い出された広告枠ID
enum AdPlacement {
    /// バナー広告（320x50）。テスト用の広告枠IDです。リリース時はお使いの広告枠IDに置き換えてください
    static let banner = "48547"
    /// ネイティブ広告。テスト用の広告枠IDで、ダミーの広告が配信されます。リリース時はお使いの広告枠IDに置き換えてください
    static let native = "48635"
    /// 動画リワード。テスト用の広告枠IDです。リリース時はお使いの広告枠IDに置き換えてください
    static let rewarded = "59755"
    /// App Open 広告。共通のテスト用広告枠IDはありません。お使いの広告枠IDに置き換えてください
    static let appOpen = "*****"

    /// 広告枠IDが設定されているかを返します。"*****" のままか、空のときは false です
    static func isSet(_ placementID: String) -> Bool {
        let trimmed = placementID.trimmingCharacters(in: .whitespacesAndNewlines)
        return !trimmed.isEmpty && trimmed != "*****"
    }
}
