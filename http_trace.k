namespace http_trace;
import std;
import .internal.http_trace_core;

struct TraceBreakdown {
    ok:            bool = false,
    rc:            i64  = 0,
    dns_ms:        i64  = 0,
    tcp_ms:        i64  = 0,
    tls_ms:        i64  = 0,
    wait_ms:       i64  = 0,
    transfer_ms:   i64  = 0,
    total_ms:      i64  = 0,
    within_budget: bool = false,
}

inline fn trace_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "non_monotonic_or_negative_timestamps"; }
    if rc == 2 { return "invalid_budget"; }
    return "unknown_trace_error";
}

inline fn timing_breakdown(
    t_start:   i64,
    t_dns:     i64,
    t_tcp:     i64,
    t_tls:     i64,
    t_ttfb:    i64,
    t_done:    i64,
    budget_ms: i64,
) -> TraceBreakdown {
    if budget_ms <= 0 {
        return TraceBreakdown { ok: false, rc: 2, .. };
    }
    if !http_trace_core::monotonic6(t_start, t_dns, t_tcp, t_tls, t_ttfb, t_done) {
        return TraceBreakdown { ok: false, rc: 1, .. };
    }
    let dns = t_dns - t_start;
    let tcp = t_tcp - t_dns;
    let tls = t_tls - t_tcp;
    let wait = t_ttfb - t_tls;
    let xfer = t_done - t_ttfb;
    let total = t_done - t_start;
    let over = total > budget_ms;
    return TraceBreakdown {
        ok:            true,
        rc:            0,
        dns_ms:        dns,
        tcp_ms:        tcp,
        tls_ms:        tls,
        wait_ms:       wait,
        transfer_ms:   xfer,
        total_ms:      total,
        within_budget: !over,
    };
}
