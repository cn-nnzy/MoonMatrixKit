///|
fn main {
  let a = @matrix.Matrix::new(3, 4, [
    1.0, 2.0, 3.0, 4.0, 2.0, 0.0, 1.0, 3.0, 5.0, 1.0, 2.0, 1.0,
  ])
  let b = @matrix.Matrix::new(4, 3, [
    1.0, 0.0, 2.0, 3.0, 1.0, 0.0, 2.0, 4.0, 1.0, 0.0, 5.0, 3.0,
  ])
  let config = @matrix.GemmConfig::new(
    block_size=2,
    transpose_rhs=false,
    algorithm="packed-rhs",
  )
  let product = a.gemm(b, config~)
  let c = @matrix.Matrix::filled(3, 3, 1.0)
  let combined = a.gemm_alpha_beta(b, c, alpha=1.0, beta=0.25, config~)
  let report = a.gemm_report(b, config~)
  let profile = a.gemm_profile(b, config~)
  println(report.to_json())
  println(profile.to_json())
  println(product.to_json())
  println(combined.to_json())
  println("check=\{product.get(0, 0)},\{product.get(2, 1)}")
}
