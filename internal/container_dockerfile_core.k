namespace container_dockerfile_core;

import std;

// 0=comment/empty, 1=FROM, 2=RUN, 3=COPY, 4=ENV, 5=WORKDIR, 6=CMD, -1=unknown
inline fn classify_opcode(op: const u8[:]) -> i64 {
    if op == "FROM" { return 1; }
    if op == "RUN" { return 2; }
    if op == "COPY" { return 3; }
    if op == "ENV" { return 4; }
    if op == "WORKDIR" { return 5; }
    if op == "CMD" { return 6; }
    return -1;
}
