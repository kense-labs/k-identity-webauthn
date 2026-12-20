import std;
import identity_webauthn from "..";

fn main() {
    // 01: valid passkey auth advances signCount
    var c = identity_webauthn::new_cred(10, true);
    let r1 = identity_webauthn::finish_auth(c, "chal_12345678", "chal_12345678", "kense.dev", "kense.dev", 5, 11, true);
    assert(r1.ok && r1.sign_count == 11 && !r1.cloned_suspect);

    // 02: diagnostics for cloned sign_count, missing UV, challenge mismatch
    let e1 = identity_webauthn::finish_auth(c, "chal_12345678", "chal_12345678", "kense.dev", "kense.dev", 5, 11, true);
    assert(!e1.ok && e1.rc == 4 && e1.cloned_suspect && identity_webauthn::webauthn_diagnostic(e1.rc) == "sign_count_rollback_possible_clone");
    let e2 = identity_webauthn::finish_auth(c, "chal_12345678", "chal_12345678", "kense.dev", "kense.dev", 1, 12, true);
    assert(!e2.ok && e2.rc == 3 && identity_webauthn::webauthn_diagnostic(e2.rc) == "user_presence_or_verification_missing");
    let e3 = identity_webauthn::finish_auth(c, "chal_12345678", "chal_xxxxxxxx", "kense.dev", "kense.dev", 5, 12, true);
    assert(!e3.ok && e3.rc == 2 && identity_webauthn::webauthn_diagnostic(e3.rc) == "challenge_or_rp_id_mismatch");

    // 03: zero-counter authenticator (both 0) allowed per WebAuthn spec
    var c0 = identity_webauthn::new_cred(0, false);
    let r2 = identity_webauthn::finish_auth(c0, "chal_12345678", "chal_12345678", "kense.dev", "kense.dev", 1, 0, true);
    assert(r2.ok && r2.sign_count == 0);
    print("E2E OK");
}
