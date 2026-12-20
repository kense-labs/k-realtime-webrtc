# k-realtime-webrtc

K0542 · 实时连接后端 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

WebRTC Offer/Answer 信令状态机（STABLE/HAVE_LOCAL_OFFER/HAVE_REMOTE_OFFER/CLOSED）：防角色冲突（Glare）与合法迁移校验。

## 架构与安装

根门面 [`realtime_webrtc.k`](realtime_webrtc.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import realtime_webrtc;`：

```sh
k add kense-labs/k-realtime-webrtc --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](realtime_webrtc.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：四种信令状态与四种 SDP 事件（本地/远端 Offer/Answer）及礼让（polite）冲突裁决组合。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
