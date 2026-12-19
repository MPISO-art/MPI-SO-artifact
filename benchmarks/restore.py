"""Reconstruct Congrad and Parallel Heat from verified upstream sources."""
import argparse
import hashlib
import json
import ssl
from pathlib import Path
from urllib.error import URLError
from urllib.request import urlopen

HERE = Path(__file__).resolve().parent
URLS = {
    "congrad.c": "https://www.cse.iitd.ac.in/~dheerajb/MPI/codes/day-3/c/congrad.c",
    "heat2d_mpi.c": "https://raw.githubusercontent.com/MohamadRachid/parallel-2d-heat-simulation/e7da7187a4a8d41e78fa55cbb1129c7585fd5d7b/src/heat2d_mpi.c",
}
CHAIN = {
    "int-yr2.pem": "f504663442f7a619127e8e12214a58a198599986d4ab42e22587d22af7e9e7eb",
    "root-yr-by-x1.pem": "b3858d7a4d598b4ab6ed2892a1b8c0ee035154876dd40a082a3b05387eea11a4",
}


def get(url, context=None):
    with urlopen(url, timeout=25, context=context) as response:
        if not response.url.startswith("https://"):
            raise ValueError("Expected HTTPS")
        return response.read(65537)


def fetch(name):
    try:
        return get(URLS[name])
    except URLError as exc:
        if name != "congrad.c" or not isinstance(exc.reason, ssl.SSLCertVerificationError):
            raise
    # Some mirrors omit the intermediate certificates. Keep TLS verification enabled.
    ctx = ssl.create_default_context()
    for file, digest in CHAIN.items():
        pem = get("https://letsencrypt.org/certs/gen-y/" + file)
        if hashlib.sha256(pem).hexdigest() != digest:
            raise ValueError("Certificate changed; supply the input with --upstream")
        ctx.load_verify_locations(cadata=pem.decode("ascii"))
    return get(URLS[name], ctx)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--upstream", type=Path, help="read congrad.c and heat2d_mpi.c locally")
    parser.add_argument("--out", type=Path, default=HERE / "generated")
    args = parser.parse_args()
    inputs = {}
    outputs = {}
    for path, spec in json.loads((HERE / "edits.json").read_text()).items():
        name = spec["source"]
        if name not in inputs:
            raw = (args.upstream / name).read_bytes() if args.upstream else fetch(name)
            inputs[name] = raw.decode().replace("\r\n", "\n")
        data = inputs[name]
        if hashlib.sha256(data.encode()).hexdigest() != spec["input_sha256"]:
            raise ValueError(f"Unexpected upstream revision: {name}")
        for start, stop, text in reversed(spec["edits"]):
            data = data[:start] + text + data[stop:]
        if hashlib.sha256(data.encode()).hexdigest() != spec["output_sha256"]:
            raise ValueError(f"Reconstruction failed: {path}")
        target = (args.out / path).resolve()
        if args.out.resolve() not in target.parents:
            raise ValueError(path)
        if target.exists() and target.read_bytes() != data.encode():
            raise FileExistsError(f"Local changes in {target}; choose a new --out directory")
        outputs[target] = data
    for target, data in outputs.items():
        target.parent.mkdir(exist_ok=True, parents=True)
        target.write_bytes(data.encode())
        print("Verified", target)


if __name__ == "__main__":
    main()
