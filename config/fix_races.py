#!/usr/bin/env python3
"""Two races in the title's file thread, closed in the generated C (run by regen.sh).

The console's thread priorities kept the main thread out of these gaps; a host
scheduler does not. The file thread marked a read as finished and only then
moved the request's size and address on (sub_001B98F0), so a request queued in
between got size - 0x20000: a read without end over the sound memory.
"""
import glob
import sys

FIXES = [
    # sub_001B98F0: a finished request (last block, or a short one) is no longer this thread's.
    ("loc_001B9969: ;\n",
     "loc_001B9969: ;\n    if (MEM8(esp + 8) || edi < 0x20000u) goto loc_001B9A04; /* fix_races.py */\n"),
    # sub_001B97A0: free the request first, then say it is done.
    ("    MEM32(esi + 0x20) = 1;\n    MEM32(esi + 0x140) = ebx;\n",
     "    MEM32(esi + 0x140) = ebx; /* fix_races.py: before the status */\n    MEM32(esi + 0x20) = 1;\n"),
]
files = {p: open(p).read() for p in glob.glob(sys.argv[1] + "/recomp_*.c")}
for old, new in FIXES:
    hits = [(p, s.count(old)) for p, s in files.items() if old in s]
    if len(hits) == 1 and hits[0][1] == 1:
        p = hits[0][0]
        if new not in files[p]:
            files[p] = files[p].replace(old, new)
            open(p, "w").write(files[p])
    elif not any(new in s for s in files.values()):
        sys.exit("fix_races.py: expected one match, found %r for:\n%s" % (hits, old))
print("fix_races.py: %d fixes in place" % len(FIXES))
