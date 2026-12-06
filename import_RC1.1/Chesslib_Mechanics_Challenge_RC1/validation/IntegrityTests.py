#!/usr/bin/env python3
"""Tests négatifs locaux des contrôles d'intégrité (aucun fichier réel altéré)."""
import tempfile
import unittest
from pathlib import Path
from integrity import digest, inventory, compare_inventory, compare_reference, verify_release

class IntegrityTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name)
        (self.root/'code.lean').write_text('def x := 1\n')
        (self.root/'SHA256SUMS').write_text(digest(self.root/'code.lean')+'  code.lean\n')
    def test_exact_release(self):
        self.assertEqual(verify_release(self.root), 1)
    def test_changed_source(self):
        (self.root/'code.lean').write_text('def x := 2\n')
        with self.assertRaises(SystemExit): verify_release(self.root)
    def test_extra_source(self):
        (self.root/'extra.lean').write_text('axiom bad : False\n')
        with self.assertRaises(SystemExit): verify_release(self.root)
    def test_duplicate_manifest_entry(self):
        p=self.root/'SHA256SUMS'; p.write_text(p.read_text()*2)
        with self.assertRaises(SystemExit): verify_release(self.root)
    def test_symbolic_link(self):
        (self.root/'link.lean').symlink_to(self.root/'code.lean')
        with self.assertRaises(SystemExit): verify_release(self.root)
    def test_receipt_detects_mutation(self):
        original=inventory(self.root)
        (self.root/'lakefile.lean').write_text('import Lake\n')
        with self.assertRaises(SystemExit): compare_inventory(self.root,original,'test')
    def test_cache_exclusion_js_inclusion(self):
        original=inventory(self.root)
        cache=self.root/'.lake/build/lib';cache.mkdir(parents=True)
        (cache/'code.olean').write_bytes(b'fake')
        self.assertEqual(compare_inventory(self.root,original,'test'),len(original))
        js=self.root/'.lake/build/js';js.mkdir()
        (js/'widget.js').write_text('test')
        with self.assertRaises(SystemExit): compare_inventory(self.root,original,'test')
    def test_reference_bytes(self):
        a=self.root/'a.json';b=self.root/'b.json';a.write_text('{"n": 1}\n');b.write_text('{"n": 1}\n')
        compare_reference(a,b)
        b.write_text('{"n":1}\n')
        with self.assertRaises(SystemExit): compare_reference(a,b)

if __name__ == '__main__': unittest.main(verbosity=2)
