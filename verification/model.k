import std;
import text_grapheme from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let cp: i64[4] = [13, 10, 65, 769]; for i in 16 { let x = i / 4; let y = i % 4; var s: u8[>..] = []; push_utf8(s, cp[x]); push_utf8(s, cp[y]); var a: i64[>..] = []; let e = text_grapheme::boundaries(s, a);
        let cnt = text_grapheme::count(s);
        let nxt = text_grapheme::next_boundary(s, 0);
        let want1 = i == 1 || (x >= 2 && y == 3);
        law(i, want1, a.len == 1, e == -1 && a[0] == 0 && cnt == a.len && (if want1 { nxt == s.len } else { nxt < s.len })); }
}
