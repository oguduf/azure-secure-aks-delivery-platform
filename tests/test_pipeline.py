from pathlib import Path
import yaml
ROOT = Path(__file__).resolve().parents[1]

def test_pipeline_yaml_parses():
    for path in (ROOT / ".azuredevops").rglob("*.yml"):
        assert isinstance(yaml.safe_load(path.read_text()), dict)

def test_apply_uses_saved_plan():
    text = (ROOT / ".azuredevops/templates/terraform-apply.yml").read_text()
    assert "terraform apply -input=false" in text and "approved.tfplan" in text


def test_deployment_verifies_signature_before_apply():
    text = (ROOT / ".azuredevops/templates/aks-deploy.yml").read_text()
    assert text.index("cosign verify") < text.index("kubectl apply -f")
    assert "--certificate-identity" in text and "--certificate-oidc-issuer" in text


def test_storage_diagnostics_cover_both_services():
    for env in ("dev", "test", "prod"):
        text = (ROOT / "infrastructure/environments" / env / "main.tf").read_text()
        assert '"blobServices"' in text and '"queueServices"' in text
        assert all(category in text for category in ("StorageRead", "StorageWrite", "StorageDelete"))
