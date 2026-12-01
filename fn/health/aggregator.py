"""Platform health aggregator (dependency-free).

Collects health reports from platform services (API gateway, OKE nodes,
registry pulls, vault reads), computes an overall status, and formats a
summary suitable for an alarm or a status endpoint. Runs offline: no OCI SDK,
so unit tests need no cloud access.
"""

import json
import sys

STATUS_ORDER = ("healthy", "degraded", "down")
REQUIRED_FIELDS = ("service", "status")


def normalize_report(report):
    """Validate one service report and return a normalized dict."""
    if not isinstance(report, dict):
        raise ValueError("report must be a JSON object")
    missing = [f for f in REQUIRED_FIELDS if f not in report]
    if missing:
        raise ValueError("missing fields: %s" % ", ".join(missing))
    status = report["status"]
    if status not in STATUS_ORDER:
        raise ValueError("unknown status: %r" % (status,))
    latency = report.get("latency_ms", 0)
    if not isinstance(latency, (int, float)) or isinstance(latency, bool):
        raise ValueError("latency_ms must be a number")
    if latency < 0:
        raise ValueError("latency_ms cannot be negative")
    return {
        "service": str(report["service"]),
        "status": status,
        "latency_ms": float(latency),
        "detail": str(report.get("detail", "")),
    }


def overall_status(reports, degraded_latency_ms=800):
    """Overall platform status from normalized reports.

    down      - any service down
    degraded  - any service degraded, or any latency above the budget
    healthy   - otherwise; an empty fleet is healthy (nothing to fail)
    """
    worst = "healthy"
    for rep in reports:
        if rep["status"] == "down":
            return "down"
        if rep["status"] == "degraded" or rep["latency_ms"] > degraded_latency_ms:
            worst = "degraded"
    return worst


def summarize(reports, degraded_latency_ms=800):
    """Aggregate normalized reports into a summary dict."""
    overall = overall_status(reports, degraded_latency_ms)
    by_status = {s: 0 for s in STATUS_ORDER}
    slowest = None
    for rep in reports:
        by_status[rep["status"]] += 1
        if slowest is None or rep["latency_ms"] > slowest["latency_ms"]:
            slowest = rep
    return {
        "overall": overall,
        "total_services": len(reports),
        "by_status": by_status,
        "slowest_service": slowest["service"] if slowest else None,
        "slowest_latency_ms": slowest["latency_ms"] if slowest else 0.0,
    }


def handle(raw):
    """Entry point: raw JSON list of service reports -> result dict."""
    try:
        payload = json.loads(raw)
    except (TypeError, ValueError):
        return {"ok": False, "error": "invalid JSON"}
    if not isinstance(payload, list):
        return {"ok": False, "error": "payload must be a JSON array"}
    try:
        reports = [normalize_report(r) for r in payload]
    except ValueError as exc:
        return {"ok": False, "error": str(exc)}
    result = summarize(reports)
    result["ok"] = True
    return result


if __name__ == "__main__":
    data = sys.stdin.read()
    print(json.dumps(handle(data), indent=2, sort_keys=True))
