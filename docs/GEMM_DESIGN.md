# MoonMatrixKit GEMM Design Notes

MoonMatrixKit 的整改重点是 GEMM，也就是通用矩阵乘法 `C = A * B`。

## 为什么选择 GEMM

GEMM 是科学计算、图形变换、机器学习和数值计算中的核心算子。评审反馈指出普通矩阵库过于窄小，因此项目转向更有工作量的矩阵乘法内核优化。

## 当前内核

- `mul`：朴素 `row / col / k` 三重循环，作为正确性基线。
- `gemm_transposed_rhs`：先转置右矩阵，把原本跨行访问的列读取变成连续行读取。
- `gemm_tiled`：使用 `ii / kk / jj` 分块，让 A、B、C 的局部数据在内层循环中重复利用。

## 可解释性

`GemmReport` 记录：

- `m`：左矩阵行数
- `n`：右矩阵列数
- `k`：共享维度
- `block_size`：分块大小
- `flops`：估算浮点操作数，按 `2 * m * n * k` 计算
- `algorithm`：当前内核名称

## 后续工作

后续会继续推进 RHS packing、micro-kernel、block size 参数扫描和跨后端 benchmark。
