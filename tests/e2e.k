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
    print("E2E OK");
}
