#!/usr/bin/env python3
"""Register-based split of an LSQ core netlist into sub-units with cone replication
(scripts/lsq_slice.sh runs it; warp docs/plans/lsq-subunits.md, the 2026-11-11 S6 work).

Each block holds its registers (and the core outputs given to it) plus a copy of every LUT,
CARRY8 and MUXF in their input cones up to registers or core inputs: every register-to-register
path then crosses at most one block boundary. Prints LUTs per block (with copies), the duplicated
LUTs, and input/output pins per block.
usage: lsq_slice_cones.py <dir> --groups G [--entries 16] [--store-with-control] [--write <prefix>]
--write: <prefix>.assign.tsv, one line per (cell index, block) pair: a cell may be in several.
"""
import re, sys
from collections import defaultdict
args = sys.argv[1:]
def opt(name, default, conv=int):
    if name in args:
        i = args.index(name); v = conv(args[i + 1]); del args[i:i + 2]; return v
    return default
G = opt('--groups', 4)
entries = opt('--entries', 16)
write = opt('--write', None, str)
reps = []
while '--replicate' in args:
    i = args.index('--replicate'); reps.append(re.compile(args[i + 1])); del args[i:i + 2]
cuts = []
while '--cut' in args:
    i = args.index('--cut'); cuts.append(re.compile(args[i + 1])); del args[i:i + 2]
merge_store = '--store-with-control' in args
if merge_store: args.remove('--store-with-control')
d = args[0]

names, types = [], []
for l in open(f'{d}/cells.tsv'):
    f = l.rstrip('\n').split('\t'); names.append(f[1]); types.append(f[2])
drv = [int(x) for x in open(f'{d}/drivers.tsv')]
fanin = defaultdict(set)
outport_drivers = []  # cells driving a core output
for l, dv in zip(open(f'{d}/nets.tsv'), drv):
    f = l.rstrip('\n').split('\t'); cells = [int(x) for x in f[2:]]
    if dv < 0:
        continue
    for c in cells:
        if c != dv:
            fanin[c].add(dv)
    if f[1] == '1':
        outport_drivers.append(dv)

STORE, CTRL = G, (G if merge_store else G + 1)
k = CTRL + 1
LD = re.compile(r'/(?:ldq_\w+?|store_is_older)_(\d+)_q_reg')
ST = re.compile(r'/stq_\w+?_(\d+)_q_reg')
home = {}
for v, (n, t) in enumerate(zip(names, types)):
    if t.startswith('FD'):
        m = LD.search(n)
        home[v] = int(m.group(1)) * G // entries if m else (STORE if ST.search(n) else CTRL)

# Cut points: drivers of nets whose last name component matches a --cut pattern (its group
# capturing the load entry), owned by that entry's group; other blocks' cones stop at them
cutcell = {}
for l, dv in zip(open(f'{d}/nets.tsv'), drv):
    leaf = l.split('\t', 1)[0].rsplit('/', 1)[-1]
    for c in cuts:
        m = c.fullmatch(leaf)
        if m and dv >= 0 and not types[dv].startswith('FD'):
            cutcell[dv] = int(m.group(1)) * G // entries
home.update(cutcell)
print(f'{len(cutcell)} cut points')
seq = lambda v: types[v].startswith('FD') or v in cutcell
member = defaultdict(set)  # block -> cells
for v, b in home.items():
    member[b].add(v)
def cone(v, b):
    stack = list(fanin[v])
    while stack:
        u = stack.pop()
        if seq(u) or u in member[b]:
            continue
        member[b].add(u); stack.extend(fanin[u])
for v, b in home.items():
    cone(v, b)
# Replicated registers (--replicate: register names): every block reading one gets its own copy
# and the copy's input cone, so the register's output never crosses a boundary; repeated until no
# block reads a replicated register it lacks (new cones can read others). Home stays as assigned.
rep = {v for v in home if types[v].startswith('FD') and any(r.search(names[v]) for r in reps)}
readers_of = defaultdict(set)
for v in range(len(types)):
    for u in fanin[v]:
        if u in rep:
            readers_of[u].add(v)
changed = bool(rep)
while changed:
    changed = False
    for r in rep:
        for b in range(k):
            if r not in member[b] and any(x in member[b] for x in readers_of[r]):
                member[b].add(r); cone(r, b); changed = True
print(f'{len(rep)} replicated registers')
# Core outputs driven by logic: computed in the control block
for dv in outport_drivers:
    if not seq(dv) and not any(dv in member[b] for b in range(k)):
        member[CTRL].add(dv); cone(dv, CTRL)

lut = lambda v: types[v].startswith('LUT')
total = sum(map(lut, range(len(types))))
copies = sum(sum(map(lut, member[b])) for b in range(k))
label = [f'load{g}' for g in range(G)] + (['store+control'] if merge_store else ['store', 'control'])
print(f'{total} LUTs in the core; {copies} with copies (+{copies - total}, {100 * (copies - total) / total:.0f}%)')
owner = defaultdict(set)
for b in range(k):
    for v in member[b]:
        owner[v].add(b)
# Pins: a net read in block c but driven elsewhere (or by a core input) is an input of c and an
# output of its driver's home block; core outputs count at the block that drives them
pin_in, pin_out = [0] * k, [0] * k
for l, dv in zip(open(f'{d}/nets.tsv'), drv):
    f = l.rstrip('\n').split('\t'); cells = [int(x) for x in f[2:]]
    readers = {c for v in cells if v != dv for c in owner[v]}
    if dv < 0:
        for c in readers: pin_in[c] += 1
        continue
    drivers = owner[dv]
    if not drivers:
        raise SystemExit(f'driver {names[dv]} is in no block')
    need = readers - drivers
    for c in need: pin_in[c] += 1
    src = home.get(dv, min(drivers))
    if need or f[1] == '1': pin_out[src] += 1
for b in range(k):
    print(f'   {label[b]:14} {sum(map(lut, member[b])):5} LUTs {sum(types[v].startswith("FD") for v in member[b]):5} FFs {sum(types[v].startswith("CARRY") for v in member[b]):3} CARRY8 {pin_in[b]:5} in {pin_out[b]:5} out')
if write:
    with open(write + '.assign.tsv', 'w') as o:
        for b in range(k):
            for v in sorted(member[b]):
                # home: the one copy whose output leaves the block (registers, cut points; logic
                # driving a core output: the control block's copy, else the lowest block's)
                hb = home.get(v, CTRL if CTRL in owner[v] else min(owner[v]))
                o.write(f'{v}\t{b}\t{int(hb == b)}\n')
    with open(write + '.labels.txt', 'w') as o:
        o.write('\n'.join(label) + '\n')
