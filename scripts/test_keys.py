"""The key scripts: a new key beside the old one, and nothing of the admin lost."""

import hashlib
import re
import tempfile
import unittest
from pathlib import Path

from gateway_keys import GatewayKeyGenerator
from stack_secrets import StackSecretGenerator


class GatewayKeysTest(unittest.TestCase):
    def setUp(self) -> None:
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.keys = GatewayKeyGenerator(Path(folder.name))
        self.keys.generate()

    def raw(self, name: str) -> str:
        return (self.keys.output_dir / f"{name}.env").read_text().split("=", 1)[1].strip()

    def entry(self, raw: str) -> str:
        """The entry of a key in keys.yaml; empty: the gateway does not know it."""
        digest = hashlib.sha256(raw.encode()).hexdigest()
        entries = self.keys.keys_file.read_text().split("  - name: ")
        return next((entry for entry in entries if digest in entry), "")

    def test_rotate(self) -> None:
        old, other = self.raw("rag-lab"), self.entry(self.raw("memory-lab"))
        self.keys.rotate("rag-lab", 24)
        new = self.raw("rag-lab")
        self.assertNotEqual(old, new)
        self.assertIn("expires_at", self.entry(old))
        self.assertNotIn("expires_at", self.entry(new))
        self.assertEqual(other, self.entry(self.raw("memory-lab")))

    def test_an_ended_key_leaves_the_file(self) -> None:
        old = self.raw("rag-lab")
        self.keys.rotate("rag-lab", 0)
        self.keys.rotate("memory-lab", 24)
        self.assertEqual("", self.entry(old))
        names = re.findall(r"name: (\S+)", self.keys.keys_file.read_text())
        self.assertEqual(len(GatewayKeyGenerator.SERVICES) + 1, len(names))

    def test_a_stop_at_once_also_stops_the_keys_before(self) -> None:
        first = self.raw("rag-lab")
        self.keys.rotate("rag-lab", 24)
        later = self.end(first)
        self.keys.rotate("rag-lab", 48)
        self.assertEqual(later, self.end(first))
        self.keys.rotate("rag-lab", 0)
        self.assertLess(self.end(first), later)

    def end(self, raw: str) -> str:
        return re.search(r"expires_at: '(.+?)'", self.entry(raw))[1]

    def test_force_makes_every_key_new(self) -> None:
        old = self.raw("studio-core")
        self.keys.generate()
        self.assertEqual("", self.entry(old))


class StackSecretsTest(unittest.TestCase):
    def test_force_keeps_the_lines_of_the_admin(self) -> None:
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / "review-lab.env"
            StackSecretGenerator(Path(folder)).generate()
            before = path.read_text()
            path.write_text(before + "GITHUB_TOKEN=made-up\n")
            StackSecretGenerator(Path(folder)).generate(force=True)
            after = path.read_text()
        self.assertIn("GITHUB_TOKEN=made-up\n", after)
        # GitHub knows this one: only a person can change it on both sides.
        self.assertIn(before, after)
        self.assertEqual(1, after.count("GITHUB_WEBHOOK_SECRET="))

    def test_force_changes_what_only_the_stack_knows(self) -> None:
        with tempfile.TemporaryDirectory() as folder:
            files = StackSecretGenerator(Path(folder))
            files.generate()
            before = {path.name: path.read_text() for path in Path(folder).iterdir()}
            files.generate(force=True)
            after = {path.name: path.read_text() for path in Path(folder).iterdir()}
        same = {name for name in before if before[name] == after[name]}
        self.assertEqual({"grafana.env", "review-lab.env"}, same)
        admin = re.search(r"STUDIO_ADMIN_PASSWORD=(.+)", before["studio.env"])[0]
        self.assertIn(admin, after["studio.env"])


if __name__ == "__main__":
    unittest.main()
