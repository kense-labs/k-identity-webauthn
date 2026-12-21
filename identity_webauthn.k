namespace identity_webauthn;
import std;
import .internal.identity_webauthn_core;

struct PasskeyCred {
    sign_count: i64  = 0,
    require_uv: bool = true,
    revoked:    bool = false,
}

struct AuthResult {
    ok:             bool = false,
    rc:             i64  = 0,
    sign_count:     i64  = 0,
    cloned_suspect: bool = false,
}

inline fn new_cred(sign_count: i64, require_uv: bool) -> PasskeyCred {
    return PasskeyCred { sign_count: sign_count, require_uv: require_uv, revoked: false };
}

inline fn webauthn_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "credential_revoked"; }
    if rc == 2 { return "challenge_or_rp_id_mismatch"; }
    if rc == 3 { return "user_presence_or_verification_missing"; }
    if rc == 4 { return "sign_count_rollback_possible_clone"; }
    if rc == 5 { return "assertion_signature_invalid"; }
    return "unknown_webauthn_error";
}

inline fn finish_auth(
    cred:               PasskeyCred&,
    expected_challenge: const u8[:],
    got_challenge:      const u8[:],
    expected_rp:        const u8[:],
    got_rp:             const u8[:],
    flags:              i64,
    new_sign_count:     i64,
    sig_valid:          bool,
) -> AuthResult {
    if cred.revoked {
        return AuthResult { ok: false, rc: 1, sign_count: cred.sign_count, .. };
    }
    if !identity_webauthn_core::ct_eq(expected_challenge, got_challenge) || expected_rp.len == 0 || expected_rp != got_rp {
        return AuthResult { ok: false, rc: 2, sign_count: cred.sign_count, .. };
    }
    if !identity_webauthn_core::has_up(flags) || (cred.require_uv && !identity_webauthn_core::has_uv(flags)) {
        return AuthResult { ok: false, rc: 3, sign_count: cred.sign_count, .. };
    }
    if !sig_valid {
        return AuthResult { ok: false, rc: 5, sign_count: cred.sign_count, .. };
    }
    if cred.sign_count > 0 || new_sign_count > 0 {
        if new_sign_count <= cred.sign_count {
            return AuthResult { ok: false, rc: 4, sign_count: cred.sign_count, cloned_suspect: true };
        }
    }
    cred.sign_count = new_sign_count;
    return AuthResult { ok: true, rc: 0, sign_count: cred.sign_count, cloned_suspect: false };
}
