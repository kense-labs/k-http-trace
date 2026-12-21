namespace http_trace_core;
import std;

inline fn monotonic6(a: i64, b: i64, c: i64, d: i64, e: i64, f: i64) -> bool {
    return a >= 0 && a <= b && b <= c && c <= d && d <= e && e <= f;
}
