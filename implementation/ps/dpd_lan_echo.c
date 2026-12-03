/* ZCU106 standalone application callbacks for the Vitis lwIP Echo Server template. */
#include "lwip/tcp.h"
#include "xil_io.h"
#include "xil_printf.h"
#include <stdint.h>
#include <string.h>

enum { WORDS=128, FRAME=1+2*WORDS, PORT=6001 };
enum { STATUS=0x000, COMMAND=0x004, INPUT=0x200, OUTPUT=0x400 };
enum { READY=1, BUSY=2, DONE=4, ERROR=8 };
static const UINTPTR dpd_base=0xa0000000U;
static struct tcp_pcb *client;
static uint8_t request[FRAME], reply[FRAME];
static uint16_t received;
static int reply_pending, first_block;

static unsigned infer(void) {
    if (request[0]>1 || (first_block && !request[0])) return 1;
    const u32 initial=Xil_In32(dpd_base+STATUS);
    if (!(initial & READY) || (initial & BUSY)) return 2;
    for (unsigned i=0; i<WORDS; ++i) {
        const unsigned code=request[1+2*i] | ((unsigned)request[2+2*i]<<8);
        if (code>0x7fffU) return 1;
        Xil_Out32(dpd_base+INPUT+4*i,code);
    }
    Xil_Out32(dpd_base+COMMAND,1U | ((unsigned)request[0]<<1));
    for (unsigned polls=0; polls<1000000; ++polls) {
        const u32 status=Xil_In32(dpd_base+STATUS);
        if (status & DONE) {
            if (status & ERROR) return 4;
            for (unsigned i=0; i<WORDS; ++i) {
                const unsigned code=Xil_In32(dpd_base+OUTPUT+4*i)&0x7fffU;
                reply[1+2*i]=(uint8_t)code;
                reply[2+2*i]=(uint8_t)(code>>8);
            }
            first_block=0;
            return 0;
        }
    }
    return 3;
}

static void on_error(void *arg, err_t error) {
    (void)arg; (void)error;
    client=NULL;
}

static err_t on_receive(void *arg, struct tcp_pcb *pcb, struct pbuf *p, err_t error) {
    (void)arg;
    if (!p) {
        client=NULL;
        if (tcp_close(pcb)==ERR_OK) return ERR_OK;
        tcp_abort(pcb);
        return ERR_ABRT;
    }
    if (error!=ERR_OK || p->tot_len>FRAME-received ||
        pbuf_copy_partial(p,request+received,p->tot_len,0)!=p->tot_len) {
        pbuf_free(p);
        tcp_abort(pcb);
        return ERR_ABRT;
    }
    received+=p->tot_len;
    tcp_recved(pcb,p->tot_len);
    pbuf_free(p);
    return ERR_OK;
}

static err_t on_accept(void *arg, struct tcp_pcb *pcb, err_t error) {
    (void)arg;
    if (error!=ERR_OK || !pcb) return error==ERR_OK ? ERR_VAL : error;
    if (client) {
        tcp_abort(pcb);
        return ERR_ABRT;
    }
    client=pcb;
    received=0;
    reply_pending=0;
    first_block=1;
    tcp_recv(pcb,on_receive);
    tcp_err(pcb,on_error);
    tcp_nagle_disable(pcb);
    return ERR_OK;
}

int transfer_data(void) {
    if (!client || received!=FRAME) return 0;
    if (!reply_pending) {
        memset(reply,0,sizeof reply);
        reply[0]=(uint8_t)infer();
        reply_pending=1;
    }
    const err_t error=tcp_write(client,reply,sizeof reply,TCP_WRITE_FLAG_COPY);
    if (error==ERR_MEM) return 0;
    if (error!=ERR_OK) {
        tcp_abort(client);
        client=NULL;
        return -1;
    }
    received=0;
    reply_pending=0;
    tcp_output(client);
    return 0;
}

void print_app_header(void) {
    xil_printf("ZCU106 DPD TCP service\r\n");
}

int start_application(void) {
    struct tcp_pcb *pcb=tcp_new_ip_type(IPADDR_TYPE_V4);
    if (!pcb) return -1;
    if (tcp_bind(pcb, IP_ADDR_ANY, PORT)!=ERR_OK) {
        tcp_close(pcb);
        return -1;
    }
    struct tcp_pcb *listener=tcp_listen(pcb);
    if (!listener) {
        tcp_close(pcb);
        return -1;
    }
    tcp_accept(listener,on_accept);
    xil_printf("DPD TCP listening on port %d\r\n",PORT);
    return 0;
}
