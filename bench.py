#!/usr/bin/env python3
"""同口径基准脚本：本机和云端跑同一份，输出可直接对比。
用法: python3 bench.py
记录: 核数 / 内存总量 / 纯 Python 单核循环耗时（越小越快）。
多核吞吐可加跑: python3 bench.py --parallel
"""
import os
import sys
import time
import platform
from multiprocessing import Pool


def cpu_loop(n=3_000_000):
    s = 0
    for i in range(1, n + 1):
        s += i * i % 97
    return s


def main():
    print(f"host: {platform.node()}  platform: {platform.platform()}")
    print(f"cpu_count(os): {os.cpu_count()}")
    try:
        with open("/proc/meminfo") as f:
            for line in f:
                if line.startswith("MemTotal"):
                    print(f"mem: {line.strip()}")
                    break
    except OSError:
        pass
    t = time.time()
    r = cpu_loop()
    dt = time.time() - t
    print(f"single_core_loop_result: {r}  elapsed_sec: {dt:.2f}")

    if "--parallel" in sys.argv:
        nproc = os.cpu_count() or 1
        t = time.time()
        with Pool(nproc) as p:
            p.map(cpu_loop, [3_000_000] * nproc)
        dt = time.time() - t
        print(f"parallel_{nproc}proc_elapsed_sec: {dt:.2f}")


if __name__ == "__main__":
    main()
