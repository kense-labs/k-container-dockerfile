import std;
import container_dockerfile from "..";

fn main() {
    var st = container_dockerfile::StageState { .. };
    let e = container_dockerfile::parse_instruction(st, "RUN echo hi");
    assert(!e.ok && e.rc == 3);
    assert(container_dockerfile::dockerfile_diagnostic(e.rc) == "instruction_before_from");

    let r1 = container_dockerfile::parse_instruction(st, "FROM alpine:3.20");
    assert(r1.ok && r1.opcode == 1 && !r1.creates_layer && st.stages == 1);
    let r2 = container_dockerfile::parse_instruction(st, "COPY app /usr/bin/app");
    assert(r2.ok && r2.opcode == 3 && r2.creates_layer && st.layers == 1);
    assert(container_dockerfile::dockerfile_diagnostic(99) == "unknown_error");
    let cmt = container_dockerfile::parse_instruction(st, "# comment");
    assert(cmt.ok && cmt.opcode == 0);
    let r_env = container_dockerfile::parse_instruction(st, "ENV A=1");
    assert(r_env.ok && r_env.opcode == 4);
    let r_wd = container_dockerfile::parse_instruction(st, "WORKDIR /app");
    assert(r_wd.ok && r_wd.opcode == 5);
    let r_cmd = container_dockerfile::parse_instruction(st, "CMD app");
    assert(r_cmd.ok && r_cmd.opcode == 6);
    let e1 = container_dockerfile::parse_instruction(st, "BOGUS arg");
    assert(!e1.ok && e1.rc == 1);
    let e2 = container_dockerfile::parse_instruction(st, "RUN   ");
    assert(!e2.ok && e2.rc == 2);
    print("E2E OK");
}
