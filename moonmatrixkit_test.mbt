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
