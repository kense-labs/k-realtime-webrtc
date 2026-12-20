import std;
import realtime_webrtc from "..";

fn main() {
    // 01: full local offer -> remote answer cycle & polite glare rollback
    var p = realtime_webrtc::new_peer();
    assert(realtime_webrtc::negotiate(p, 0, true).state == 1);
    let r1 = realtime_webrtc::negotiate(p, 3, true);
    assert(r1.ok && r1.state == 0 && p.generations == 1);

    // 02: diagnostics for impolite glare, invalid answer, closed peer
    assert(realtime_webrtc::negotiate(p, 0, false).ok);
    let e1 = realtime_webrtc::negotiate(p, 1, false);
    assert(!e1.ok && e1.rc == 3 && realtime_webrtc::webrtc_diagnostic(e1.rc) == "offer_glare_rejected_impolite");
    let r2 = realtime_webrtc::negotiate(p, 1, true);
    assert(r2.ok && r2.rolled_back && r2.state == 2 && p.rollbacks == 1);
    let e2 = realtime_webrtc::negotiate(p, 3, true);
    assert(!e2.ok && e2.rc == 2 && realtime_webrtc::webrtc_diagnostic(e2.rc) == "invalid_signaling_state_transition");

    // 03: answer completes negotiated generation
    let r3 = realtime_webrtc::negotiate(p, 2, true);
    assert(r3.ok && r3.state == 0 && p.generations == 2);
    print("E2E OK");
}
