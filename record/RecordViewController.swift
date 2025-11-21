//
//  RecordViewController.swift
//  record
//
//  使用 HaishinKit 做一个最小可跑的推流录制 Demo
//

import UIKit
import HaishinKit
import AVFoundation
import VideoToolbox
import SnapKit

final class RecordViewController: UIViewController {
    private let rtmpConnection = RTMPConnection()
    private lazy var rtmpStream = RTMPStream(connection: rtmpConnection)
    private let mixer = MediaMixer()

    private let previewView = MTHKView(frame: .zero)
    private let startButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("开始推流", for: .normal)
        button.backgroundColor = .systemPink
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .boldSystemFont(ofSize: 18)
        button.layer.cornerRadius = 12
        return button
    }()

    private var isPublishing = false {
        didSet { updateButtonStyle() }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "推流录制"
        view.backgroundColor = .systemBackground
        setupUI()
        requestPermissions()
        configureStream()
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        stopPublish()
    }

    private func setupUI() {
        startButton.addTarget(self, action: #selector(togglePublish), for: .touchUpInside)

        view.addSubview(previewView)
        view.addSubview(startButton)

        previewView.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(12)
            make.leading.equalToSuperview().offset(12)
            make.trailing.equalToSuperview().inset(12)
            make.height.equalTo(previewView.snp.width).multipliedBy(16.0 / 9.0)
        }

        startButton.snp.makeConstraints { make in
            make.top.equalTo(previewView.snp.bottom).offset(24)
            make.leading.equalToSuperview().offset(24)
            make.trailing.equalToSuperview().inset(24)
            make.height.equalTo(52)
            make.bottom.lessThanOrEqualTo(view.safeAreaLayoutGuide).inset(24)
        }
    }

    private func requestPermissions() {
        AVCaptureDevice.requestAccess(for: .video) { _ in }
        AVCaptureDevice.requestAccess(for: .audio) { _ in }
    }

    private func configureStream() {
        Task {
            // Mixer 把采集数据分发到推流与预览
            await mixer.addOutput(rtmpStream)
            await mixer.addOutput(previewView)

            do {
                let audio = AVCaptureDevice.default(for: .audio)
                let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back)
                try await mixer.attachAudio(audio)
                try await mixer.attachVideo(camera)
            } catch {
                await MainActor.run {
                    self.showAlert(title: "采集设备出错", message: error.localizedDescription)
                }
            }

            // 降低采集规格，减少 CMBufferQueue 压力
            await mixer.setSessionPreset(.vga640x480)
            await mixer.setFrameRate(20)

            var videoSettings = await rtmpStream.videoSettings
            videoSettings.videoSize = CGSize(width: 640, height: 480)
            videoSettings.bitRate = 1_000_000
            videoSettings.profileLevel = kVTProfileLevel_H264_Baseline_AutoLevel as String
            await rtmpStream.setVideoSettings(videoSettings)

            var audioSettings = await rtmpStream.audioSettings
            audioSettings.bitRate = 64_000
            await rtmpStream.setAudioSettings(audioSettings)
        }
    }

    @objc
    private func togglePublish() {
        isPublishing ? stopPublish() : startPublish()
    }

    private func startPublish() {
        guard !isPublishing else { return }
        guard !StreamingConfig.publishBaseURL.isEmpty else {
            showAlert(title: "缺少推流地址", message: "请先在 StreamingConfig.swift 填写 RTMP 服务器地址")
            return
        }
        let publishBase = StreamingConfig.publishBaseURL

        Task {
            do {
                _ = try await rtmpConnection.connect(publishBase)
                _ = try await rtmpStream.publish(StreamingConfig.streamName)
                await mixer.startCapturing()
                await MainActor.run {
                    self.isPublishing = true
                }
            } catch {
                await MainActor.run {
                    self.isPublishing = false
                    self.showAlert(title: "推流失败", message: error.localizedDescription)
                }
            }
        }
    }

    private func stopPublish() {
        guard isPublishing else { return }
        Task {
            _ = try? await rtmpStream.close()
            try? await rtmpConnection.close()
            await mixer.stopCapturing()
            await MainActor.run {
                self.isPublishing = false
            }
        }
    }

    private func updateButtonStyle() {
        let title = isPublishing ? "停止推流" : "开始推流"
        let color: UIColor = isPublishing ? .systemGray : .systemPink
        startButton.setTitle(title, for: .normal)
        startButton.backgroundColor = color
    }

    private func showAlert(title: String, message: String) {
        DispatchQueue.main.async {
            let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "好的", style: .default))
            self.present(alert, animated: true)
        }
    }
}
