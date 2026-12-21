namespace realtime_webrtc;
import std;
import .internal.realtime_webrtc_core;

// State: 0=STABLE, 1=HAVE_LOCAL_OFFER, 2=HAVE_REMOTE_OFFER, 3=CLOSED
struct PeerSignaling {
    state:       i64 = 0,
    generations: i64 = 0,
    rollbacks:   i64 = 0,
}

struct NegotiateResult {
    ok:          bool = false,
    rc:          i64  = 0,
    state:       i64  = 0,
    rolled_back: bool = false,
}

inline fn new_peer() -> PeerSignaling {
    return PeerSignaling { state: 0, generations: 0, rollbacks: 0 };
}

inline fn webrtc_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_event_or_closed_peer"; }
    if rc == 2 { return "invalid_signaling_state_transition"; }
    if rc == 3 { return "offer_glare_rejected_impolite"; }
    return "unknown_webrtc_error";
}

inline fn negotiate(st: PeerSignaling&, ev: i64, polite: bool) -> NegotiateResult {
    if !realtime_webrtc_core::valid_event(ev) || st.state == 3 {
        return NegotiateResult { ok: false, rc: 1, state: st.state, .. };
    }
    if ev == 0 { // LOCAL_OFFER
        if st.state != 0 {
            return NegotiateResult { ok: false, rc: 2, state: st.state, .. };
        }
        st.state = 1;
        return NegotiateResult { ok: true, rc: 0, state: 1, rolled_back: false };
    }
    if ev == 1 { // REMOTE_OFFER
        if st.state == 0 {
            st.state = 2;
            return NegotiateResult { ok: true, rc: 0, state: 2, rolled_back: false };
        }
        if st.state == 1 && !polite {
            return NegotiateResult { ok: false, rc: 3, state: st.state, .. };
        }
        if st.state == 1 {
            // Polite peer rolls back local offer and accepts remote offer
            st.rollbacks += 1;
            st.state = 2;
            return NegotiateResult { ok: true, rc: 0, state: 2, rolled_back: true };
        }
        return NegotiateResult { ok: false, rc: 2, state: st.state, .. };
    }
    if ev == 2 { // LOCAL_ANSWER
        if st.state != 2 {
            return NegotiateResult { ok: false, rc: 2, state: st.state, .. };
        }
        st.state = 0;
        st.generations += 1;
        return NegotiateResult { ok: true, rc: 0, state: 0, rolled_back: false };
    }
    // REMOTE_ANSWER
    if st.state != 1 {
        return NegotiateResult { ok: false, rc: 2, state: st.state, .. };
    }
    st.state = 0;
    st.generations += 1;
    return NegotiateResult { ok: true, rc: 0, state: 0, rolled_back: false };
}
