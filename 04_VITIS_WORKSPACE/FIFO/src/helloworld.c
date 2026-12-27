//
//#include "xparameters.h"
//#include "xil_io.h"
//#include "xil_printf.h"
//#include "xil_types.h"
//
//#define FIFO_BASE       XPAR_FIFO_IP_0_S_AXI_BASEADDR
//
//#define FIFO_DATA       0x00
//#define FIFO_STATUS     0x04
//#define FIFO_LEVEL      0x08
//#define FIFO_THRESHOLD  0x0C
//#define IRQ_ENABLE      0x10
//#define IRQ_STATUS      0x14
//#define FIFO_CTRL       0x18
//
//#define FIFO_FULL       (1U << 0)
//#define FIFO_EMPTY      (1U << 1)
//#define FIFO_OVERFLOW   (1U << 2)
//#define FIFO_UNDERFLOW  (1U << 3)
//
//#define PACK4(a,b,c,d) \
//    (((u32)(a) << 24) | ((u32)(b) << 16) | \
//     ((u32)(c) << 8)  | (u32)(d))
//
//// =================================================
//// DU LIEU KIEM THU FIFO
//// =================================================
//
//static const u32 test_data[6] =
//{
//    PACK4('N','G','U','Y'),
//    PACK4('E','N','V','A'),
//    PACK4('N','L','I','N'),
//    PACK4('D','T','0','7'),
//    PACK4('0','2','3','0'),
//    PACK4('K','M','A','!')
//};
//
//
//volatile u32 dbg_stage = 0;
//
//volatile u32 dbg_status = 0;
//volatile u32 dbg_level = 0;
//volatile u32 dbg_data = 0;
//
//volatile u32 dbg_threshold = 0;
//volatile u32 dbg_irq_enable = 0;
//volatile u32 dbg_irq_status = 0;
//
//volatile u32 dbg_expected = 0;
//volatile u32 dbg_actual = 0;
//volatile u32 dbg_test_ok = 0;
//
//volatile u32 test_pass_count = 0;
//volatile u32 test_fail_count = 0;
//volatile u32 test_result = 0;
//
//
//void print_data_text(u32 data)
//{
//    xil_printf("%c%c%c%c",
//               (char)((data >> 24) & 0xFF),
//               (char)((data >> 16) & 0xFF),
//               (char)((data >> 8) & 0xFF),
//               (char)(data & 0xFF));
//}
//
//
//void check_value(u32 actual, u32 expected)
//{
//    dbg_actual = actual;
//    dbg_expected = expected;
//
//    if (actual == expected)
//    {
//        dbg_test_ok = 1;
//        test_pass_count++;
//
//        xil_printf("  [PASS] Actual = 0x%08X, Expected = 0x%08X\r\n",
//                   actual, expected);
//    }
//    else
//    {
//        dbg_test_ok = 0;
//        test_fail_count++;
//
//        xil_printf("  [FAIL] Actual = 0x%08X, Expected = 0x%08X\r\n",
//                   actual, expected);
//    }
//}
//
//
//void fifo_reset(void)
//{
//    Xil_Out32(FIFO_BASE + FIFO_CTRL, 1);
//}
//
//int main()
//{
//    u32 i;
//
//    test_pass_count = 0;
//    test_fail_count = 0;
//    test_result = 0;
//
//    xil_printf("\r\n");
//    xil_printf("========================================\r\n");
//    xil_printf("          KIEM THU FIFO IP              \r\n");
//    xil_printf("       BO NHO VA CAU TRUC DU LIEU       \r\n");
//    xil_printf("========================================\r\n");
//
//
//    // STAGE 1: RESET VA EMPTY
//
//    fifo_reset();
//
//    dbg_status = Xil_In32(FIFO_BASE + FIFO_STATUS);
//    dbg_level = Xil_In32(FIFO_BASE + FIFO_LEVEL);
//
//    dbg_stage = 1;
//
//    xil_printf("\r\n[STAGE 1] KIEM TRA FIFO EMPTY\r\n");
//
//    xil_printf("STATUS = 0x%08X\r\n", dbg_status);
//    xil_printf("LEVEL  = %lu\r\n", (unsigned long)dbg_level);
//
//    check_value(dbg_status, FIFO_EMPTY);
//    check_value(dbg_level, 0);
//
//    // STAGE 2: GHI 6 DU LIEU
//
//    dbg_stage = 2;
//
//    xil_printf("\r\n[STAGE 2] KIEM TRA GHI DU LIEU\r\n");
//
//    for (i = 0; i < 6; i++)
//    {
//        Xil_Out32(FIFO_BASE + FIFO_DATA, test_data[i]);
//
//        xil_printf("GHI: ");
//        print_data_text(test_data[i]);
//        xil_printf("\r\n");
//    }
//
//    dbg_level = Xil_In32(FIFO_BASE + FIFO_LEVEL);
//
//    xil_printf("SO PHAN TU TRONG FIFO = %lu\r\n",
//               (unsigned long)dbg_level);
//
//    check_value(dbg_level, 6);
//
//    // STAGE 3: DOC 6 DU LIEU - FIFO ORDER
//
//    dbg_stage = 3;
//
//    xil_printf("\r\n[STAGE 3] KIEM TRA DOC DU LIEU FIFO\r\n");
//
//    for (i = 0; i < 6; i++)
//    {
//        dbg_data = Xil_In32(FIFO_BASE + FIFO_DATA);
//
//        xil_printf("DOC: ");
//        print_data_text(dbg_data);
//        xil_printf("\r\n");
//
//        check_value(dbg_data, test_data[i]);
//    }
//
//    dbg_level = Xil_In32(FIFO_BASE + FIFO_LEVEL);
//    dbg_status = Xil_In32(FIFO_BASE + FIFO_STATUS);
//
//    xil_printf("STATUS = 0x%08X\r\n", dbg_status);
//    xil_printf("LEVEL  = %lu\r\n", (unsigned long)dbg_level);
//
//    check_value(dbg_level, 0);
//    check_value(dbg_status, FIFO_EMPTY);
//
//    // STAGE 4: FULL
//
//    fifo_reset();
//
//    dbg_stage = 4;
//
//    xil_printf("\r\n[STAGE 4] KIEM TRA FIFO FULL\r\n");
//    xil_printf("Dang ghi 32 phan tu vao FIFO...\r\n");
//
//    for (i = 0; i < 32; i++)
//    {
//        Xil_Out32(FIFO_BASE + FIFO_DATA, i + 1);
//    }
//
//    dbg_status = Xil_In32(FIFO_BASE + FIFO_STATUS);
//    dbg_level = Xil_In32(FIFO_BASE + FIFO_LEVEL);
//
//    xil_printf("STATUS = 0x%08X\r\n", dbg_status);
//    xil_printf("LEVEL  = %lu\r\n", (unsigned long)dbg_level);
//
//    check_value(dbg_status & FIFO_FULL, FIFO_FULL);
//    check_value(dbg_level, 32);
//
//    // STAGE 5: OVERFLOW
//
//    dbg_stage = 5;
//
//    xil_printf("\r\n[STAGE 5] KIEM TRA FIFO OVERFLOW\r\n");
//    xil_printf("Thu ghi them du lieu khi FIFO da FULL...\r\n");
//
//    Xil_Out32(FIFO_BASE + FIFO_DATA, PACK4('K','M','A','!'));
//
//    dbg_status = Xil_In32(FIFO_BASE + FIFO_STATUS);
//    dbg_level = Xil_In32(FIFO_BASE + FIFO_LEVEL);
//
//    xil_printf("STATUS = 0x%08X\r\n", dbg_status);
//    xil_printf("LEVEL  = %lu\r\n", (unsigned long)dbg_level);
//
//    check_value(dbg_status & FIFO_OVERFLOW, FIFO_OVERFLOW);
//    check_value(dbg_level, 32);
//
//    // STAGE 6: UNDERFLOW
//
//    fifo_reset();
//
//    dbg_stage = 6;
//
//    xil_printf("\r\n[STAGE 6] KIEM TRA FIFO UNDERFLOW\r\n");
//    xil_printf("Thu doc du lieu khi FIFO dang EMPTY...\r\n");
//
//    dbg_data = Xil_In32(FIFO_BASE + FIFO_DATA);
//    dbg_status = Xil_In32(FIFO_BASE + FIFO_STATUS);
//    dbg_level = Xil_In32(FIFO_BASE + FIFO_LEVEL);
//
//    xil_printf("DU LIEU DOC = 0x%08X\r\n", dbg_data);
//    xil_printf("STATUS      = 0x%08X\r\n", dbg_status);
//    xil_printf("LEVEL       = %lu\r\n", (unsigned long)dbg_level);
//
//    check_value(dbg_data, 0);
//    check_value(dbg_status & FIFO_UNDERFLOW, FIFO_UNDERFLOW);
//    check_value(dbg_level, 0);
//
//    // STAGE 7: CHUA DAT NGUONG INTERRUPT
//
//    fifo_reset();
//
//    Xil_Out32(FIFO_BASE + IRQ_STATUS, 1);
//    Xil_Out32(FIFO_BASE + FIFO_THRESHOLD, 8);
//
//    dbg_threshold = Xil_In32(FIFO_BASE + FIFO_THRESHOLD);
//
//    dbg_stage = 7;
//
//    xil_printf("\r\n[STAGE 7] KIEM TRA DUOI NGUONG\r\n");
//
//    check_value(dbg_threshold, 8);
//
//    xil_printf("NGUONG INTERRUPT = %lu\r\n",
//               (unsigned long)dbg_threshold);
//
//    for (i = 0; i < 7; i++)
//    {
//        Xil_Out32(FIFO_BASE + FIFO_DATA, i + 1);
//    }
//
//    dbg_level = Xil_In32(FIFO_BASE + FIFO_LEVEL);
//    dbg_irq_status = Xil_In32(FIFO_BASE + IRQ_STATUS);
//
//    xil_printf("LEVEL      = %lu\r\n", (unsigned long)dbg_level);
//    xil_printf("IRQ_STATUS = %lu\r\n", (unsigned long)dbg_irq_status);
//
//    check_value(dbg_level, 7);
//    check_value(dbg_irq_status & 1U, 0);
//
//    // STAGE 8: DAT NGUONG INTERRUPT
//
//    dbg_stage = 8;
//
//    xil_printf("\r\n[STAGE 8] KIEM TRA DAT NGUONG INTERRUPT\r\n");
//    xil_printf("Ghi phan tu thu 8...\r\n");
//
//    Xil_Out32(FIFO_BASE + FIFO_DATA, 8);
//
//    dbg_level = Xil_In32(FIFO_BASE + FIFO_LEVEL);
//    dbg_irq_status = Xil_In32(FIFO_BASE + IRQ_STATUS);
//
//    xil_printf("LEVEL      = %lu\r\n", (unsigned long)dbg_level);
//    xil_printf("IRQ_STATUS = %lu\r\n", (unsigned long)dbg_irq_status);
//
//    check_value(dbg_level, 8);
//    check_value(dbg_irq_status & 1U, 1);
//
//    // STAGE 9: IRQ ENABLE
//
//    dbg_stage = 9;
//
//    xil_printf("\r\n[STAGE 9] KIEM TRA IRQ ENABLE\r\n");
//
//    Xil_Out32(FIFO_BASE + IRQ_ENABLE, 1);
//
//    dbg_irq_enable = Xil_In32(FIFO_BASE + IRQ_ENABLE);
//
//    xil_printf("IRQ_ENABLE = %lu\r\n",
//               (unsigned long)dbg_irq_enable);
//
//    check_value(dbg_irq_enable & 1U, 1);
//
//    // STAGE 10: IRQ STATUS W1C
//
//    dbg_stage = 10;
//
//    xil_printf("\r\n[STAGE 10] KIEM TRA XOA CO NGAT W1C\r\n");
//
//    Xil_Out32(FIFO_BASE + IRQ_STATUS, 1);
//
//    dbg_irq_status = Xil_In32(FIFO_BASE + IRQ_STATUS);
//
//    xil_printf("IRQ_STATUS SAU KHI XOA = %lu\r\n",
//               (unsigned long)dbg_irq_status);
//
//    check_value(dbg_irq_status & 1U, 0);
//
//    // Tat cho phep ngat
//    Xil_Out32(FIFO_BASE + IRQ_ENABLE, 0);
//
//    dbg_irq_enable = Xil_In32(FIFO_BASE + IRQ_ENABLE);
//
//    xil_printf("IRQ_ENABLE SAU KHI TAT = %lu\r\n",
//               (unsigned long)dbg_irq_enable);
//
//    // TONG KET KIEM THU
//
//    test_result = (test_fail_count == 0) ? 1 : 0;
//
//    dbg_stage = 11;
//
//    xil_printf("\r\n");
//    xil_printf("========================================\r\n");
//    xil_printf("           TONG KET KIEM THU            \r\n");
//    xil_printf("========================================\r\n");
//
//    xil_printf("SO LAN PASS = %lu\r\n",
//               (unsigned long)test_pass_count);
//
//    xil_printf("SO LAN FAIL = %lu\r\n",
//               (unsigned long)test_fail_count);
//
//    if (test_result == 1)
//    {
//        xil_printf("\r\nKET QUA: TAT CA KIEM THU DEU DAT!\r\n");
//    }
//    else
//    {
//        xil_printf("\r\nKET QUA: KIEM THU CO LOI!\r\n");
//    }
//
//    xil_printf("========================================\r\n");
//
//    while (1);
//
//    return 0;
//}
