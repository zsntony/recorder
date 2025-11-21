//
//  ViewController.swift
//  record
//
//  Created by Tony on 2025/11/21.
//

import UIKit
import SnapKit

class ViewController: UIViewController {
    private let recordButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("录制/推流", for: .normal)
        button.backgroundColor = .systemPink
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 12
        button.titleLabel?.font = .boldSystemFont(ofSize: 20)
        return button
    }()

    private let playButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("打开直播", for: .normal)
        button.backgroundColor = .systemBlue
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 12
        button.titleLabel?.font = .boldSystemFont(ofSize: 20)
        return button
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "直播 Demo"
        view.backgroundColor = .systemBackground

        recordButton.addTarget(self, action: #selector(openRecord), for: .touchUpInside)
        playButton.addTarget(self, action: #selector(openPlay), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [recordButton, playButton])
        stack.axis = .vertical
        stack.spacing = 20
        stack.alignment = .fill
        stack.distribution = .fillEqually

        view.addSubview(stack)

        recordButton.snp.makeConstraints { make in
            make.height.equalTo(56)
        }
        playButton.snp.makeConstraints { make in
            make.height.equalTo(56)
        }
        stack.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.leading.equalToSuperview().offset(24)
            make.trailing.equalToSuperview().inset(24)
        }
    }

    @objc
    private func openRecord() {
        let vc = RecordViewController()
        navigationController?.pushViewController(vc, animated: true)
    }

    @objc
    private func openPlay() {
        let vc = PlaybackViewController()
        navigationController?.pushViewController(vc, animated: true)
    }

}
