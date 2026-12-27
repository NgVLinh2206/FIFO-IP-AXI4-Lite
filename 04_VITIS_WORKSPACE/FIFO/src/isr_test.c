
#include "xparameters.h"
#include "xil_io.h"
#include "xil_printf.h"
#include "xil_exception.h"
#include "xintc.h"
#include "xuartlite_l.h"

/* FIFO registers */
#define FIFO_BASE       XPAR_FIFO_IP_0_S_AXI_BASEADDR

#define REG_DATA        0x00
#define REG_LEVEL       0x08
#define REG_THRESHOLD   0x0C
#define REG_IRQ_ENABLE  0x10
#define REG_IRQ_STATUS  0x14
#define REG_FIFO_CTRL   0x18

/* AXI UARTLite */
#if defined(XPAR_AXI_UARTLITE_0_BASEADDR)
    #define UART_BASE XPAR_AXI_UARTLITE_0_BASEADDR
#elif defined(XPAR_UARTLITE_0_BASEADDR)
    #define UART_BASE XPAR_UARTLITE_0_BASEADDR
#else
    #error "Khong tim thay UARTLite BASEADDR trong xparameters.h"
#endif

/* Interrupt configuration */
#define INTC_DEVICE_ID  XPAR_INTC_0_DEVICE_ID
#define FIFO_IRQ_ID     XPAR_INTC_0_FIFO_IP_0_VEC_ID

#define THRESHOLD       24
#define IRQ_MASK        0x01

XIntc Intc;

volatile int irq_count = 0;

/* Interrupt Service Routine */
void FIFO_ISR(void *CallbackRef)
{
    u32 irq_status;

    irq_status = Xil_In32(FIFO_BASE + REG_IRQ_STATUS);

    if (irq_status & IRQ_MASK)
    {
        Xil_Out32(FIFO_BASE + REG_IRQ_STATUS, IRQ_MASK);
        irq_count++;
    }
}


int main(void)
{
    int Status;
    int count = 0;
    char data;

    xil_printf("\r\n===== FIFO UART INTERRUPT TEST =====\r\n");

    /* Reset FIFO */
    Xil_Out32(FIFO_BASE + REG_IRQ_ENABLE, 0);
    Xil_Out32(FIFO_BASE + REG_IRQ_STATUS, IRQ_MASK);
    Xil_Out32(FIFO_BASE + REG_FIFO_CTRL, 1);

    /* Initialize interrupt */
    Status = XIntc_Initialize(&Intc, INTC_DEVICE_ID);

    if (Status != XST_SUCCESS)
        return XST_FAILURE;

    Status = XIntc_Connect(
        &Intc, FIFO_IRQ_ID,
        (XInterruptHandler)FIFO_ISR, NULL
    );

    if (Status != XST_SUCCESS)
        return XST_FAILURE;

    XIntc_Start(&Intc, XIN_REAL_MODE);
    XIntc_Enable(&Intc, FIFO_IRQ_ID);

    Xil_ExceptionInit();

    Xil_ExceptionRegisterHandler(
        XIL_EXCEPTION_ID_INT,
        (Xil_ExceptionHandler)XIntc_InterruptHandler,
        &Intc
    );

    Xil_ExceptionEnable();

    /* Configure threshold */
    Xil_Out32(FIFO_BASE + REG_THRESHOLD, THRESHOLD);
    Xil_Out32(FIFO_BASE + REG_IRQ_ENABLE, IRQ_MASK);

    xil_printf("Threshold = %d\r\n", THRESHOLD);
    xil_printf("Nhap %d ky tu:\r\n", THRESHOLD);

    /* Receive and write data */
    while (count < THRESHOLD)
    {
        data = XUartLite_RecvByte(UART_BASE);

        if (data == '\r' || data == '\n')
            continue;

        Xil_Out32(FIFO_BASE + REG_DATA, (u32)data);
        count++;

        xil_printf("Nhan '%c' | LEVEL = %d | IRQ COUNT = %d\r\n",
                   data,
                   (int)Xil_In32(FIFO_BASE + REG_LEVEL),
                   (int)irq_count);
    }

    /* Wait for interrupt */
    while (irq_count == 0);

    xil_printf("\r\nFIFO DAT NGUONG, BAT DAU DOC!\r\n");

    /* Read and send data back */
    xil_printf("\r\nDu lieu doc tu FIFO:\r\n");

    for (int i = 0; i < THRESHOLD; i++)
    {
        data = (char)Xil_In32(FIFO_BASE + REG_DATA);

        XUartLite_SendByte(UART_BASE, data);
    }

    xil_printf("\r\n\r\n===== TEST RESULT =====\r\n");

    xil_printf("LEVEL = %d\r\n",
               (int)Xil_In32(FIFO_BASE + REG_LEVEL));

    xil_printf("IRQ COUNT = %d\r\n", (int)irq_count);

    xil_printf("IRQ STATUS = %d\r\n",
               (int)Xil_In32(FIFO_BASE + REG_IRQ_STATUS));

    if (irq_count == 1 &&
        Xil_In32(FIFO_BASE + REG_LEVEL) == 0)
    {
        xil_printf("PASS: FIFO INTERRUPT AND READ TEST!\r\n");
    }
    else
    {
        xil_printf("FAIL: TEST FAILED!\r\n");
    }

    while (1);

    return 0;
}

