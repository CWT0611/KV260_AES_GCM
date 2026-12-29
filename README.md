# KV260 AES-128-GCM Hardware Encryption IP & System Integration

本專案為針對 **Xilinx Kria KV260 SOM (`xck26-sfvc784-2LV-c`)** 所設計與驗證之 **AES-128-GCM** 硬體加密加速器，完整涵蓋：
1. **Vitis HLS (`2026.1`)**：C++ 高階合成（GCTR + GHASH Dataflow）、C/RTL 協同模擬與 IP 封裝（`user.org:hls:test:1.0`）。
2. **Vivado (`2026.1`) 單一 IP 驗證**：SystemVerilog Testbench（4 組 NIST SP 800-38D 標準測試向量）、XSIM 波形分析與 Out-of-Context 合成評估。
3. **KV260 完整系統實作與 Bitstream**：Zynq UltraScale+ MPSoC + AXI SmartConnect + 7× AXI4-Stream FIFO + 3× Subset Converter 整合佈線與 `.bit` / `.hwh` 產出。

---

## 目錄結構

```text
KV260-AES128-GCM/
├── hls/                    # Vitis HLS C++ 原始碼、xf_security 標頭檔與 C-Sim Testbench
├── ip_repo/                # Vivado 封裝 IP (user.org:hls:test:1.0, component.xml + RTL)
├── vivado/
│   ├── bd/                 # KV260 Block Design (kv260_sys.bd, kv260_sys_wrapper.v)
│   ├── scripts/            # Vivado 建置、XSIM 模擬與 OOC 合成 Tcl 腳本
│   ├── sim/                # SystemVerilog Testbench (tb_aes128_gcm.sv) 與波形設定
│   ├── constraints/        # 100 MHz OOC 時序約束 (kv260_ooc.xdc)
│   └── reports/            # OOC 合成報告與 impl/ 全系統 Post-Route 實作報告
├── bitstream/              # KV260 實機燒錄檔 (aes_gcm.bit, aes_gcm.hwh)
└── docs/                   # 完整簡報 (.pdf/.pptx) 與高解析架構／波形圖表
```

---

## IP 內部架構方塊圖

![IP Block Diagram](docs/figures/fig_block_diagram.png)

- **控制介面**：`s_axi_control`（AXI4-Lite, `ap_ctrl_chain`, `interrupt`）
- **雙引擎 Dataflow**：`aesGctrEncrypt_128u_U0`（AES-128 金鑰擴展 + CTR 加密）與 `genGMAC_U0`（GF(2¹²⁸) GHASH 標籤運算），透過 5 組深度 32 的 LUTRAM FIFO 並行運作。

---

## Vivado XSIM 功能驗證（4/4 NIST Vectors PASS）

使用 `vivado/sim/tb_aes128_gcm.sv` 驅動 `100 MHz` 時脈、`s_axi_control` 與 7 路輸入 / 4 路輸出 AXI4-Stream，驗證 4 組測試向量全數通過（`0 errors`，批次總耗時 `631 cycles` = `6.31 us @ 100 MHz`）：

| 測試案例 | Plaintext | AAD | 實測 Authentication Tag (Big-Endian) | 完成 Cycle | 結果 |
| --- | :---: | :---: | --- | :---: | :---: |
| `TC0_128b_PT_128b_AAD` | 16 B | 16 B | `803a17709e281bcbd7e920f13cf41505` | 192 (+177) | **PASS** |
| `TC1_NIST_TC2_ZeroVec` | 16 B | 0 B | `ab6e47d42cec13bdf53a67b21257bddf` | 331 (+139) | **PASS** |
| `TC2_NIST_TC3_64B_PT` | 64 B | 0 B | `4d5c2af327cd64a62cf35abd2ba6fab4` | 473 (+142) | **PASS** |
| `TC3_NIST_TC4_Partial` | 60 B | 20 B | `5bc94fbc3221a5db94fae95ae7121a47` | 615 (+142) | **PASS** |

![XSIM Overview Waveform](docs/figures/wave_01_overview.png)

---

## 資源、時序與功耗評估（KV260 `xck26-sfvc784-2LV-c`）

| 指標 | 單一 IP（OOC 合成） | 完整 KV260 系統（Post-Route 實作） |
| --- | :---: | :---: |
| **CLB LUTs** | `24,023` (`20.51%`) | `48,692` (`41.57%`) |
| **CLB Registers (FF)** | `24,214` (`10.34%`) | `56,089` (`23.95%`) |
| **Block RAM Tile** | `0` (`0.00%`) | `22` (`15.28%`) |
| **DSP Blocks** | `0` (`0.00%`) | `0` (`0.00%`) |
| **WNS @ 100 MHz** | `+6.540 ns` (`0` failing) | `+1.306 ns` (`0` failing) |
| **預估總功耗 / 結溫** | `0.501 W` / `26.2 °C` | `3.221 W` (PS `2.417 W` + PL `0.501 W`) / `32.5 °C` |

---

## 相關文件與簡報

- 完整簡報：[kv260_aes128_gcm_report.pdf](docs/kv260_aes128_gcm_report.pdf) ｜ [kv260_aes128_gcm_report.pptx](docs/kv260_aes128_gcm_report.pptx)
- 波形圖集：[總覽波形](docs/figures/wave_01_overview.png) ｜ [內部 FSM](docs/figures/wave_02_internal_fsm.png) ｜ [AXI4-Stream 握手](docs/figures/wave_03_axis_handshake.png) ｜ [Tag 與完成旗標](docs/figures/wave_04_tag_done.png)

---

## 參考來源與授權（References）

- HLS 加密核心演算法與 `xf_security` 標頭檔源自 Xilinx 官方開源專案（Apache-2.0 License）：
  - [Xilinx Vitis_Libraries - security/L1/include/xf_security](https://github.com/Xilinx/Vitis_Libraries/tree/main/security/L1/include/xf_security)
