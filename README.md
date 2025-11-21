
# SRS 直播服务器搭建文档（RTMP 推流 + HLS 播放）

适用于 Mac + Docker 环境  
推流端：iOS（HaishinKit）  
播放端：iOS / Web / H5  

## 一、准备环境

### 安装 Docker Desktop
https://www.docker.com/products/docker-desktop/

确认安装成功：
```
docker --version
```

## 二、拉取 SRS 镜像
```
docker pull ossrs/srs:latest
```

## 三、启动 SRS 容器
```
docker run -d   --name nginx-rtmp-hls   -p 1935:1935   -p 8080:8080   -p 1985:1985   ossrs/srs:latest
```

访问：
- http://localhost:1985/ (SRS API)
- http://localhost:8080/ (HTTP 服务)

## 四、导出配置文件
```
docker cp nginx-rtmp-hls:/usr/local/srs/conf/srs.conf ./srs.conf
```

## 五、替换为定制直播配置
将以下内容覆盖 srs.conf：

```
listen 1935;
max_connections 1000;
daemon off;

http_api {
    enabled on;
    listen 1985;
}

http_server {
    enabled on;
    listen 8080;
    dir ./objs/nginx/html;
}

vhost __defaultVhost__ {
    live {
        enabled on;
    }
    hls {
        enabled on;
        hls_path ./objs/nginx/html/live;
        hls_fragment 3;
        hls_window 15;
    }
    http_remux {
        enabled on;
        mount [vhost]/[app]/[stream].flv;
    }
    play {
        gop_cache on;
    }
}
```

## 六、复制配置回容器
```
docker cp ./srs.conf nginx-rtmp-hls:/usr/local/srs/conf/srs.conf
```

## 七、重启容器
```
docker restart nginx-rtmp-hls
```

## 八、推流地址
```
rtmp://<IP>:1935/live/livestream
```

## 九、播放地址
### HLS：
```
http://<IP>:8080/live/livestream.m3u8
```

### FLV：
```
http://<IP>:8080/live/livestream.flv
```

## 十、检查 HLS 切片
```
docker exec -it nginx-rtmp-hls bash
cd objs/nginx/html/live
ls
```

## 十一定、iOS 推流示例
```swift
let rtmpConnection = RTMPConnection()
let rtmpStream = RTMPStream(connection: rtmpConnection)
rtmpStream.attachCamera(DeviceUtil.device(withPosition: .back))
rtmpStream.attachAudio(AVCaptureDevice.default(for: .audio))

rtmpConnection.connect("rtmp://192.168.101.12:1935/live")
rtmpStream.publish("livestream")
```

## 十二、常用命令
```
docker ps
docker logs nginx-rtmp-hls
docker stop nginx-rtmp-hls
docker rm nginx-rtmp-hls
```

---
