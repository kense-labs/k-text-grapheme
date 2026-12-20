# k-text-grapheme

K0024 · 字素切分 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按 Unicode 16 扩展字素规则分割 UTF-8，输出每个字素起点的字节偏移。

## 架构与安装

根门面 [`text_grapheme.k`](text_grapheme.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import text_grapheme;`：

```sh
k add kense-labs/k-text-grapheme --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](text_grapheme.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：对 CR、LF、ASCII、组合音标的 16 种有序配对核对边界。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
