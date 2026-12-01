import fcntl, os, re
F_GETPIPE_SZ = 1032
seen, total, owners = {}, 0, {}
for pid in filter(str.isdigit, os.listdir("/proc")):
    try:
        fds = os.listdir(f"/proc/{pid}/fd")
        comm = open(f"/proc/{pid}/comm").read().strip()
    except OSError:
        continue
    for fd in fds:
        p = f"/proc/{pid}/fd/{fd}"
        try:
            t = os.readlink(p)
            st = os.stat(p)
        except OSError:
            continue
        if not (t.startswith("pipe:") or (os.path.exists(t) and os.path.stat.S_ISFIFO(st.st_mode))):
            continue
        if st.st_ino in seen:
            continue
        try:
            f = os.open(p, os.O_RDONLY | os.O_NONBLOCK)
            size = fcntl.fcntl(f, F_GETPIPE_SZ)
            os.close(f)
        except OSError:
            size = 65536
        seen[st.st_ino] = size
        owners[comm] = owners.get(comm, 0) + size // 4096
total = sum(seen.values()) // 4096
print(f"pipes={len(seen)} pages={total}")
for c, n in sorted(owners.items(), key=lambda x: -x[1])[:8]:
    print(f"  {c}: {n}")
