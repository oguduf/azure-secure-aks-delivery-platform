from pathlib import Path
import yaml
ROOT = Path(__file__).resolve().parents[1]

def test_deployment_security_and_probes():
    value = yaml.safe_load((ROOT / "kubernetes/base/deployment.yaml").read_text())
    container = value["spec"]["template"]["spec"]["containers"][0]
    assert not container["securityContext"]["allowPrivilegeEscalation"]
    assert "readinessProbe" in container and "livenessProbe" in container

def test_overlays_exist():
    assert all((ROOT / f"kubernetes/overlays/{e}/kustomization.yaml").exists() for e in ("dev", "test", "prod"))
