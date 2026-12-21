namespace container_dockerfile;

import std;
import .internal.container_dockerfile_core;

struct StageState {
    has_from: bool = false,
    stages:   i64  = 0,
    layers:   i64  = 0,
}

struct ParseResult {
    ok:            bool = false,
    rc:            i64  = 0,
    opcode:        i64  = 0,
    creates_layer: bool = false,
}

inline fn dockerfile_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "unknown_dockerfile_instruction"; }
    if rc == 2 { return "missing_instruction_argument"; }
    if rc == 3 { return "instruction_before_from"; }
    return "unknown_error";
}

inline fn parse_instruction(st: StageState&, line: const u8[:]) -> ParseResult {
    let trimmed = trim(line);
    if trimmed.len == 0 || trimmed[0] == 35 {
        return ParseResult { ok: true, rc: 0, opcode: 0, creates_layer: false };
    }
    var sp: i64 = 0;
    while sp < trimmed.len && trimmed[sp] != 32 && trimmed[sp] != 9 {
        sp += 1;
    }
    let op = trimmed[0..sp];
    let kind = container_dockerfile_core::classify_opcode(op);
    if kind < 0 {
        return ParseResult { ok: false, rc: 1, .. };
    }
    let arg = trim(trimmed[sp..trimmed.len]);
    if arg.len == 0 {
        return ParseResult { ok: false, rc: 2, opcode: kind, .. };
    }
    if kind != 1 && !st.has_from {
        return ParseResult { ok: false, rc: 3, opcode: kind, .. };
    }
    if kind == 1 {
        st.has_from = true;
        st.stages += 1;
    }
    let is_layer = kind == 2 || kind == 3;
    if is_layer { st.layers += 1; }
    return ParseResult { ok: true, rc: 0, opcode: kind, creates_layer: is_layer };
}
