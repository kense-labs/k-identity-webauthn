namespace identity_webauthn_core;
import std;

// Authenticator data flags: bit0=UP (0x01), bit2=UV (0x04)
fn has_up(flags: i64) -> bool { return (flags & 1) != 0; }
fn has_uv(flags: i64) -> bool { return (flags & 4) != 0; }

fn ct_eq(a: const u8[:], b: const u8[:]) -> bool {
    if a.len != b.len || a.len < 8 { return false; }
    var d: u8 = 0;
    for i in a.len { d |= a[i] ^ b[i]; }
    return d == 0;
}
