#!/usr/bin/env python3

import os
import sqlite3
import sys


def main():
    out = sys.argv[1]
    if os.path.exists(out):
        os.remove(out)
    conn = sqlite3.connect(out)
    cur = conn.cursor()
    for path in sys.argv[2:]:
        with open(path) as f:
            cur.executescript(f.read())
    conn.commit()
    conn.close()


if __name__ == "__main__":
    main()
