# k-identity-webauthn

K0491 · 通行密钥服务 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

WebAuthn/FIDO2 通行密钥认证校验：验证挑战码、RP ID、UP/UV 标志位及严格递增 signCount 克隆检测。

## 架构与安装

根门面 [`identity_webauthn.k`](identity_webauthn.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import identity_webauthn;`：

```sh
k add kense-labs/k-identity-webauthn --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](identity_webauthn.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：挑战匹配、RP ID 匹配、UP/UV 要求与 signCount 单调递增/克隆回退组合。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
