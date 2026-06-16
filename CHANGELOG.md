# Changelog

## 0.1.2 - 2026-06-16

- 增加 `PackedRhs` 与 `gemm_packed_rhs`，显式支持 RHS packing GEMM 路径。
- 增加 `gemm_alpha_beta`，支持 `C = alpha * A * B + beta * C` 形式。
- 增加 `GemmProfile`，输出 FLOPs、访存次数估算和 packed RHS 标记。
- 更新 CLI、README 和 GEMM 设计说明，强化“高效 GEMM 内核”整改方向。

## 0.1.1 - 2026-06-12

- 根据初审意见，将项目定位从通用矩阵基础库升级为 GEMM 内核优化实验库。
- 增加 `GemmConfig` 和 `GemmReport`。
- 增加 `gemm_transposed_rhs`，优化右矩阵列向访问。
- 增加 `gemm_tiled`，支持分块矩阵乘法。
- 更新 CLI，输出 GEMM 形状、FLOPs 和优化乘法结果。
- 修复 GitHub Actions 的 MoonBit 安装步骤。

## 0.1.0 - 2026-06-11

- 初始化 MoonMatrixKit 项目结构。
- 添加 Matrix、Vector、Linear2Solution 数据模型。
- 添加矩阵构造、索引、行列提取、转置和单位矩阵。
- 添加向量点积、二范数、缩放和加法。
- 添加矩阵加减、数乘、朴素矩阵乘法和矩阵向量乘法。
- 添加 trace、Frobenius norm、二阶 / 三阶行列式。
- 添加二元线性方程组求解、JSON 导出、CLI 演示、测试和 CI。
