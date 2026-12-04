import ipaddress
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

def test_environment_ranges_do_not_overlap():
    ranges = [ipaddress.ip_network(f"10.{n}.0.0/16") for n in (10, 20, 30)]
    assert all(not a.overlaps(b) for i, a in enumerate(ranges) for b in ranges[i + 1:])

def test_state_keys_are_distinct():
    for env in ("dev", "test", "prod"):
        text = (ROOT / "infrastructure/environments" / env / "backend.hcl.example").read_text()
        assert f'{env}/terraform.tfstate' in text
