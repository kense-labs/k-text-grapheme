import os;
import std;
import text_grapheme from "..";

fn main() {
    var raw: u8[>..] = []; assert(read_file("tests/GraphemeBreakTest.txt", raw)); var cases = 0;
    for line in split(raw, '\n') {
        let sample, comment, has = split_once(line, '#'); if trim(sample).len == 0 { continue; }
        var txt: u8[>..] = []; var expected: i64[>..] = [];
        for elem in split(trim(sample), ' ') { if elem == "÷" { expected.push(txt.len); } else if elem != "×" && elem.len > 0 { let cp, ok = parse_int(elem, 16); assert(ok); push_utf8(txt, cp); } }
        var actual: i64[>..] = []; assert(text_grapheme::boundaries(txt, actual) == -1); actual.push(txt.len); assert(expected[..] == actual[..]); cases += 1; }
    print("Grapheme cases ", cases); assert(cases > 1000);

    let sample = "é🇨🇳👩‍💻";
    var a: i64[>..] = []; assert(text_grapheme::boundaries(sample, a) == -1 && a.len == 3 && a[1] == 3 && a[2] == 11);
    assert(text_grapheme::boundaries("\xff", a) == 0);
    assert(text_grapheme::count(sample) == 3 && text_grapheme::count("") == 0 && text_grapheme::count("\xff") == -1);
    assert(text_grapheme::is_boundary(sample, 0) && text_grapheme::is_boundary(sample, 3) && !text_grapheme::is_boundary(sample, 1) && text_grapheme::is_boundary(sample, sample.len));
    assert(text_grapheme::next_boundary(sample, 0) == 3 && text_grapheme::next_boundary(sample, 3) == 11 && text_grapheme::next_boundary(sample, 11) == sample.len);
    assert(text_grapheme::nth_grapheme(sample, 0) == "é" && text_grapheme::nth_grapheme(sample, 1) == "🇨🇳" && text_grapheme::nth_grapheme(sample, 2) == "👩‍💻" && text_grapheme::nth_grapheme(sample, 3) == "");
    print("E2E OK");
}
