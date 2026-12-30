#!/usr/bin/env python3
"""Minimal `timeout -k GRACE -s SIGNAL DURATION COMMAND...` as in coreutils."""
import argparse
import os
import signal
import subprocess
import sys


def seconds(text):
    units = {'s': 1, 'm': 60, 'h': 3600}
    return float(text[:-1]) * units[text[-1]] if text[-1] in units else float(text)


parser = argparse.ArgumentParser()
parser.add_argument('-k', type=seconds, default=None)
parser.add_argument('-s', default='SIGTERM')
parser.add_argument('duration', type=seconds)
parser.add_argument('command', nargs=argparse.REMAINDER)
args = parser.parse_args()

sig = getattr(signal, args.s if args.s.startswith('SIG') else 'SIG' + args.s)
# The command leads its own process group, so the signal reaches its children.
child = subprocess.Popen(args.command, preexec_fn=lambda: os.setpgid(0, 0))


def signal_group(number):
    try:
        os.killpg(child.pid, number)
    except ProcessLookupError:
        pass


for forwarded in (signal.SIGTERM, signal.SIGINT, signal.SIGHUP):
    signal.signal(forwarded, lambda number, _: signal_group(number))

try:
    code = child.wait(args.duration)
    sys.exit(code if code >= 0 else 128 - code)
except subprocess.TimeoutExpired:
    signal_group(sig)
try:
    child.wait(args.k)
    sys.exit(124)
except subprocess.TimeoutExpired:
    signal_group(signal.SIGKILL)
    child.wait()
    sys.exit(137)
