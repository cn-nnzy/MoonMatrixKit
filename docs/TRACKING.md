# MoonMatrixKit 公开项目追踪

## 初审反馈整改

初审反馈认为项目主题过于简单和窄小，并指出 MoonBit 生态中已有数学相关库；如果继续做矩阵计算，需要体现特色和工作量，例如高效 GEMM 算法。

本轮整改将项目重点从“通用矩阵基础库”调整为“GEMM 内核优化与矩阵计算基础库”，围绕矩阵乘法核心算子补充可验证的优化内核和文档。

## 已完成整改

- 增加 `GemmConfig`，统一管理 block size、RHS 转置策略和算法名称。
- 增加 `GemmReport`，输出 `m / n / k`、估算 FLOPs、block size 和合法性。
- 增加 `gemm_transposed_rhs`，通过右矩阵转置改善列向访问。
- 增加 `gemm_tiled`，通过分块循环提升局部性。
- 更新 CLI，将默认演示改为 GEMM 报告和分块乘法结果。
- 增加 `docs/GEMM_DESIGN.md`，解释 GEMM 整改原因、内核结构和后续优化方向。
- 修复 GitHub Actions 中不可解析的 MoonBit 安装 Action。

## 后续任务建议

- 增加 RHS block packing。
- 增加固定小块 micro-kernel。
- 增加 block size 参数扫描。
- 增加 Wasm / JS / Native 后端性能对比。
- 增加 benchmark 结果文档。
