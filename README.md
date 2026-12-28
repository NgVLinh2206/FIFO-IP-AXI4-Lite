# FIFO IP with AXI4-Lite Interface

Dự án thiết kế và tích hợp **FIFO IP tùy chỉnh (32 × 32-bit)** sử dụng giao tiếp **AXI4-Lite**, triển khai trên FPGA **Digilent Arty A7-35T** với bộ xử lý mềm **MicroBlaze**, sử dụng **Xilinx Vivado & Vitis 2022.2**.

- **FIFO Core:** Bộ nhớ FIFO bằng VHDL, hỗ trợ ghi/đọc (kể cả đồng thời), quản lý các trạng thái `FULL`, `EMPTY`, `OVERFLOW` và `UNDERFLOW`.
- **AXI4-Lite Custom IP:** Đóng gói thành IP tùy chỉnh, cung cấp hệ thống thanh ghi để MicroBlaze truy cập và điều khiển.
- **AXI VIP Verification:** Kiểm thử giao tiếp AXI4-Lite bằng AXI VIP trên Vivado — đạt **`18 PASS, 0 FAIL`**.
- **Interrupt:** Ngắt theo ngưỡng cấu hình (mặc định `24`), hỗ trợ xóa cờ bằng `W1C`, kết nối tới MicroBlaze qua `AXI INTC`.
- **Hardware Testing:** Kiểm thử trực tiếp trên Arty A7-35T — đạt **`25 PASS, 0 FAIL`**.

**Video kiểm tra trên FPGA:** [Google Drive]([https://drive.google.com/drive/folders/1n_G827bncIJuESl7cBkz7KnYcLCFHUaW?usp=drive_link](https://drive.google.com/drive/folders/1n_G827bncIJuESl7cBkz7KnYcLCFHUaW?usp=drive_link))

---

## Thông số kỹ thuật

| Thành phần | Thông số |
|---|---|
| Kit FPGA | Digilent Arty A7-35T (`xc7a35ticsg324-1L`) |
| Clock hệ thống | `100 MHz` |
| Dung lượng / Độ rộng FIFO | `32` phần tử × `32 bit` |
| Giao tiếp | AXI4-Lite |
| Bộ xử lý | MicroBlaze |
| Giao tiếp UART | AXI UARTLite (`9600` baud, 8N1) |
| Bộ điều khiển ngắt | AXI Interrupt Controller (`intr[0]`) |
| Công cụ | Vivado & Vitis `2022.2` |
| Ngôn ngữ | VHDL, SystemVerilog, C |

---

## Cấu trúc project

```text
FIFO-IP-AXI4-Lite/
├── 01_FIFO_IP/                  # Thiết kế và mô phỏng FIFO Core
│   └── FIFO_IP/
│       └── FIFO_IP.srcs/
│           ├── sources_1/new/
│           │   └── fifo_core.vhd
│           └── sim_1/new/
│               └── tb_fifo_core.vhd
├── 02_TEST_AXI_VIP/             # Kiểm thử AXI4-Lite bằng AXI VIP
│   └── Test_FIFOip/
│       └── Test_FIFOip.srcs/
│           └── sources_1/
│               ├── bd/design_1/    # Block Design AXI VIP và IP FIFO
│               └── new/
│                   └── tb_fifo_axi_vip.sv
├── 03_VIVADO_MICROBLAZE/        # Tích hợp hệ thống MicroBlaze
│   └── FIFO/
│       ├── FIFO.srcs/
│       │   ├── constrs_1/new/
│       │   │   └── constraints.xdc
│       │   └── sources_1/
│       │       ├── bd/design_1/    # MicroBlaze, FIFO, AXI INTC, UARTLite
│       │       └── imports/
│       │           └── design_1_wrapper.v
│       └── design_1_wrapper.xsa
├── 04_VITIS_WORKSPACE/          # Chương trình kiểm thử phần cứng
│   ├── FIFO/
│   │   └── src/
│   │       ├── helloworld.c      # Test 10 stage chức năng FIFO
│   │       └── isr_test.c        # Test ngắt FIFO qua UARTLite
│   │  
│   └── FIFO_system/                # Cấu hình hệ thống Vitis
└── 05_CUSTOM_IP/                # Custom FIFO IP (IP Repository)
    └── fifo_ip_1_0/
        ├── hdl/
        ├── src/
        ├── drivers/
        ├── example_designs/
        └── component.xml
```

### Các file chính

- `fifo_core.vhd`: Lõi FIFO `32 × 32-bit`, quản lý con trỏ đọc/ghi quay vòng, `level` và các cờ trạng thái.
- `fifo_ip_v1_0.vhd`: Module top-level của Custom IP.
- `fifo_ip_v1_0_S_AXI.vhd`: Giao tiếp AXI4-Lite, bản đồ thanh ghi, FSM đọc FIFO và logic ngắt.
- `tb_fifo_core.vhd`: Testbench kiểm thử lõi FIFO (gồm cả ghi/đọc đồng thời).
- `tb_fifo_axi_vip.sv`: Testbench kiểm thử giao tiếp AXI4-Lite bằng AXI VIP.
- `helloworld.c`: Chương trình kiểm thử chức năng FIFO trên MicroBlaze (`25 PASS, 0 FAIL`).
- `isr_test.c`: Chương trình kiểm thử ngắt theo ngưỡng qua UARTLite.

---

## Bản đồ thanh ghi

Địa chỉ cơ sở: `FIFO_IP = 0x44A00000` | `AXI_INTC = 0x41200000` | `AXI_UARTLite = 0x40600000`.

| Offset | Thanh ghi | Quyền | Reset | Chức năng |
|:---:|---|:---:|:---:|---|
| `0x00` | `FIFO_DATA` | R/W | `0x00000000` | Ghi để PUSH, đọc để POP dữ liệu FIFO |
| `0x04` | `FIFO_STATUS` | RO | `0x00000002` | `[0] FULL`, `[1] EMPTY`, `[2] OVERFLOW`, `[3] UNDERFLOW` |
| `0x08` | `FIFO_LEVEL` | RO | `0x00000000` | `[5:0]` số phần tử hiện có (`0..32`) |
| `0x0C` | `FIFO_THRESHOLD` | R/W | `0x00000018` | `[5:0]` cấu hình ngưỡng ngắt (`1..32`) |
| `0x10` | `IRQ_ENABLE` | R/W | `0x00000000` | `[0]` cho phép phát sinh tín hiệu `irq` |
| `0x14` | `IRQ_STATUS` | R/W1C | `0x00000000` | `[0]` trạng thái ngắt, ghi `1` để xóa |
| `0x18` | `FIFO_CTRL` | WO | `0x00000000` | `[0]` reset phần mềm lõi FIFO (tự xóa về `0`) |

> **Lưu ý:** Reset phần mềm qua `FIFO_CTRL` chỉ reset lõi FIFO, không xóa `FIFO_THRESHOLD`, `IRQ_ENABLE` và `IRQ_STATUS`.

---

## Kết quả kiểm thử

| Bài kiểm thử | File | Kết quả |
|---|---|---|
| FIFO Core Simulation | `tb_fifo_core.vhd` | `ALL TESTS PASSED` (`0` lỗi) |
| AXI VIP Simulation | `tb_fifo_axi_vip.sv` | **`18 PASS, 0 FAIL`** |
| FIFO Hardware Test | `helloworld.c` | **`25 PASS, 0 FAIL`** |
| MicroBlaze Interrupt & UART Test | `isr_test.c` | **PASS** (`IRQ COUNT = 1`, đọc đúng 24 ký tự) |
