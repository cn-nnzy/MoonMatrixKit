# MoonMatrixKit

MoonMatrixKit 是一个面向 MoonBit 的轻量线性代数与矩阵计算基础库。

项目方向和前面的 MoonNavKit、MoonSketchKit、MoonLexKit、MoonChartKit、MoonSignalKit 都不同。它聚焦矩阵、向量、线性代数基础运算、二维/三维小规模求解和可嵌入数值计算工具，适合教学算法、图形变换、数据处理、优化算法和科学计算入门场景。

GitHub 仓库地址：[cn-nnzy/MoonMatrixKit](https://github.com/cn-nnzy/MoonMatrixKit)。

## 当前能力

- 矩阵模型：安全构造、零矩阵、填充值矩阵、单位矩阵
- 单元访问：越界安全 `get`、可变 `set`
- 向量模型：点积、二范数、缩放、加法
- 矩阵结构：行向量、列向量、转置、对角线
- 基础运算：矩阵加法、减法、数乘、矩阵乘法、矩阵向量乘法
- 矩阵分析：trace、Frobenius norm、二阶/三阶行列式
- 小规模求解：二元线性方程组 `solve2`
- 报告输出：矩阵与向量 JSON
- CLI 演示：`moon run cmd/main`

## 快速开始

```bash
moon test
moon run cmd/main
```

```moonbit
let a = @moonmatrixkit.Matrix::new(2, 2, [2.0, 1.0, 1.0, -1.0])
let b = @moonmatrixkit.Matrix::identity(2)
let product = a.mul(b)
let solution = a.solve2(@moonmatrixkit.Vector::new([7.0, 1.0]))
```

## 设计原则

- 后端中立：核心库不依赖文件系统、浏览器或平台 IO
- 小而完整：优先覆盖教学、工具、图形和轻量数值计算常用能力
- 行为稳定：维度不匹配和越界访问都有明确返回策略
- 可追踪开发：提交记录、Issue、PR、CHANGELOG 和 CI 围绕公开仓库维护
