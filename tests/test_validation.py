import os
import subprocess
import sys
import unittest


class TestComponentIntegrity(unittest.TestCase):
    def test_readme_exists(self):
        self.assertTrue(os.path.exists("README.md"), "README.md must be present")

    def test_makefile_exists(self):
        self.assertTrue(os.path.exists("Makefile"), "Makefile must be present")

    def test_ci_workflow_exists(self):
        self.assertTrue(os.path.exists(".github/workflows/ci.yml"), "CI workflow must be present")

    def test_backend_examples_exist(self):
        self.assertTrue(os.path.exists("terraform/environments/production/backend.tf.example"))
        self.assertTrue(os.path.exists("terraform/environments/staging/backend.tf.example"))

    def test_environment_template_exists(self):
        self.assertTrue(os.path.exists("config/production.env.example"), "Env template must be present")

    def test_gitattributes_exists(self):
        self.assertTrue(os.path.exists(".gitattributes"), ".gitattributes must be present")

    def test_security_policy_exists(self):
        self.assertTrue(os.path.exists("SECURITY.md"), "SECURITY.md must be present")

    def test_architecture_svg_exists(self):
        self.assertTrue(os.path.exists("docs/architecture.svg"), "docs/architecture.svg must be present")
        with open("docs/architecture.svg", "r", encoding="utf-8") as f:
            content = f.read()
            self.assertIn("#ffffff", content, "Architecture SVG must have strict white background")
            self.assertIn("<svg", content, "Valid SVG root element required")

    def test_infracost_manifests(self):
        manifests = [
            ".infracost.yml",
            "infracost-usage.yml",
            "config/cost-policy.json",
            "scripts/cost-threshold-check.py",
            ".github/workflows/infracost.yml",
            "terraform/environments/production/main.tf",
            "terraform/environments/staging/main.tf",
        ]
        for m in manifests:
            self.assertTrue(os.path.exists(m), f"Manifest {m} must be present")
            with open(m, "r", encoding="utf-8") as f:
                self.assertGreater(len(f.read().strip()), 0, f"Manifest {m} must not be empty")

    def test_cost_threshold_script_execution(self):
        env = dict(os.environ)
        env["PYTHONIOENCODING"] = "utf-8"
        res = subprocess.run(
            [sys.executable, "scripts/cost-threshold-check.py"],
            capture_output=True,
            text=True,
            encoding="utf-8",
            env=env,
        )
        self.assertEqual(res.returncode, 0, f"Script should exit 0 on simulation. Output: {res.stdout} {res.stderr}")
        self.assertIn("FinOps Cost Threshold Policy", res.stdout)


if __name__ == "__main__":
    unittest.main()
