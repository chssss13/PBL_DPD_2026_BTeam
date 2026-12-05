#include <stdint.h>
#include "xil_io.h"
#include "xil_cache.h"
#include "xiltimer.h"
#include "xil_printf.h"
#include "vectors.h"
#define DMA_BASE ((UINTPTR)0xA0000000U)
#define SAMPLES 7680U
#define BYTES (SAMPLES*4U)
static uint32_t tx[SAMPLES] __attribute__((aligned(64)));
static uint32_t rx[SAMPLES] __attribute__((aligned(64)));
volatile uint64_t dma_metrics[12] __attribute__((aligned(64)));
static void wr(unsigned off,uint32_t value){Xil_Out32(DMA_BASE+off,value);}
static uint32_t rd(unsigned off){return Xil_In32(DMA_BASE+off);}
int main(void){
 XTime prepare,begin,started,end,now; unsigned errors=0;
 XTime_GetTime(&prepare);
 for(unsigned i=0;i<SAMPLES;i++){
  tx[i]=(uint32_t)input_words[2*i]|((uint32_t)input_words[2*i+1]<<16);
  rx[i]=0xDEADBEEF;
 }
 XTime_GetTime(&begin);
 Xil_DCacheFlushRange((INTPTR)tx,BYTES);
 Xil_DCacheFlushRange((INTPTR)rx,BYTES);
 Xil_DCacheInvalidateRange((INTPTR)rx,BYTES);
 wr(0,4);
 do {XTime_GetTime(&now); if(now-begin>(XTime)COUNTS_PER_SECOND) goto fail;} while(rd(0)&4);
 wr(0x30,1); wr(0,1);
 wr(0x48,(uint32_t)(UINTPTR)rx); wr(0x4c,(uint32_t)((uint64_t)(UINTPTR)rx>>32));
 wr(0x18,(uint32_t)(UINTPTR)tx); wr(0x1c,(uint32_t)((uint64_t)(UINTPTR)tx>>32));
 __asm__ volatile("dsb sy" ::: "memory");
 wr(0x58,BYTES);
 XTime_GetTime(&started);
 wr(0x28,BYTES);
 do {
  if((rd(4)|rd(0x34))&0x770U) goto fail;
  XTime_GetTime(&now);
  if(now-begin>(XTime)COUNTS_PER_SECOND*5U) goto fail;
 } while(!(rd(4)&2) || !(rd(0x34)&2));
 Xil_DCacheInvalidateRange((INTPTR)rx,BYTES);
 XTime_GetTime(&end);
 for(unsigned i=0;i<SAMPLES;i++){
  if((rx[i]&0x7fffU)!=expected_words[2*i]) errors++;
  if(((rx[i]>>16)&0x7fffU)!=expected_words[2*i+1]) errors++;
 }
 dma_metrics[1]=errors; dma_metrics[2]=end-begin; dma_metrics[3]=COUNTS_PER_SECOND;
 dma_metrics[4]=SAMPLES; dma_metrics[5]=end-started; dma_metrics[6]=begin-prepare;
 dma_metrics[7]=rd(4); dma_metrics[8]=rd(0x34);
 dma_metrics[0]=0x444D4131;
 __asm__ volatile("dsb sy" ::: "memory");
 Xil_DCacheFlushRange((INTPTR)dma_metrics,sizeof(dma_metrics));
 xil_printf("DMA completed: mismatches=%u\r\n",errors);
 return errors?1:0;
fail:
 dma_metrics[7]=rd(4); dma_metrics[8]=rd(0x34); dma_metrics[0]=0x4641494c;
 Xil_DCacheFlushRange((INTPTR)dma_metrics,sizeof(dma_metrics));
 xil_printf("DMA failed: mm2s=%08lx s2mm=%08lx\r\n",(unsigned long)rd(4),(unsigned long)rd(0x34));
 return 2;
}
