//
//  StreamingConfig.swift
//  record
//
//  简单的配置集中地：方便之后替换为真实云端地址
//


import Foundation

enum StreamingConfig {

    // RTMP 推流地址（主播推流用）
    // 格式：rtmp://<服务器IP>:1935/live/<streamName>
    static let publishBaseURL: String = "rtmp://192.168.101.12:1935/live"
    static let streamName: String = "livestream"

    // HLS 播放地址（观众播放用）
    // nginx-rtmp 会自动生成 /hls/<streamName>.m3u8
    static let playbackURL: String = "http://192.168.101.12:8080/live/livestream.m3u8"
}
