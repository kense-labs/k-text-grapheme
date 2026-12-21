namespace text_grapheme;

import std;
import .internal.data;

struct Decoder { seen: i64 = 0, start: i64 = 0, left: i64 = 0, low: u8 = 128, high: u8 = 191, failed: bool = false }
inline fn offset(d: Decoder&) -> i64 { return if d.failed || d.left > 0 { d.start } else { d.seen }; }
inline fn feed(d: Decoder&, s: const u8[:]) -> bool {
    if d.failed { return false; }
    for c in s {
        if d.left == 0 {
            d.start = d.seen;
            if c <= 127 {}
            else if c >= 194 && c <= 223 { d.left = 1; }
            else if c >= 224 && c <= 239 { d.left = 2; if c == 224 { d.low = 160; } if c == 237 { d.high = 159; } }
            else if c >= 240 && c <= 244 { d.left = 3; if c == 240 { d.low = 144; } if c == 244 { d.high = 143; } }
            else { d.failed = true; return false; }
        } else {
            if c < d.low || c > d.high { d.failed = true; return false; }
            d.left -= 1; d.low = 128; d.high = 191;
        }
        d.seen += 1;
    }
    return true;
}
inline fn finish(d: Decoder&) -> bool { if d.left != 0 { d.failed = true; } return !d.failed; }
inline fn valid(s: const u8[:]) -> bool { var d = Decoder { .. }; return feed(d, s) && finish(d); }

inline fn invalid_offset(s: const u8[:]) -> i64 {
    var d = Decoder { .. }; if feed(d, s) && finish(d) { return -1; } return offset(d);
}

inline fn gcb_fast(cp: i64) -> i64 {
    if cp < 128 {
        if cp >= 32 && cp <= 126 { return 0; }
        if cp == 13 { return 1; }
        if cp == 10 { return 2; }
        return 3;
    }
    return data::gcb(cp);
}

inline fn incb_fast(cp: i64) -> i64 {
    if cp < 128 { return 0; }
    return data::incb(cp);
}

inline fn ep_fast(cp: i64) -> i64 {
    if cp < 128 { return 0; }
    return data::ep(cp);
}

inline fn boundary(x: const i64[:], i: i64) -> bool {
    if i <= 0 || i >= x.len { return true; }
    let xi = x[i];
    let a = gcb_fast(x[i - 1]); let b = gcb_fast(xi);
    if a == 1 && b == 2 { return false; }
    if (a >= 1 && a <= 3) || (b >= 1 && b <= 3) { return true; }
    if a == 9 && (b == 9 || b == 10 || b == 12 || b == 13) { return false; }
    if (a == 10 || a == 12) && (b == 10 || b == 11) { return false; }
    if (a == 11 || a == 13) && b == 11 { return false; }
    if b == 4 || b == 5 || b == 8 || a == 7 { return false; }
    if incb_fast(xi) == 1 {
        var j = i; var linked = false;
        while j > 0 && j <= x.len && incb_fast(x[j - 1]) >= 2 { j -= 1; if incb_fast(x[j]) == 2 { linked = true; } }
        if linked && j > 0 && j <= x.len && incb_fast(x[j - 1]) == 1 { return false; }
    }
    if a == 5 && ep_fast(xi) == 1 { var j = i - 1; while j > 0 && j <= x.len && gcb_fast(x[j - 1]) == 4 { j -= 1; }
        if j > 0 && j <= x.len && ep_fast(x[j - 1]) == 1 { return false; } }
    if a == 6 && b == 6 { var j = i; while j > 0 && j <= x.len && gcb_fast(x[j - 1]) == 6 { j -= 1; } return ((i - j) & 1) == 0; }
    return true;
}

inline fn boundaries(s: const u8[:], out: i64[>..]&) -> i64 {
    let bad = invalid_offset(s); if bad >= 0 { return bad; }
    var x: i64[>..] = []; each_utf8(s) { cp => x.push(cp); }
    var pos = 0; for i in x.len { if i == 0 || boundary(x, i) { out.push(pos); }
        let cp = x[i]; pos += if cp < 128 { 1 } else if cp < 2048 { 2 } else if cp < 65536 { 3 } else { 4 }; }
    return -1;
}

inline fn count(s: const u8[:]) -> i64 {
    if invalid_offset(s) >= 0 { return -1; }
    var x: i64[>..] = []; each_utf8(s) { cp => x.push(cp); }
    var n: i64 = 0;
    for i in x.len { if i == 0 || boundary(x, i) { n += 1; } }
    return n;
}

inline fn is_boundary(s: const u8[:], byte_idx: i64) -> bool {
    if byte_idx < 0 || byte_idx > s.len { return false; }
    var b: i64[>..] = [];
    if boundaries(s, b) >= 0 { return false; }
    if byte_idx == s.len { return true; }
    for idx in b {
        if idx == byte_idx { return true; }
        if idx > byte_idx { return false; }
    }
    return false;
}

inline fn next_boundary(s: const u8[:], byte_idx: i64) -> i64 {
    if byte_idx < 0 || byte_idx >= s.len { return -1; }
    var b: i64[>..] = [];
    if boundaries(s, b) >= 0 { return -1; }
    for idx in b {
        if idx > byte_idx { return idx; }
    }
    return s.len;
}

inline fn nth_grapheme(s: const u8[:], n: i64) -> const u8[:] {
    if n < 0 { return ""; }
    var b: i64[>..] = [];
    if boundaries(s, b) >= 0 { return ""; }
    if n >= b.len { return ""; }
    let lo = b[n];
    let hi = if n + 1 < b.len { b[n + 1] } else { s.len };
    if lo >= 0 && lo <= hi && hi <= s.len { return s[lo..hi]; }
    return "";
}
