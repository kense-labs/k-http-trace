import std;
import http_trace from "..";

fn main() {
    // 01: valid timing breakdown and additive conservation
    let r = http_trace::timing_breakdown(10, 18, 30, 55, 110, 130, 120);
    assert(r.ok && r.dns_ms == 8 && r.tcp_ms == 12 && r.tls_ms == 25 && r.wait_ms == 55 && r.transfer_ms == 20);
    assert(r.total_ms == 120 && r.within_budget);

    // 02: diagnostics for non-monotonic timestamps and invalid budget
    let e1 = http_trace::timing_breakdown(10, 8, 30, 55, 110, 130, 200);
    assert(!e1.ok && e1.rc == 1 && http_trace::trace_diagnostic(e1.rc) == "non_monotonic_or_negative_timestamps");
    let e2 = http_trace::timing_breakdown(10, 18, 30, 55, 110, 130, 0);
    assert(!e2.ok && e2.rc == 2 && http_trace::trace_diagnostic(e2.rc) == "invalid_budget");

    // 03: over-budget detection
    let r2 = http_trace::timing_breakdown(0, 10, 20, 30, 100, 150, 120);
    assert(r2.ok && r2.total_ms == 150 && !r2.within_budget);
    // diagnostic coverage
    assert(http_trace::trace_diagnostic(0) == "ok");
    assert(http_trace::trace_diagnostic(1) == "non_monotonic_or_negative_timestamps");
    assert(http_trace::trace_diagnostic(2) == "invalid_budget");
    assert(http_trace::trace_diagnostic(99) == "unknown_trace_error");
    assert(http_trace::trace_diagnostic(-1) == "unknown_trace_error");
    print("E2E OK");
}
