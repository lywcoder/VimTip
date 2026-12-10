#include "../KeyState.h"
#include <assert.h>
#include <stdio.h>
#define MS(n) ((uint64_t)(n)*1000000)
int main(void) {
    for (unsigned threshold=50; threshold<=1000; ++threshold) {
        for (int delta=-1; delta<=1; ++delta) {
            VTKeys k={0};
            assert(vtCaps(&k,true,MS(10),threshold,false)==VTCtrlDown);
            assert(vtCaps(&k,true,MS(11),threshold,false)==0);
            assert(vtCaps(&k,false,MS(10+threshold)+delta,threshold,false)==(VTCtrlUp|(delta<=0?VTEscape:0)));
            assert(vtCaps(&k,false,MS(1011),threshold,false)==0);
        }
    }
    for (int order=0; order<2; ++order) for (unsigned side=1; side<=2; ++side) {
        VTKeys k={0};
        assert(vtShift(&k,side,true,false)==0);
        assert(vtCaps(&k,true,MS(1),260,false)==0);
        if (order) {
            assert(vtShift(&k,side,false,false)==0);
            assert(vtCaps(&k,false,MS(21),260,false)==VTLock);
        } else {
            assert(vtCaps(&k,false,MS(21),260,false)==0);
            assert(vtShift(&k,side,false,false)==VTLock);
        }
        assert(k.mode==VTIdle);
        assert(vtShift(&k,side,true,false)==0);
        assert(vtShift(&k,side,false,false)==VTInput);
        assert(vtCaps(&k,true,0,260,false)==VTCtrlDown);
        assert(vtShift(&k,side,true,false)==0);
        assert(vtCaps(&k,false,MS(9),260,false)==VTCtrlUp);
        assert(vtShift(&k,side,false,false)==0);
    }
    VTKeys k={0};
    vtCaps(&k,true,0,260,false); vtChord(&k);
    assert(vtCaps(&k,false,MS(3),260,false)==VTCtrlUp);
    vtCaps(&k,true,0,260,true);
    assert(vtCaps(&k,false,MS(3),260,true)==VTCtrlUp);
    vtCaps(&k,true,0,260,false);
    assert(vtReset(&k)==VTCtrlUp && vtReset(&k)==0);
    vtShift(&k,1,true,false); vtChord(&k);
    assert(vtShift(&k,1,false,false)==0);
    vtShift(&k,1,true,false); vtShift(&k,2,true,false);
    vtCaps(&k,true,0,260,false); vtCaps(&k,false,MS(1),260,false);
    assert(vtShift(&k,1,false,false)==0 && vtShift(&k,2,false,false)==VTLock);
    puts("PASS: 951 thresholds at -1/0/+1 ns, both Shift keys and release orders, chord cancellation, duplicate events and reset.");
}
