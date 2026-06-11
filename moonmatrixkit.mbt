///|
pub(all) struct Matrix {
  rows : Int
  cols : Int
  data : Array[Double]
} derive(Debug)

///|
pub fn Matrix::new(rows : Int, cols : Int, data : Array[Double]) -> Matrix {
  let safe_rows = normalize_positive(rows, 1)
  let safe_cols = normalize_positive(cols, 1)
  let expected = safe_rows * safe_cols
  if data.length() == expected {
    { rows: safe_rows, cols: safe_cols, data }
  } else {
    { rows: safe_rows, cols: safe_cols, data: Array::make(expected, 0.0) }
  }
}

///|
pub fn Matrix::zeros(rows : Int, cols : Int) -> Matrix {
  let safe_rows = normalize_positive(rows, 1)
  let safe_cols = normalize_positive(cols, 1)
  Matrix::new(safe_rows, safe_cols, Array::make(safe_rows * safe_cols, 0.0))
}

///|
pub fn Matrix::filled(rows : Int, cols : Int, value : Double) -> Matrix {
  let safe_rows = normalize_positive(rows, 1)
  let safe_cols = normalize_positive(cols, 1)
  Matrix::new(safe_rows, safe_cols, Array::make(safe_rows * safe_cols, value))
}

///|
pub fn Matrix::cell_count(self : Matrix) -> Int {
  self.rows * self.cols
}

///|
pub fn Matrix::is_square(self : Matrix) -> Bool {
  self.rows == self.cols
}

///|
fn Matrix::index(self : Matrix, row : Int, col : Int) -> Int {
  row * self.cols + col
}

///|
pub fn Matrix::in_bounds(self : Matrix, row : Int, col : Int) -> Bool {
  row >= 0 && row < self.rows && col >= 0 && col < self.cols
}

///|
pub fn Matrix::get(self : Matrix, row : Int, col : Int) -> Double {
  if self.in_bounds(row, col) {
    self.data[self.index(row, col)]
  } else {
    0.0
  }
}

///|
pub fn Matrix::set(self : Matrix, row : Int, col : Int, value : Double) -> Unit {
  if self.in_bounds(row, col) {
    self.data[self.index(row, col)] = value
  }
}

///|
fn normalize_positive(value : Int, fallback : Int) -> Int {
  if value > 0 {
    value
  } else {
    fallback
  }
}
