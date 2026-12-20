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
    // diagnostic coverage
    assert(realtime_webrtc::webrtc_diagnostic(0) == "ok");
    assert(realtime_webrtc::webrtc_diagnostic(1) == "invalid_event_or_closed_peer");
    assert(realtime_webrtc::webrtc_diagnostic(2) == "invalid_signaling_state_transition");
    assert(realtime_webrtc::webrtc_diagnostic(3) == "offer_glare_rejected_impolite");
    assert(realtime_webrtc::webrtc_diagnostic(99) == "unknown_webrtc_error");
    assert(realtime_webrtc::webrtc_diagnostic(-1) == "unknown_webrtc_error");
    // edge coverage
    let e_ev = realtime_webrtc::negotiate(p, 9, true);
    assert(!e_ev.ok && e_ev.rc == 1);
    let e_la = realtime_webrtc::negotiate(p, 2, true);
    assert(!e_la.ok && e_la.rc == 2);
    let r_ro = realtime_webrtc::negotiate(p, 1, true);
    assert(r_ro.ok && r_ro.state == 2 && !r_ro.rolled_back);
    let e_lo = realtime_webrtc::negotiate(p, 0, true);
    assert(!e_lo.ok && e_lo.rc == 2);
    let e_ro2 = realtime_webrtc::negotiate(p, 1, true);
    assert(!e_ro2.ok && e_ro2.rc == 2);
    print("E2E OK");
}
