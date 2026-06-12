# Roadmap

## 0.1 GEMM 整改升级

- [x] 朴素矩阵乘法基线
- [x] 右矩阵转置 GEMM
- [x] 分块 GEMM
- [x] GEMM 配置对象
- [x] GEMM 形状和 FLOPs 报告
- [x] CLI GEMM 演示
- [x] 优化内核与基线乘法一致性测试

## 0.2 内核优化

- [ ] RHS block packing
- [ ] 固定小块 micro-kernel
- [ ] block size 参数扫描
- [ ] Wasm / JS / Native 后端性能对比

## 0.3 评测体系

- [ ] benchmark 命令和记录格式
- [ ] 大矩阵随机用例
- [ ] 浮点误差容忍比较
- [ ] GEMM 优化说明白皮书
