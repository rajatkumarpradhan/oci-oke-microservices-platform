import json
import unittest

from fn.health.aggregator import (
    handle,
    normalize_report,
    overall_status,
    summarize,
)

GW = {"service": "api-gateway", "status": "healthy", "latency_ms": 45}
NODES = {"service": "oke-nodes", "status": "healthy", "latency_ms": 120}
REG = {"service": "ocir", "status": "degraded", "latency_ms": 300, "detail": "slow pulls"}


class TestNormalize(unittest.TestCase):
    def test_good_report(self):
        rep = normalize_report(dict(GW))
        self.assertEqual(rep["service"], "api-gateway")
        self.assertEqual(rep["latency_ms"], 45.0)

    def test_missing_field_rejected(self):
        with self.assertRaises(ValueError):
            normalize_report({"service": "x"})

    def test_non_dict_rejected(self):
        with self.assertRaises(ValueError):
            normalize_report(["api-gateway"])

    def test_unknown_status_rejected(self):
        with self.assertRaises(ValueError):
            normalize_report({"service": "x", "status": "sleepy"})

    def test_bool_latency_rejected(self):
        with self.assertRaises(ValueError):
            normalize_report({"service": "x", "status": "healthy", "latency_ms": True})

    def test_negative_latency_rejected(self):
        with self.assertRaises(ValueError):
            normalize_report({"service": "x", "status": "healthy", "latency_ms": -1})

    def test_defaults_applied(self):
        rep = normalize_report({"service": "x", "status": "healthy"})
        self.assertEqual(rep["latency_ms"], 0.0)
        self.assertEqual(rep["detail"], "")


class TestOverall(unittest.TestCase):
    def test_all_healthy(self):
        self.assertEqual(overall_status([normalize_report(dict(GW))]), "healthy")

    def test_empty_fleet_healthy(self):
        self.assertEqual(overall_status([]), "healthy")

    def test_degraded_service(self):
        reps = [normalize_report(dict(GW)), normalize_report(dict(REG))]
        self.assertEqual(overall_status(reps), "degraded")

    def test_down_wins(self):
        reps = [normalize_report(dict(REG)), normalize_report({"service": "vault", "status": "down"})]
        self.assertEqual(overall_status(reps), "down")

    def test_slow_latency_degrades(self):
        reps = [normalize_report({"service": "slow", "status": "healthy", "latency_ms": 1500})]
        self.assertEqual(overall_status(reps), "degraded")

    def test_custom_latency_budget(self):
        reps = [normalize_report({"service": "ok", "status": "healthy", "latency_ms": 900})]
        self.assertEqual(overall_status(reps, degraded_latency_ms=1000), "healthy")


class TestSummarizeAndHandle(unittest.TestCase):
    def test_summary_counts(self):
        reps = [normalize_report(dict(x)) for x in (GW, NODES, REG)]
        out = summarize(reps)
        self.assertEqual(out["overall"], "degraded")
        self.assertEqual(out["by_status"]["healthy"], 2)
        self.assertEqual(out["by_status"]["degraded"], 1)
        self.assertEqual(out["slowest_service"], "ocir")

    def test_handle_good(self):
        out = handle(json.dumps([GW, NODES]))
        self.assertTrue(out["ok"])
        self.assertEqual(out["overall"], "healthy")
        self.assertEqual(out["total_services"], 2)

    def test_handle_invalid_json(self):
        self.assertFalse(handle("[not json")["ok"])

    def test_handle_non_array(self):
        out = handle(json.dumps({"service": "x"}))
        self.assertFalse(out["ok"])
        self.assertIn("array", out["error"])

    def test_handle_bad_report(self):
        out = handle(json.dumps([{"status": "healthy"}]))
        self.assertFalse(out["ok"])
        self.assertIn("missing fields", out["error"])

    def test_handle_empty_array(self):
        out = handle("[]")
        self.assertTrue(out["ok"])
        self.assertIsNone(out["slowest_service"])


if __name__ == "__main__":
    unittest.main()
