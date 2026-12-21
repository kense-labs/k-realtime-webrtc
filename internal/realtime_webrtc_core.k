namespace realtime_webrtc_core;
import std;

// Event: 0=LOCAL_OFFER, 1=REMOTE_OFFER, 2=LOCAL_ANSWER, 3=REMOTE_ANSWER
inline fn valid_event(ev: i64) -> bool { return ev >= 0 && ev <= 3; }
