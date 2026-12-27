# DirectSound's worker takes the one-CPU gate: dsound_worker() in src/recomp_manual.c.
s|RECOMP_ABI_CALL(0x0027B0F5u, sub_0027B0F5);|{ extern void dsound_worker(void); RECOMP_ABI_CALL(0x0027B0F5u, dsound_worker); }|
