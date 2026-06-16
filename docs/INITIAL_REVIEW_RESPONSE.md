# MoonMatrixKit 初审整改说明

## 初审意见

初审意见指出：申报主题过于简单和窄小，MoonBit 生态中已经有不少数学相关库；如果继续做矩阵计算，需要体现特色和工作量，例如是否实现了极高效的 GEMM 算法。

## 整改方向

MoonMatrixKit 已从“轻量线性代数与矩阵计算基础库”调整为“GEMM 内核优化与矩阵计算基础库”。项目核心不再是简单覆盖矩阵加减乘除，而是围绕通用矩阵乘法 `C = A * B` 展开。

## 已完成工作

- 新增 `gemm_transposed_rhs`：通过转置右矩阵，将原本按列跨行访问的读取转化为连续读取。
- 新增 `PackedRhs` 与 `gemm_packed_rhs`：显式打包右矩阵，形成更接近高性能 GEMM 的数据布局准备阶段。
- 新增 `gemm_tiled`：采用 `ii / kk / jj` 分块循环，提升矩阵乘法中的数据局部性。
- 新增 `gemm_alpha_beta`：支持 `C = alpha * A * B + beta * C`，向 BLAS GEMM 常见接口靠拢。
- 新增 `GemmConfig`：记录 block size、RHS 转置策略和算法名称。
- 新增 `GemmReport`：输出矩阵乘法形状、估算 FLOPs、block size 和合法性。
- 新增 `GemmProfile`：输出 FLOPs、lhs/rhs/result 访存估算和 packed RHS 标记。
- 新增 GEMM 一致性测试：转置 RHS 内核、分块内核均与朴素乘法结果对齐。
- 更新 CLI：默认输出 GEMM 报告和分块乘法结果。
- 更新 README、ROADMAP、CHANGELOG 和 `docs/GEMM_DESIGN.md`。

## 后续计划

- 实现固定小块 micro-kernel，沉淀更清晰的内核结构。
- 增加 benchmark 命令，比较朴素乘法、转置 RHS 和分块 GEMM。
- 记录 MoonBit Wasm、JS、Native 后端下的 GEMM 性能差异。

## 当前验证

- 测试数：23 个，全部通过。
- 本地验证：`moon fmt --check`、`moon test`、`moon run cmd/main` 均通过。
