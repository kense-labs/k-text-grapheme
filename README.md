# k-text-grapheme

K 语言的字素切分库。**实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按 Unicode 16 扩展字素规则分割 UTF-8，输出每个字素起点的字节偏移。

## 使用

```k
import text_grapheme from "kense-labs/k-text-grapheme@main";
```

[实际接口](text_grapheme.k) · [端到端调用示例](tests/e2e.k) · [有限域验证与反例](verification/README.md)

```sh
k run tests/e2e.k
k run verification/model.k
```

验证域为对 CR、LF、ASCII、组合音标的 16 种有序配对核对边界。 [原始设计](DESIGN.md)、[接口提案](API.md)与[验收规划](ACCEPTANCE.md)用于追踪后续工作，未覆盖的能力不计为已实现。
