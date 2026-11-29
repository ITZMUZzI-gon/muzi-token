#import <UIKit/UIKit.h>
#include "dobby.h"
#include "Menu.h"

// ── offsets: paste your 43.11 values here ──
#define OFF_GETWORLD    0x0
#define OFF_GETALLACTORS 0x0
#define OFF_GETLOC      0x0
#define OFF_INTERACT    0x0

BOOL  gOn = YES;
float gRadius = 500.f;
int   gCd = 160;
int   gChests = 0;
static double gLast = 0;

static void (*orig_tick)(void*, float);
static void tick_hook(void* world, float dt) {
    orig_tick(world, dt);
    if (!gOn) return;
    double now = CACurrentMediaTime() * 1000.0;
    if (now - gLast < gCd) return;

    void* pawn = local_pawn();            // your helper: PC → Pawn
    if (!pawn) return;
    void* chest = nearest_container(world, get_loc(pawn), gRadius);
    if (!chest) return;

    gLast = now;
    interact(local_pc(), chest);
    gChests++;
}

__attribute__((constructor)) static void init(void) {
    DobbyHook((void*)(base() + OFF_GETWORLD), (void*)tick_hook, (void**)&orig_tick);
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 3ull * NSEC_PER_SEC),
                   dispatch_get_main_queue(), ^{ installMuziMenu(); });
}