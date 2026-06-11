# Linear System Example

二元线性方程：

```text
2x + y = 7
x - y = 1
```

MoonMatrixKit 写法：

```moonbit
let matrix = @moonmatrixkit.Matrix::new(2, 2, [2.0, 1.0, 1.0, -1.0])
let rhs = @moonmatrixkit.Vector::new([7.0, 1.0])
let solution = matrix.solve2(rhs)
```

结果：

```text
x = 2.6666666666666665
y = 1.6666666666666667
```
