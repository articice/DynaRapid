#!/usr/bin/env python3
"""Dynamatic's LSQ generator with the port index widths forced (lsq = "wide", lsq_subunits.py).

The generator derives the width of a queue entry's port index from the number of ports
(ceil(log2(ports)): 0 bits for one port). A wide LSQ uses LSQ_PORT_IDX_W bits (default 3: up to
8 ports) whatever the port count, so that its core is the same design for every port count. Runs
lsq-generator.py unchanged, with Configs patched after it computes its widths.

usage: lsq_gen_wide.py -o <out dir> -c <config.json>     (lsq-generator.py's own arguments)
"""
import os
import runpy
import sys

GEN = os.path.join(os.environ.get('DYNAMATIC_NEXT', os.path.expanduser('~/dynamatic-next')),
                   'tools/backend/lsq-generator-python')
sys.path.insert(0, GEN)

from core_gen import configs  # noqa: E402

W = int(os.environ.get('LSQ_PORT_IDX_W', '3'))
_init = configs.Configs.__init__


def _forced(self, config):
    _init(self, config)
    for n in (self.numLdPorts, self.numStPorts):
        if n > 1 << W:
            sys.exit(f'lsq_gen_wide: {n} ports need more than {W} port index bits')
    self.ldpAddrW = self.stpAddrW = W


configs.Configs.__init__ = _forced
sys.argv = [os.path.join(GEN, 'lsq-generator.py')] + sys.argv[1:]
runpy.run_path(sys.argv[0], run_name='__main__')
