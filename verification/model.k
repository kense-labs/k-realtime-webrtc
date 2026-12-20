import std;
import realtime_webrtc from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for st in 4 {
        for ev in 4 {
            for pol in 2 {
                var p = realtime_webrtc::new_peer();
                p.state = st;
                let r = realtime_webrtc::negotiate(p, ev, pol == 1);
                let exp = st != 3 && (
                    (ev == 0 && st == 0) ||
                    (ev == 1 && (st == 0 || (st == 1 && pol == 1))) ||
                    (ev == 2 && st == 2) ||
                    (ev == 3 && st == 1)
                );
                let post = if exp {
                    r.rc == 0 && p.state == r.state && r.rolled_back == (ev == 1 && st == 1)
                } else {
                    r.rc != 0 && p.state == st
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
