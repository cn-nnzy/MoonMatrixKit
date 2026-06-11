///|
fn main {
  let a = @matrix.Matrix::new(2, 2, [2.0, 1.0, 1.0, -1.0])
  let b = @matrix.Matrix::identity(2)
  let product = a.mul(b)
  let solution = a.solve2(@matrix.Vector::new([7.0, 1.0]))
  println(product.to_json())
  println("det=\{a.determinant2()}")
  println("solve_ok=\{solution.ok},x=\{solution.x},y=\{solution.y}")
}
