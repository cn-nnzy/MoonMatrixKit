# MoonMatrixKit

MoonMatrixKit 是一个面向 MoonBit 的 GEMM 内核优化与矩阵计算基础库。

项目不再定位为泛泛的线性代数入门库，而是围绕矩阵乘法这一科学计算核心算子展开：提供基准乘法、右矩阵转置优化、RHS packing、分块 GEMM、alpha/beta 累加形式、GEMM 形状报告和访存估算，目标是在 MoonBit 生态中探索可移植、可解释、可测试的矩阵乘法内核。

## 特色定位

- GEMM 专项：围绕 `C = A * B` 的通用矩阵乘法设计接口和测试。
- 访存优化：提供 `gemm_transposed_rhs`，将右矩阵转置后进行连续读取，减少列向访问。
- 显式 packing：提供 `PackedRhs` 与 `gemm_packed_rhs`，把 RHS 按列打包为连续布局。
- 分块优化：提供 `gemm_tiled`，按 `ii / kk / jj` 分块遍历，提高局部性。
- BLAS 形态：提供 `gemm_alpha_beta`，支持 `C = alpha * A * B + beta * C`。
- 可解释报告：`gemm_report` 与 `gemm_profile` 输出形状、block size、FLOPs、访存估算和算法名。
- 可回归验证：优化内核和朴素乘法结果逐项对齐，当前测试覆盖 23 个用例。

## 当前能力

- Matrix / Vector 数据模型，支持安全构造、行列访问、转置、加减、数乘。
- 朴素矩阵乘法 `mul` 和矩阵向量乘法。
- GEMM 优化接口：`gemm_transposed_rhs`、`gemm_packed_rhs`、`gemm_tiled`、`gemm_alpha_beta`、`gemm`。
- GEMM 配置与报告：`GemmConfig`、`GemmReport`、`GemmProfile`。
- trace、Frobenius norm、二阶 / 三阶行列式、小规模线性方程求解。
- JSON 导出、CLI 演示、CI、Issue 模板和 PR 模板。

## 快速示例

```moonbit nocheck
///|
let a = @moonmatrixkit.Matrix::new(3, 4, [
  1.0, 2.0, 3.0, 4.0, 2.0, 0.0, 1.0, 3.0, 5.0, 1.0, 2.0, 1.0,
])

///|
let b = @moonmatrixkit.Matrix::new(4, 3, [
  1.0, 0.0, 2.0, 3.0, 1.0, 0.0, 2.0, 4.0, 1.0, 0.0, 5.0, 3.0,
])

///|
let config = @moonmatrixkit.GemmConfig::new(algorithm="packed-rhs")

///|
let product = a.gemm(b, config~)

///|
let profile = a.gemm_profile(b, config~)
```

运行：

```bash
moon test
moon run cmd/main
```

## 后续优化方向

- 增加 micro-kernel 形态的固定小块计算。
- 增加 benchmark 数据，记录不同矩阵规模和 block size 的性能。
- 探索 MoonBit Wasm / JS / Native 后端下的 GEMM 性能差异。
