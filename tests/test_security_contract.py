import json
import re
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]


def qml_object_blocks(source: str, object_type: str) -> list[str]:
    blocks = []
    pattern = re.compile(rf"\b{re.escape(object_type)}\s*\{{")
    for match in pattern.finditer(source):
        start = match.start()
        opening = source.find("{", match.start())
        depth = 0
        for index in range(opening, len(source)):
            if source[index] == "{":
                depth += 1
            elif source[index] == "}":
                depth -= 1
                if depth == 0:
                    blocks.append(source[start : index + 1])
                    break
        else:
            raise AssertionError(f"unterminated {object_type} block")
    return blocks


class SecurityContractTests(unittest.TestCase):
    def test_all_plugin_text_objects_are_plain_text(self):
        for name in ("Panel.qml", "SolarArc.qml"):
            source = (ROOT / name).read_text()
            blocks = qml_object_blocks(source, "Text")
            self.assertTrue(blocks, name)
            for block in blocks:
                self.assertRegex(
                    block,
                    r"\btextFormat\s*:\s*Text\.PlainText\b",
                    f"non-plain Text block in {name}:\n{block[:180]}",
                )

    def test_forecast_fetch_is_absolute_bounded_and_shell_free(self):
        source = (ROOT / "Panel.qml").read_text()
        self.assertIn('command: ["/usr/bin/curl"', source)
        self.assertIn('"--max-time", "10"', source)
        self.assertIn('"--max-filesize", "200000"', source)
        self.assertIn('"https://wttr.in/?format=j1"', source)
        self.assertNotIn('command: ["curl"', source)
        self.assertNotRegex(source, r"\b(bash|sh)\b\s*,\s*\"-c\"")

    def test_in_flight_fetch_is_stopped_on_component_destruction(self):
        source = (ROOT / "Panel.qml").read_text()
        self.assertRegex(source, r"Component\.onDestruction\s*:\s*\{")
        self.assertIn("forecastProc.running = false", source)

    def test_remote_array_fanout_remains_bounded(self):
        source = (ROOT / "Panel.qml").read_text()
        self.assertIn("report.current_condition[0]", source)
        self.assertIn("report.nearest_area[0]", source)
        self.assertIn("report.weather.slice(0, 3)", source)
        self.assertIn("days[0].astronomy[0]", source)

    def test_manifest_is_security_patch_release(self):
        manifest = json.loads((ROOT / "manifest.json").read_text())
        self.assertEqual(manifest["version"], "2.1.1")


if __name__ == "__main__":
    unittest.main()
