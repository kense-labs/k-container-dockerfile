import std;
import container_dockerfile from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for hf in 0..2 {
        for li in 0..8 {
            var st = container_dockerfile::StageState { has_from: hf == 1, stages: hf, layers: 0 };
            let line = if li == 0 { "# comment" }
                else if li == 1 { "FROM scratch" }
                else if li == 2 { "RUN make" }
                else if li == 3 { "COPY a b" }
                else if li == 4 { "ENV A=1" }
                else if li == 5 { "RUN" }
                else if li == 6 { "FOOBAR x" }
                else { "WORKDIR /app" };
            let exp = li == 0 || li == 1 || (hf == 1 && (li == 2 || li == 3 || li == 4 || li == 7));
            let r = container_dockerfile::parse_instruction(st, line);
            let want_layer = li == 2 || li == 3;
            let post = if exp {
                r.rc == 0 && r.creates_layer == want_layer
            } else {
                r.rc > 0 && st.layers == 0
            };
            law(idx, exp, r.ok, post);
            idx += 1;
        }
    }
}
