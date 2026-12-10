//
//  NativeAdViewController.swift
//  ADGFormatsSample
//
//  Copyright © 2026 Supership Inc. All rights reserved.
//

import UIKit

import ADG

/// ネイティブ広告（ADGNativeAdLoader）の画面
final class NativeAdViewController: UIViewController {
    private let placementHeader = PlacementHeaderView(placementID: AdPlacement.native)
    private let adContainerView = UIView()
    private let noteLabel = UILabel.rotationNote()
    private let logView = EventLogView()
    private var adLoader: ADGNativeAdLoader?
    private var receiveCounter = AdReceiveCounter()
    // ロードに失敗した後の、もう一度ロードするまでの待ち
    private var retryTask: Task<Void, Never>?
    // 画面が隠れているか、アプリがバックグラウンドにあって、もう一度のロードを見送ったときの印。戻ったときにロードします
    private var needsReloadOnAppear = false

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        layoutViews()

        // 広告枠IDと、クリック時に使うビューコントローラを指定します
        let loader = ADGNativeAdLoader(placementID: AdPlacement.native, rootViewController: self)
        loader.delegate = self
        // テストモードを有効にします（連携するアドネットワークの SDK に渡します）。リリース時は必ず false にしてください
        let options = ADGNativeMediationOptions()
        options.isTestModeEnabled = true
        loader.mediationOptions = options
        // SDK に設定したテストモードを、画面の上に出します
        placementHeader.showTestMode(loader.mediationOptions.isTestModeEnabled)
        adLoader = loader
        // ロードを始めます。この後の更新は、管理画面の広告枠に設定したローテーション間隔で SDK が自動で行います
        // 定期的に更新するために、タイマーやボタンから loadNativeAd() を繰り返し呼ばないでください。
        // ローテーションと二重になります（ロードに失敗したときと、有効期限が切れたときは、下の delegate のようにもう一度ロードします）
        loader.loadNativeAd()
        logView.append("ロードを始めました: \(AdPlacement.native)")
        // アプリがアクティブに戻ったときに、見送ったロードを行います（viewWillAppear は呼ばれないため）。
        // 前面に戻る通知（willEnterForegroundNotification）は使いません。SDK はその通知を受けたときに有効期限切れを知らせることがあり、
        // 通知の受け取り手が呼ばれる順番によっては、見送りが決まる前に確かめてしまうためです
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(appDidBecomeActive),
                                               name: UIApplication.didBecomeActiveNotification,
                                               object: nil)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        adLoader?.resumeRefresh()
        reloadIfNeeded()
    }

    @objc private func appDidBecomeActive() {
        // ほかの画面に隠れているときは、この画面に戻ったとき（viewWillAppear）にロードします
        guard viewIfLoaded?.window != nil else { return }
        reloadIfNeeded()
    }

    /// もう一度ロードします。画面が隠れているときや、アプリがバックグラウンドにあるときは見送り、戻ったときにロードします
    private func reloadOrDefer() {
        guard viewIfLoaded?.window != nil,
              UIApplication.shared.applicationState != .background
        else {
            needsReloadOnAppear = true
            logView.append("画面が表示されたときに、もう一度ロードします")
            return
        }
        logView.append("もう一度ロードします")
        adLoader?.loadNativeAd()
    }

    /// もう一度のロードを見送っていたときは、ロードします
    private func reloadIfNeeded() {
        guard needsReloadOnAppear else { return }
        needsReloadOnAppear = false
        logView.append("もう一度ロードします")
        adLoader?.loadNativeAd()
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        adLoader?.pauseRefresh()
        // 待っている間に画面が隠れたときは、画面に戻ったときにロードします
        if retryTask != nil {
            needsReloadOnAppear = true
        }
        retryTask?.cancel()
        retryTask = nil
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
            adContainerView.widthAnchor.constraint(equalToConstant: 300),
            adContainerView.heightAnchor.constraint(equalToConstant: 250),
            noteLabel.topAnchor.constraint(equalTo: adContainerView.bottomAnchor, constant: 8),
            noteLabel.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 16),
            noteLabel.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -16),
            logView.topAnchor.constraint(equalTo: noteLabel.bottomAnchor, constant: 8),
            logView.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 16),
            logView.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -16),
            logView.bottomAnchor.constraint(equalTo: guide.bottomAnchor, constant: -16),
        ])
    }

    private func makeAdView(_ nativeAd: ADGNativeAd) -> UIView {
        let adView = UIView(frame: CGRect(x: 0, y: 0, width: 300, height: 250))
        if nativeAd.canLoadMedia {
            // メイン画像または動画
            let mediaView = ADGMediaView(frame: CGRect(x: 0, y: 0, width: 300, height: 156))
            mediaView.nativeAd = nativeAd
            adView.addSubview(mediaView)
            mediaView.load()
        }

        let titleLabel = UILabel(frame: CGRect(x: 10, y: 166, width: 280, height: 40))
        titleLabel.font = .boldSystemFont(ofSize: 15)
        titleLabel.numberOfLines = 2
        titleLabel.text = nativeAd.title?.text
        adView.addSubview(titleLabel)

        let sponsoredLabel = UILabel(frame: CGRect(x: 10, y: 220, width: 280, height: 15))
        sponsoredLabel.font = .systemFont(ofSize: 12)
        sponsoredLabel.textColor = .secondaryLabel
        sponsoredLabel.text = nativeAd.sponsored?.value
        adView.addSubview(sponsoredLabel)
        return adView
    }
}

// Swift 6 の言語モードで、メインスレッドで動くクラスを SDK の delegate に準拠させるため、@preconcurrency を付けます
extension NativeAdViewController: @preconcurrency ADGNativeAdLoaderDelegate {
    // 連携するアドネットワーク（AdMob など）のネイティブ広告を配信する広告枠では、
    // nativeAdLoader(_:didReceiveNativeMediation:) も実装してください。実装しないと、その広告は表示されません
    // （マニュアル「ネイティブ広告（新 API）」の「連携するアドネットワークの広告」）
    func nativeAdLoader(_ adLoader: ADGNativeAdLoader,
                        didReceive nativeAd: ADGNativeAd) -> UIView?
    {
        // ローテーションで新しい広告を受信したときも呼ばれます
        logView.append(receiveCounter.record())
        // 受信できたので、失敗の後のロードの待ちと、見送ったロードを止めます
        retryTask?.cancel()
        retryTask = nil
        needsReloadOnAppear = false
        nativeAd.delegate = self
        adContainerView.subviews.forEach { $0.removeFromSuperview() }
        let adView = makeAdView(nativeAd)
        adContainerView.addSubview(adView)
        return adView
    }

    func nativeAdLoader(_ adLoader: ADGNativeAdLoader, didFailToReceive error: Error) {
        // ロードに失敗しました。SDK はもう一度ロードしないため、少し待ってからロードします。
        // Ad Generation の広告サーバーが在庫なしを返したときは、この通知は呼ばれません（広告枠にローテーションが設定されていれば、SDK がその間隔でもう一度ロードします）。
        // このサンプルは失敗のたびにもう一度ロードします。実際のアプリでは、通信できない間に繰り返さないよう、回数に上限を設けるか、待つ時間を延ばしてください
        logView.append("広告の受信に失敗しました: \(error.localizedDescription)。5 秒後にもう一度ロードします")
        retryTask?.cancel()
        retryTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 5_000_000_000)
            guard let self, !Task.isCancelled else { return }
            retryTask = nil
            reloadOrDefer()
        }
    }

    func nativeAdLoaderDidExpire(_ adLoader: ADGNativeAdLoader) {
        // 有効期限内にインプレッションが発生しませんでした。もう一度ロードしてください
        logView.append("有効期限が切れました")
        reloadOrDefer()
    }
}

extension NativeAdViewController: @preconcurrency ADGNativeAdDelegate {
    func nativeAdDidTap(_ nativeAd: ADGNativeAd) {
        logView.append("広告がタップされました")
    }
}
