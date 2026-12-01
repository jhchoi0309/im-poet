"""Keep the dated blind comparison tied to the actual prompts and responses."""
import hashlib
import json
from pathlib import Path
import unittest


RECORD = Path(__file__).resolve().parents[1] / "evals/results/application-review-2026-12-01.json"


class ApplicationEvaluationTests(unittest.TestCase):
    def test_blind_review_matches_the_recorded_inputs_and_arms(self):
        record = json.loads(RECORD.read_text(encoding="utf-8"))
        inputs = (RECORD.parent / record["inputs"]).read_bytes().replace(b"\r\n", b"\n")
        self.assertEqual(hashlib.sha256(inputs).hexdigest(), record["inputs_sha256"])
        case_ids = [case["id"] for case in json.loads(inputs)]
        self.assertEqual(len(case_ids), len(set(case_ids)))
        blind = record["blinded_im_comparison"]
        self.assertCountEqual((j["id"] for j in blind["judgments"]), case_ids)
        arms = ("plain", "im_previous", "im_candidate")
        for arm in arms:
            self.assertCountEqual(record["raw_single_outputs"][arm], case_ids)
        for judgment in blind["judgments"]:
            mapping = blind["mapping"][judgment["id"]]
            self.assertCountEqual(mapping.values(), arms)
            self.assertCountEqual(mapping, judgment["responses"])
            self.assertTrue(judgment["preferred"])
            self.assertTrue(set(judgment["preferred"]) <= mapping.keys())
