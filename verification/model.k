import std;
import identity_webauthn from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let flags_list = [0, 1, 5];
    let counts = [4, 5, 6];
    for fi in 3 {
        for ci in 3 {
            for uv_req in 2 {
                for sig_ok in 2 {
                    var c = identity_webauthn::new_cred(5, uv_req == 1);
                    let r = identity_webauthn::finish_auth(c, "chal_abcdefgh", "chal_abcdefgh", "k.io", "k.io", flags_list[fi], counts[ci], sig_ok == 1);
                    let up = (flags_list[fi] & 1) != 0;
                    let uv = (flags_list[fi] & 4) != 0;
                    let exp = up && (uv_req == 0 || uv) && sig_ok == 1 && counts[ci] > 5;
                    let post = if exp {
                        r.rc == 0 && c.sign_count == counts[ci] && !r.cloned_suspect
                    } else {
                        r.rc != 0 && c.sign_count == 5
                    };
                    law(idx, exp, r.ok, post);
                    idx += 1;
                }
            }
        }
    }
}
