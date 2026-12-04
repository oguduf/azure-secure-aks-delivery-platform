from pathlib import Path
import yaml
ROOT = Path(__file__).resolve().parents[1]

def test_pipeline_yaml_parses():
    for path in (ROOT / ".azuredevops").rglob("*.yml"):
        assert isinstance(yaml.safe_load(path.read_text()), dict)

def test_apply_uses_saved_plan():
    text = (ROOT / ".azuredevops/templates/terraform-apply.yml").read_text()
    assert "terraform apply -input=false" in text and "approved.tfplan" in text
