# Changelog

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
