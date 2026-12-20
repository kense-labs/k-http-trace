import std;
import http_trace from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let done_vals = [40, 50, 60, 70];
    let budgets = [0, 50, 60];
    for di in 4 {
        for bi in 3 {
            for bad in 2 {
                let t_tls = if bad == 1 { 55 } else { 30 };
                let r = http_trace::timing_breakdown(10, 15, 20, t_tls, 40, done_vals[di], budgets[bi]);
                let exp = budgets[bi] > 0 && bad == 0;
                let total = done_vals[di] - 10;
                let post = if exp {
                    r.rc == 0 && (r.dns_ms + r.tcp_ms + r.tls_ms + r.wait_ms + r.transfer_ms == r.total_ms) && (r.within_budget == (total <= budgets[bi]))
                } else {
                    r.rc != 0 && !r.within_budget
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
