//
//  PlaybackViewController.swift
//  record
//
//  最小播放页面：用 AVPlayer 播放 HLS/HTTP 地址
//

import UIKit
import AVKit
import SnapKit

final class PlaybackViewController: UIViewController {
    private var player: AVPlayer?
    private let playerViewController = AVPlayerViewController()

    private let hintLabel: UILabel = {
        let label = UILabel()
        label.text = "这里会播放推流生成的 HLS 地址（mock）"
        label.textAlignment = .center
        label.numberOfLines = 0
        label.textColor = .secondaryLabel
        return label
    }()

    private let playButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("开始播放", for: .normal)
        button.backgroundColor = .systemBlue
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .boldSystemFont(ofSize: 18)
        button.layer.cornerRadius = 12
        return button
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "观看直播"
        view.backgroundColor = .systemBackground
        setupUI()
    }

    private func setupUI() {
        playButton.addTarget(self, action: #selector(startPlayback), for: .touchUpInside)

        addChild(playerViewController)
        playerViewController.didMove(toParent: self)

        view.addSubview(playerViewController.view)
        view.addSubview(hintLabel)
        view.addSubview(playButton)

        playerViewController.view.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(12)
            make.leading.equalToSuperview().offset(12)
            make.trailing.equalToSuperview().inset(12)
            make.height.equalTo(playerViewController.view.snp.width).multipliedBy(16.0 / 9.0)
        }

        hintLabel.snp.makeConstraints { make in
            make.top.equalTo(playerViewController.view.snp.bottom).offset(16)
            make.leading.equalToSuperview().offset(24)
            make.trailing.equalToSuperview().inset(24)
        }

        playButton.snp.makeConstraints { make in
            make.top.equalTo(hintLabel.snp.bottom).offset(20)
            make.leading.equalToSuperview().offset(24)
            make.trailing.equalToSuperview().inset(24)
            make.height.equalTo(52)
            make.bottom.lessThanOrEqualTo(view.safeAreaLayoutGuide).inset(24)
        }
    }

    @objc
    private func startPlayback() {
        guard let url = URL(string: StreamingConfig.playbackURL) else {
            showAlert(title: "播放地址不正确", message: "请在 StreamingConfig.swift 填写正确的 HLS/HTTP 地址")
            return
        }
        player = AVPlayer(url: url)
        guard let player else { return }

        player.automaticallyWaitsToMinimizeStalling = false
        playerViewController.player = player
        player.currentItem?.preferredForwardBufferDuration = 1

        player.playImmediately(atRate: 1.0)
        jumpToLiveEdgeIfPossible()
    }

    /// 跳到直播尾部，避免停在旧片段
    private func jumpToLiveEdgeIfPossible() {
        guard let item = player?.currentItem else { return }
        let ranges = item.seekableTimeRanges
        guard let last = ranges.last?.timeRangeValue else { return }
        let livePosition = CMTimeRangeGetEnd(last) - CMTime(seconds: 1, preferredTimescale: 600)
        player?.seek(
            to: livePosition,
            toleranceBefore: .zero,
            toleranceAfter: .zero
        )
    }

    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "好的", style: .default))
        present(alert, animated: true)
    }
}
