#pragma once
#include <stdbool.h>
#include <stdint.h>

typedef enum { VTIdle, VTControl, VTToggle } VTMode;
typedef struct {
    VTMode mode;
    bool capsDown, used, soloShift;
    unsigned shifts;
    uint64_t started;
} VTKeys;
enum { VTNone=0, VTCtrlDown=1, VTCtrlUp=2, VTEscape=4, VTLock=8, VTInput=16 };

static inline int vtFinishToggle(VTKeys *s) {
    if (s->mode == VTToggle && !s->capsDown && !s->shifts) {
        s->mode = VTIdle;
        return VTLock;
    }
    return VTNone;
}
static inline int vtCaps(VTKeys *s, bool down, uint64_t now, unsigned threshold, bool other) {
    if (s->capsDown == down) return VTNone;
    s->capsDown = down;
    s->soloShift = false;
    if (down) {
        s->started = now;
        s->used = other;
        s->mode = s->shifts ? VTToggle : VTControl;
        return s->mode == VTControl ? VTCtrlDown : VTNone;
    }
    if (s->mode == VTToggle) return vtFinishToggle(s);
    if (s->mode != VTControl) return VTNone;
    s->mode = VTIdle;
    return VTCtrlUp | (!s->used && now >= s->started &&
        now - s->started <= (uint64_t)threshold * 1000000 ? VTEscape : 0);
}
static inline int vtShift(VTKeys *s, unsigned side, bool down, bool other) {
    unsigned prior = s->shifts;
    if (down) s->shifts |= side; else s->shifts &= ~side;
    if (prior == s->shifts) return VTNone;
    if (s->capsDown) s->used = true;
    if (down) {
        s->soloShift = !prior && s->mode == VTIdle && !other;
        return VTNone;
    }
    int flags = vtFinishToggle(s);
    if (!s->shifts && s->soloShift && !other) flags |= VTInput;
    s->soloShift = false;
    return flags;
}
static inline void vtChord(VTKeys *s) { s->used = true; s->soloShift = false; }
static inline int vtReset(VTKeys *s) {
    int release = s->mode == VTControl ? VTCtrlUp : VTNone;
    *s = (VTKeys){0};
    return release;
}
