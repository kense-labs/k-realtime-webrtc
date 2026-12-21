# 有限域契约验证

- 实现提交 `d06bbcc819e423661a592d500ab7bc2192fe4881`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为WebRTC Offer/Answer 信令状态机（STABLE/HAVE_LOCAL_OFFER/HAVE_REMOTE_OFFER/CLOSED）：防角色冲突（Glare）与合法迁移校验。
- [独立判据及枚举](model.k) 生成 32 个观察值，期望为真的有 9 个，为假的有 23 个。
- 输入边界为四种信令状态与四种 SDP 事件（本地/远端 Offer/Answer）及礼让（polite）冲突裁决组合。
- 契约文件 SHA-256 为 `fc80c0b00f2948a44de3785cb85c76339a342d783cdbd4ae0532823f4f126f4e`。

## 结果

```text
states: 63 generated, 32 distinct, 0 left on queue, depth 2
actions (times enabled): Done=31 Evaluate=31
VERDICT: PASS
states: 65 generated, 33 distinct, 0 left on queue, depth 2
actions (times enabled): Done=32 Evaluate=32
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `st.state == 1 && !polite` 改为 `st.state == 1 && polite` 后，第 10 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
