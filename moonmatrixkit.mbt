///|
pub(all) struct Matrix {
  rows : Int
  cols : Int
  data : Array[Double]
} derive(Debug)

///|
pub(all) struct Vector {
  data : Array[Double]
} derive(Debug)

///|
pub(all) struct PackedRhs {
  rows : Int
  cols : Int
  data : Array[Double]
} derive(Debug)

///|
pub(all) struct Linear2Solution {
  ok : Bool
  x : Double
  y : Double
} derive(Debug)

///|
pub(all) struct GemmConfig {
  block_size : Int
  transpose_rhs : Bool
  algorithm : String
} derive(Debug, Eq)

///|
pub(all) struct GemmReport {
  m : Int
  n : Int
  k : Int
  block_size : Int
  flops : Int
  algorithm : String
  valid : Bool
} derive(Debug, Eq)

///|
pub(all) struct GemmProfile {
  m : Int
  n : Int
  k : Int
  flops : Int
  lhs_reads : Int
  rhs_reads : Int
  result_writes : Int
  packed_rhs : Bool
  algorithm : String
} derive(Debug, Eq)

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
pub fn Matrix::identity(size : Int) -> Matrix {
  let safe_size = normalize_positive(size, 1)
  let matrix = Matrix::zeros(safe_size, safe_size)
  for i = 0; i < safe_size; i = i + 1 {
    matrix.set(i, i, 1.0)
  }
  matrix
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
pub fn Matrix::row(self : Matrix, row : Int) -> Vector {
  let values : Array[Double] = []
  if row < 0 || row >= self.rows {
    return Vector::new(values)
  }
  for col = 0; col < self.cols; col = col + 1 {
    values.push(self.get(row, col))
  }
  Vector::new(values)
}

///|
pub fn Matrix::column(self : Matrix, col : Int) -> Vector {
  let values : Array[Double] = []
  if col < 0 || col >= self.cols {
    return Vector::new(values)
  }
  for row = 0; row < self.rows; row = row + 1 {
    values.push(self.get(row, col))
  }
  Vector::new(values)
}

///|
pub fn Matrix::transpose(self : Matrix) -> Matrix {
  let result = Matrix::zeros(self.cols, self.rows)
  for row = 0; row < self.rows; row = row + 1 {
    for col = 0; col < self.cols; col = col + 1 {
      result.set(col, row, self.get(row, col))
    }
  }
  result
}

///|
pub fn Matrix::add(self : Matrix, other : Matrix) -> Matrix {
  if self.rows != other.rows || self.cols != other.cols {
    return Matrix::zeros(self.rows, self.cols)
  }
  let values : Array[Double] = []
  for i = 0; i < self.data.length(); i = i + 1 {
    values.push(self.data[i] + other.data[i])
  }
  Matrix::new(self.rows, self.cols, values)
}

///|
pub fn Matrix::sub(self : Matrix, other : Matrix) -> Matrix {
  if self.rows != other.rows || self.cols != other.cols {
    return Matrix::zeros(self.rows, self.cols)
  }
  let values : Array[Double] = []
  for i = 0; i < self.data.length(); i = i + 1 {
    values.push(self.data[i] - other.data[i])
  }
  Matrix::new(self.rows, self.cols, values)
}

///|
pub fn Matrix::scale(self : Matrix, factor : Double) -> Matrix {
  let values : Array[Double] = []
  for i = 0; i < self.data.length(); i = i + 1 {
    values.push(self.data[i] * factor)
  }
  Matrix::new(self.rows, self.cols, values)
}

///|
pub fn Matrix::mul(self : Matrix, other : Matrix) -> Matrix {
  if self.cols != other.rows {
    return Matrix::zeros(self.rows, other.cols)
  }
  let result = Matrix::zeros(self.rows, other.cols)
  for row = 0; row < self.rows; row = row + 1 {
    for col = 0; col < other.cols; col = col + 1 {
      let mut total = 0.0
      for k = 0; k < self.cols; k = k + 1 {
        total = total + self.get(row, k) * other.get(k, col)
      }
      result.set(row, col, total)
    }
  }
  result
}

///|
pub fn GemmConfig::new(
  block_size? : Int = 32,
  transpose_rhs? : Bool = true,
  algorithm? : String = "tiled-ikj",
) -> GemmConfig {
  { block_size: normalize_positive(block_size, 32), transpose_rhs, algorithm }
}

///|
pub fn Matrix::gemm_transposed_rhs(self : Matrix, other : Matrix) -> Matrix {
  if self.cols != other.rows {
    return Matrix::zeros(self.rows, other.cols)
  }
  let rhs_t = other.transpose()
  let result = Matrix::zeros(self.rows, other.cols)
  for row = 0; row < self.rows; row = row + 1 {
    let row_base = row * self.cols
    for col = 0; col < other.cols; col = col + 1 {
      let rhs_base = col * rhs_t.cols
      let mut total = 0.0
      for k = 0; k < self.cols; k = k + 1 {
        total = total + self.data[row_base + k] * rhs_t.data[rhs_base + k]
      }
      result.data[row * result.cols + col] = total
    }
  }
  result
}

///|
pub fn Matrix::pack_rhs(self : Matrix) -> PackedRhs {
  let values : Array[Double] = []
  for col = 0; col < self.cols; col = col + 1 {
    for row = 0; row < self.rows; row = row + 1 {
      values.push(self.get(row, col))
    }
  }
  { rows: self.rows, cols: self.cols, data: values }
}

///|
pub fn PackedRhs::get(self : PackedRhs, row : Int, col : Int) -> Double {
  if row >= 0 && row < self.rows && col >= 0 && col < self.cols {
    self.data[col * self.rows + row]
  } else {
    0.0
  }
}

///|
pub fn Matrix::gemm_with_packed_rhs(
  self : Matrix,
  packed : PackedRhs,
) -> Matrix {
  if self.cols != packed.rows {
    return Matrix::zeros(self.rows, packed.cols)
  }
  let result = Matrix::zeros(self.rows, packed.cols)
  for row = 0; row < self.rows; row = row + 1 {
    let a_row = row * self.cols
    for col = 0; col < packed.cols; col = col + 1 {
      let b_col = col * packed.rows
      let mut total = 0.0
      for k = 0; k < self.cols; k = k + 1 {
        total = total + self.data[a_row + k] * packed.data[b_col + k]
      }
      result.data[row * result.cols + col] = total
    }
  }
  result
}

///|
pub fn Matrix::gemm_packed_rhs(self : Matrix, other : Matrix) -> Matrix {
  self.gemm_with_packed_rhs(other.pack_rhs())
}

///|
pub fn Matrix::gemm_tiled(
  self : Matrix,
  other : Matrix,
  block_size? : Int = 32,
) -> Matrix {
  if self.cols != other.rows {
    return Matrix::zeros(self.rows, other.cols)
  }
  let block = normalize_positive(block_size, 32)
  let result = Matrix::zeros(self.rows, other.cols)
  for ii = 0; ii < self.rows; ii = ii + block {
    let i_end = min_int(ii + block, self.rows)
    for kk = 0; kk < self.cols; kk = kk + block {
      let k_end = min_int(kk + block, self.cols)
      for jj = 0; jj < other.cols; jj = jj + block {
        let j_end = min_int(jj + block, other.cols)
        for i = ii; i < i_end; i = i + 1 {
          let a_row = i * self.cols
          let c_row = i * result.cols
          for k = kk; k < k_end; k = k + 1 {
            let aik = self.data[a_row + k]
            let b_row = k * other.cols
            for j = jj; j < j_end; j = j + 1 {
              result.data[c_row + j] = result.data[c_row + j] +
                aik * other.data[b_row + j]
            }
          }
        }
      }
    }
  }
  result
}

///|
pub fn Matrix::gemm(
  self : Matrix,
  other : Matrix,
  config? : GemmConfig = GemmConfig::new(),
) -> Matrix {
  if config.algorithm == "packed-rhs" {
    self.gemm_packed_rhs(other)
  } else if config.algorithm == "transpose-rhs" || config.transpose_rhs {
    self.gemm_transposed_rhs(other)
  } else {
    self.gemm_tiled(other, block_size=config.block_size)
  }
}

///|
pub fn Matrix::gemm_alpha_beta(
  self : Matrix,
  other : Matrix,
  c : Matrix,
  alpha? : Double = 1.0,
  beta? : Double = 0.0,
  config? : GemmConfig = GemmConfig::new(),
) -> Matrix {
  if self.cols != other.rows {
    return Matrix::zeros(self.rows, other.cols)
  }
  let product = self.gemm(other, config~)
  let result = Matrix::zeros(self.rows, other.cols)
  for row = 0; row < result.rows; row = row + 1 {
    for col = 0; col < result.cols; col = col + 1 {
      let prior = if c.rows == result.rows && c.cols == result.cols {
        c.get(row, col)
      } else {
        0.0
      }
      result.set(row, col, alpha * product.get(row, col) + beta * prior)
    }
  }
  result
}

///|
pub fn Matrix::gemm_report(
  self : Matrix,
  other : Matrix,
  config? : GemmConfig = GemmConfig::new(),
) -> GemmReport {
  let valid = self.cols == other.rows
  {
    m: self.rows,
    n: other.cols,
    k: self.cols,
    block_size: config.block_size,
    flops: if valid {
      2 * self.rows * other.cols * self.cols
    } else {
      0
    },
    algorithm: config.algorithm,
    valid,
  }
}

///|
pub fn GemmReport::to_json(self : GemmReport) -> String {
  "{\"m\":\{self.m},\"n\":\{self.n},\"k\":\{self.k},\"block_size\":\{self.block_size},\"flops\":\{self.flops},\"algorithm\":\"\{self.algorithm}\",\"valid\":\{self.valid}}"
}

///|
pub fn Matrix::gemm_profile(
  self : Matrix,
  other : Matrix,
  config? : GemmConfig = GemmConfig::new(),
) -> GemmProfile {
  let valid = self.cols == other.rows
  let packed = config.algorithm == "packed-rhs"
  {
    m: self.rows,
    n: other.cols,
    k: self.cols,
    flops: if valid {
      2 * self.rows * other.cols * self.cols
    } else {
      0
    },
    lhs_reads: if valid {
      self.rows * other.cols * self.cols
    } else {
      0
    },
    rhs_reads: if valid && packed {
      other.rows * other.cols + self.rows * other.cols * self.cols
    } else if valid {
      self.rows * other.cols * self.cols
    } else {
      0
    },
    result_writes: if valid {
      self.rows * other.cols
    } else {
      0
    },
    packed_rhs: packed,
    algorithm: config.algorithm,
  }
}

///|
pub fn GemmProfile::to_json(self : GemmProfile) -> String {
  "{\"m\":\{self.m},\"n\":\{self.n},\"k\":\{self.k},\"flops\":\{self.flops},\"lhs_reads\":\{self.lhs_reads},\"rhs_reads\":\{self.rhs_reads},\"result_writes\":\{self.result_writes},\"packed_rhs\":\{self.packed_rhs},\"algorithm\":\"\{self.algorithm}\"}"
}

///|
pub fn Matrix::mul_vector(self : Matrix, vector : Vector) -> Vector {
  if self.cols != vector.length() {
    return Vector::zeros(self.rows)
  }
  let values : Array[Double] = []
  for row = 0; row < self.rows; row = row + 1 {
    values.push(self.row(row).dot(vector))
  }
  Vector::new(values)
}

///|
pub fn Matrix::diagonal(self : Matrix) -> Vector {
  let len = min_int(self.rows, self.cols)
  let values : Array[Double] = []
  for i = 0; i < len; i = i + 1 {
    values.push(self.get(i, i))
  }
  Vector::new(values)
}

///|
pub fn Matrix::trace(self : Matrix) -> Double {
  let diagonal = self.diagonal()
  let mut total = 0.0
  for i = 0; i < diagonal.length(); i = i + 1 {
    total = total + diagonal.get(i)
  }
  total
}

///|
pub fn Matrix::frobenius_norm(self : Matrix) -> Double {
  let mut total = 0.0
  for i = 0; i < self.data.length(); i = i + 1 {
    total = total + self.data[i] * self.data[i]
  }
  total.sqrt()
}

///|
pub fn Matrix::determinant2(self : Matrix) -> Double {
  if self.rows != 2 || self.cols != 2 {
    return 0.0
  }
  self.get(0, 0) * self.get(1, 1) - self.get(0, 1) * self.get(1, 0)
}

///|
pub fn Matrix::determinant3(self : Matrix) -> Double {
  if self.rows != 3 || self.cols != 3 {
    return 0.0
  }
  let a = self.get(0, 0)
  let b = self.get(0, 1)
  let c = self.get(0, 2)
  let d = self.get(1, 0)
  let e = self.get(1, 1)
  let f = self.get(1, 2)
  let g = self.get(2, 0)
  let h = self.get(2, 1)
  let i = self.get(2, 2)
  a * (e * i - f * h) - b * (d * i - f * g) + c * (d * h - e * g)
}

///|
pub fn Matrix::solve2(self : Matrix, rhs : Vector) -> Linear2Solution {
  if self.rows != 2 || self.cols != 2 || rhs.length() < 2 {
    return { ok: false, x: 0.0, y: 0.0 }
  }
  let det = self.determinant2()
  if det == 0.0 {
    return { ok: false, x: 0.0, y: 0.0 }
  }
  let a = self.get(0, 0)
  let b = self.get(0, 1)
  let c = self.get(1, 0)
  let d = self.get(1, 1)
  let e = rhs.get(0)
  let f = rhs.get(1)
  { ok: true, x: (e * d - b * f) / det, y: (a * f - e * c) / det }
}

///|
pub fn Matrix::to_json(self : Matrix) -> String {
  let buf = StringBuilder()
  buf.write_string("{\"rows\":\{self.rows},\"cols\":\{self.cols},\"data\":[")
  for i = 0; i < self.data.length(); i = i + 1 {
    if i > 0 {
      buf.write_char(',')
    }
    buf.write_string("\{self.data[i]}")
  }
  buf.write_string("]}")
  buf.to_string()
}

///|
pub fn Vector::to_json(self : Vector) -> String {
  let buf = StringBuilder()
  buf.write_string("{\"length\":\{self.length()},\"data\":[")
  for i = 0; i < self.data.length(); i = i + 1 {
    if i > 0 {
      buf.write_char(',')
    }
    buf.write_string("\{self.data[i]}")
  }
  buf.write_string("]}")
  buf.to_string()
}

///|
pub fn Vector::new(data : Array[Double]) -> Vector {
  { data, }
}

///|
pub fn Vector::zeros(length : Int) -> Vector {
  Vector::new(Array::make(normalize_positive(length, 1), 0.0))
}

///|
pub fn Vector::length(self : Vector) -> Int {
  self.data.length()
}

///|
pub fn Vector::get(self : Vector, index : Int) -> Double {
  if index >= 0 && index < self.data.length() {
    self.data[index]
  } else {
    0.0
  }
}

///|
pub fn Vector::dot(self : Vector, other : Vector) -> Double {
  let len = min_int(self.length(), other.length())
  let mut total = 0.0
  for i = 0; i < len; i = i + 1 {
    total = total + self.data[i] * other.data[i]
  }
  total
}

///|
pub fn Vector::norm2(self : Vector) -> Double {
  self.dot(self).sqrt()
}

///|
pub fn Vector::scale(self : Vector, factor : Double) -> Vector {
  let values : Array[Double] = []
  for i = 0; i < self.length(); i = i + 1 {
    values.push(self.data[i] * factor)
  }
  Vector::new(values)
}

///|
pub fn Vector::add(self : Vector, other : Vector) -> Vector {
  let len = min_int(self.length(), other.length())
  let values : Array[Double] = []
  for i = 0; i < len; i = i + 1 {
    values.push(self.data[i] + other.data[i])
  }
  Vector::new(values)
}

///|
fn min_int(a : Int, b : Int) -> Int {
  if a < b {
    a
  } else {
    b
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
