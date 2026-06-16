///|
test "matrix stores dimensions and values" {
  let matrix = @moonmatrixkit.Matrix::new(2, 3, [1.0, 2.0, 3.0, 4.0, 5.0, 6.0])
  assert_eq(matrix.rows, 2)
  assert_eq(matrix.cols, 3)
  assert_eq(matrix.cell_count(), 6)
  assert_eq(matrix.get(1, 2), 6.0)
}

///|
test "matrix falls back to zero data when shape mismatches" {
  let matrix = @moonmatrixkit.Matrix::new(2, 2, [1.0])
  assert_eq(matrix.cell_count(), 4)
  assert_eq(matrix.get(0, 0), 0.0)
}

///|
test "matrix set mutates cells in bounds only" {
  let matrix = @moonmatrixkit.Matrix::zeros(2, 2)
  matrix.set(1, 1, 9.0)
  matrix.set(9, 9, 8.0)
  assert_eq(matrix.get(1, 1), 9.0)
  assert_eq(matrix.get(9, 9), 0.0)
}

///|
test "vector dot and norm use shared length" {
  let a = @moonmatrixkit.Vector::new([3.0, 4.0])
  let b = @moonmatrixkit.Vector::new([2.0, 1.0, 99.0])
  assert_eq(a.dot(b), 10.0)
  assert_eq(a.norm2(), 5.0)
}

///|
test "vector scale and add return new vectors" {
  let a = @moonmatrixkit.Vector::new([1.0, 2.0])
  let b = @moonmatrixkit.Vector::new([3.0, 4.0])
  let scaled = a.scale(3.0)
  let sum = a.add(b)
  assert_eq(scaled.get(1), 6.0)
  assert_eq(sum.get(0), 4.0)
  assert_eq(sum.get(1), 6.0)
}

///|
test "identity matrix sets diagonal values" {
  let matrix = @moonmatrixkit.Matrix::identity(3)
  assert_true(matrix.is_square())
  assert_eq(matrix.get(0, 0), 1.0)
  assert_eq(matrix.get(1, 1), 1.0)
  assert_eq(matrix.get(2, 1), 0.0)
}

///|
test "matrix row and column extract vectors" {
  let matrix = @moonmatrixkit.Matrix::new(2, 3, [1.0, 2.0, 3.0, 4.0, 5.0, 6.0])
  let row = matrix.row(1)
  let column = matrix.column(2)
  assert_eq(row.length(), 3)
  assert_eq(row.get(0), 4.0)
  assert_eq(column.length(), 2)
  assert_eq(column.get(1), 6.0)
}

///|
test "matrix transpose swaps shape and cells" {
  let matrix = @moonmatrixkit.Matrix::new(2, 3, [1.0, 2.0, 3.0, 4.0, 5.0, 6.0])
  let transposed = matrix.transpose()
  assert_eq(transposed.rows, 3)
  assert_eq(transposed.cols, 2)
  assert_eq(transposed.get(0, 1), 4.0)
  assert_eq(transposed.get(2, 1), 6.0)
}

///|
test "matrix add subtract and scale cells" {
  let a = @moonmatrixkit.Matrix::new(2, 2, [1.0, 2.0, 3.0, 4.0])
  let b = @moonmatrixkit.Matrix::new(2, 2, [4.0, 3.0, 2.0, 1.0])
  let sum = a.add(b)
  let diff = a.sub(b)
  let scaled = a.scale(2.0)
  assert_eq(sum.get(0, 0), 5.0)
  assert_eq(sum.get(1, 1), 5.0)
  assert_eq(diff.get(0, 0), -3.0)
  assert_eq(scaled.get(1, 0), 6.0)
}

///|
test "matrix multiplication follows linear algebra rules" {
  let a = @moonmatrixkit.Matrix::new(2, 3, [1.0, 2.0, 3.0, 4.0, 5.0, 6.0])
  let b = @moonmatrixkit.Matrix::new(3, 2, [7.0, 8.0, 9.0, 10.0, 11.0, 12.0])
  let product = a.mul(b)
  assert_eq(product.rows, 2)
  assert_eq(product.cols, 2)
  assert_eq(product.get(0, 0), 58.0)
  assert_eq(product.get(1, 1), 154.0)
}

///|
test "gemm transposed rhs matches baseline multiplication" {
  let a = @moonmatrixkit.Matrix::new(2, 3, [1.0, 2.0, 3.0, 4.0, 5.0, 6.0])
  let b = @moonmatrixkit.Matrix::new(3, 2, [7.0, 8.0, 9.0, 10.0, 11.0, 12.0])
  let baseline = a.mul(b)
  let optimized = a.gemm_transposed_rhs(b)
  assert_eq(optimized.rows, baseline.rows)
  assert_eq(optimized.cols, baseline.cols)
  assert_eq(optimized.get(0, 0), baseline.get(0, 0))
  assert_eq(optimized.get(1, 1), baseline.get(1, 1))
}

///|
test "tiled gemm matches baseline on rectangular matrices" {
  let a = @moonmatrixkit.Matrix::new(3, 4, [
    1.0, 2.0, 3.0, 4.0, 2.0, 0.0, 1.0, 3.0, 5.0, 1.0, 2.0, 1.0,
  ])
  let b = @moonmatrixkit.Matrix::new(4, 3, [
    1.0, 0.0, 2.0, 3.0, 1.0, 0.0, 2.0, 4.0, 1.0, 0.0, 5.0, 3.0,
  ])
  let baseline = a.mul(b)
  let tiled = a.gemm_tiled(b, block_size=2)
  assert_eq(tiled.rows, 3)
  assert_eq(tiled.cols, 3)
  assert_eq(tiled.get(0, 0), baseline.get(0, 0))
  assert_eq(tiled.get(1, 2), baseline.get(1, 2))
  assert_eq(tiled.get(2, 1), baseline.get(2, 1))
}

///|
test "packed rhs gemm matches baseline and exposes packed layout" {
  let a = @moonmatrixkit.Matrix::new(2, 3, [1.0, 2.0, 3.0, 4.0, 5.0, 6.0])
  let b = @moonmatrixkit.Matrix::new(3, 2, [7.0, 8.0, 9.0, 10.0, 11.0, 12.0])
  let packed = b.pack_rhs()
  let baseline = a.mul(b)
  let optimized = a.gemm_with_packed_rhs(packed)
  assert_eq(packed.rows, 3)
  assert_eq(packed.cols, 2)
  assert_eq(packed.get(0, 0), 7.0)
  assert_eq(packed.get(2, 1), 12.0)
  assert_eq(optimized.get(0, 0), baseline.get(0, 0))
  assert_eq(optimized.get(1, 1), baseline.get(1, 1))
}

///|
test "gemm alpha beta combines product and existing c matrix" {
  let a = @moonmatrixkit.Matrix::new(2, 2, [1.0, 2.0, 3.0, 4.0])
  let b = @moonmatrixkit.Matrix::new(2, 2, [5.0, 6.0, 7.0, 8.0])
  let c = @moonmatrixkit.Matrix::filled(2, 2, 10.0)
  let config = @moonmatrixkit.GemmConfig::new(algorithm="packed-rhs")
  let result = a.gemm_alpha_beta(b, c, alpha=2.0, beta=0.5, config~)
  assert_eq(result.get(0, 0), 43.0)
  assert_eq(result.get(1, 1), 105.0)
}

///|
test "gemm report exposes operation shape and estimated flops" {
  let a = @moonmatrixkit.Matrix::zeros(4, 8)
  let b = @moonmatrixkit.Matrix::zeros(8, 5)
  let config = @moonmatrixkit.GemmConfig::new(block_size=4, transpose_rhs=false)
  let report = a.gemm_report(b, config~)
  assert_true(report.valid)
  assert_eq(report.m, 4)
  assert_eq(report.n, 5)
  assert_eq(report.k, 8)
  assert_eq(report.flops, 320)
  assert_true(report.to_json().contains("\"algorithm\":\"tiled-ikj\""))
}

///|
test "gemm profile explains packed rhs workload" {
  let a = @moonmatrixkit.Matrix::zeros(4, 8)
  let b = @moonmatrixkit.Matrix::zeros(8, 5)
  let config = @moonmatrixkit.GemmConfig::new(algorithm="packed-rhs")
  let profile = a.gemm_profile(b, config~)
  assert_eq(profile.flops, 320)
  assert_eq(profile.lhs_reads, 160)
  assert_eq(profile.rhs_reads, 200)
  assert_eq(profile.result_writes, 20)
  assert_true(profile.packed_rhs)
  assert_true(profile.to_json().contains("\"packed_rhs\":true"))
}

///|
test "matrix vector multiplication returns vector" {
  let matrix = @moonmatrixkit.Matrix::new(2, 2, [2.0, 0.0, 1.0, 3.0])
  let vector = @moonmatrixkit.Vector::new([4.0, 5.0])
  let result = matrix.mul_vector(vector)
  assert_eq(result.length(), 2)
  assert_eq(result.get(0), 8.0)
  assert_eq(result.get(1), 19.0)
}

///|
test "matrix diagonal trace and frobenius norm" {
  let matrix = @moonmatrixkit.Matrix::new(2, 3, [1.0, 1.0, 3.0, 3.0, 4.0, 0.0])
  let diagonal = matrix.diagonal()
  assert_eq(diagonal.length(), 2)
  assert_eq(diagonal.get(0), 1.0)
  assert_eq(diagonal.get(1), 4.0)
  assert_eq(matrix.trace(), 5.0)
  assert_eq(matrix.frobenius_norm(), 6.0)
}

///|
test "determinant2 computes two by two determinant" {
  let matrix = @moonmatrixkit.Matrix::new(2, 2, [4.0, 6.0, 3.0, 8.0])
  assert_eq(matrix.determinant2(), 14.0)
}

///|
test "determinant3 computes three by three determinant" {
  let matrix = @moonmatrixkit.Matrix::new(3, 3, [
    6.0, 1.0, 1.0, 4.0, -2.0, 5.0, 2.0, 8.0, 7.0,
  ])
  assert_eq(matrix.determinant3(), -306.0)
}

///|
test "solve2 solves two variable linear system" {
  let matrix = @moonmatrixkit.Matrix::new(2, 2, [2.0, 1.0, 1.0, -1.0])
  let rhs = @moonmatrixkit.Vector::new([7.0, 1.0])
  let solution = matrix.solve2(rhs)
  assert_true(solution.ok)
  assert_eq(solution.x, 2.6666666666666665)
  assert_eq(solution.y, 1.6666666666666667)
}

///|
test "solve2 reports singular system" {
  let matrix = @moonmatrixkit.Matrix::new(2, 2, [1.0, 2.0, 2.0, 4.0])
  let solution = matrix.solve2(@moonmatrixkit.Vector::new([3.0, 6.0]))
  assert_false(solution.ok)
}

///|
test "matrix and vector export stable json" {
  let matrix = @moonmatrixkit.Matrix::new(1, 2, [3.0, 4.0])
  let vector = @moonmatrixkit.Vector::new([5.0, 6.0])
  assert_true(matrix.to_json().contains("\"rows\":1"))
  assert_true(matrix.to_json().contains("\"data\":[3,4]"))
  assert_true(vector.to_json().contains("\"length\":2"))
}
