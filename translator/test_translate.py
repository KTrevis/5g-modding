import unittest

from translate import build_html, localize, project


class TranslationTest(unittest.TestCase):
    def test_existing_translation(self):
        data = project({"a": "One", "b": "Two"}, "fr", {"a": "Un"})
        self.assertEqual(data["entries"]["a"], {"source": "One", "translation": "Un"})
        self.assertEqual(data["entries"]["b"]["translation"], "")

    def test_update_preserves_review_source(self):
        old = project({"a": "Old", "b": "Before"}, "fr", {"a": "Ancien"})
        data = project({"a": "New", "b": "After", "c": "Added"}, "fr", {}, old)
        self.assertEqual(data["entries"]["a"], old["entries"]["a"])
        self.assertEqual(data["entries"]["b"]["source"], "After")
        self.assertEqual(data["entries"]["c"]["translation"], "")
        with self.assertRaises(ValueError):
            project({}, "it", {}, old)

    def test_script_escape(self):
        self.assertNotIn("</script><script>alert", build_html({"a": "</script><script>alert(1)"}))

    def test_catalog(self):
        base = localize.check(localize.ROOT)
        self.assertIn("msg.44.33", base)
        self.assertIn("safari.ball", base)


if __name__ == "__main__":
    unittest.main()
