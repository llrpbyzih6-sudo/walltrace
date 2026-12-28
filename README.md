# Walltrace

[![CI](https://github.com/llrpbyzih6-sudo/walltrace/actions/workflows/stable_check.yml/badge.svg)](https://github.com/llrpbyzih6-sudo/walltrace/actions/workflows/stable_check.yml)

用于检查 1∶1 拼接大屏的 MoonBit 库，另附可离线运行的中文示例。输入一份由整数矩形组成的映射表，分别检查源画布和输出屏幕，并按输入序号报告取样偏移。

**试验版本**。适用于每个像素应恰好显示一次、取样坐标应等于输出坐标的场景。旋转、镜像、缩放、刻意留白和多屏复制不适用。本工具只核对坐标表，无法检测真实接线或硬件故障。

## 从源码运行

用 [MoonBit 工具链](https://www.moonbitlang.com/download/) 运行。已在 Windows 上使用 moon 0.1.20261218 和 moonc 1.0.0-rc3 验证。无需第三方 MoonBit 包。

```sh
moon check --deny-warn
moon test --target wasm-gc
moon test --target js
moon run cmd/main --target wasm-gc
```

最后一条命令演示两块屏的取样坐标互换。两个画布均有 2,073,600 个像素仅被覆盖一次，但两块屏的水平取样分别偏移 960 和 −960 像素。

## 打开可交互示例

使用 Node.js 22 或更新版本。以下命令会在本机生成单文件网页，双击 `_build/Walltrace.html` 打开。页面不访问网络。

```sh
moon build --release --target js
node demo/build.cjs
```

默认例子把右侧两块屏各左移 1 像素。先把 B 的输出 X 从 959 改为 960，再把 D 的输出 X 改为 960。缺口和重叠应同时从 1,080 降至 540，最后归零。点击“导出 JSON”可保存原始输入和检测结果。

## 数据约定

- 左上角为原点。矩形使用左闭右开、上闭下开的坐标。相邻屏共享边界不会算作重叠。
- `audit(width, height, panels, limit~)` 检查单平面。可省略样本上限，默认 128。面积统计限制在画布内，`outside` 单独列出越界的输入索引。
- `inspect_wall(width, height, tiles)` 返回两份独立的覆盖报告。每块屏的输入和输出矩形等大，`dx` 与 `dy` 等于取样坐标减去输出坐标。
- `missing`、`single`、`multiple` 依次计数覆盖 0、1、至少 2 次的像素。三层叠放时只计一次。三项之和总是等于画布面积。面积内部使用 Int64，JSON 中为十进制字符串。
- `regions` 记录有异常的基本矩形和覆盖它的输入索引。空列表表示空白。矩形按 X 再按 Y 排列，不合并相邻区域。`truncated` 为真时仅省略后续区域，面积统计依然完整。
- 宽、高取 1 至 1,000,000，坐标绝对值不超过 1,000,000。一次最多 256 块屏，单平面的报告样本上限可设为 0 至 1,024。参数不合法时库抛出 `InvalidMap`。

### JavaScript 调用

生成 JS 后可在仓库根目录运行以下 CommonJS 代码。输入按 `[画布宽, 画布高, [[取样X, 取样Y, 输出X, 输出Y, 宽, 高], ...]]` 排列。桥接函数接收 JSON 文本并返回 JSON 文本，格式或参数错误时返回字符串 `null`，输入长度上限为 65,536。

```js
const { probe } = require('./_build/js/release/build/bridge/bridge.js')
const raw = [4, 2, [[0, 0, 0, 0, 2, 2], [2, 0, 1, 0, 2, 2]]]
const report = JSON.parse(probe(JSON.stringify(raw)))
console.log(report.wall.missing, report.wall.multiple) // 2 2
```

## 实现与验证

沿全部屏块的水平坐标边界划分竖条。每一条只收集仍有交集的屏块的纵坐标边界。每个所得小矩形内部没有新的边界，所以测左上角一个像素就能确定整个矩形的归属。按矩形面积累加即可，无需分配与分辨率等大的位图。最坏时间复杂度为 O(n³)，内存为 O(n + n × k)，其中 n 为屏数，k 为保留的区域上限。

`oracle_test.mbt` 独立地逐像素验证 2 × 2 画布上的 20,736 组有序矩形对。坐标各取 −1 到 2，宽高各取 1 到 3，每个矩形有 144 种选择。测试同时检查面积和每个异常位置的覆盖者，另有大画布、裁剪、三屏叠放和无效输入用例。

## 来源与许可

Apache-2.0，见 [LICENSE](LICENSE)。使用 MoonBit 官方项目模板初始化。算法、测试和演示使用 OpenAI Codex 辅助编写，示例为合成坐标。未复制其他布局项目的实现，不包含厂商配置或真实客户数据。
