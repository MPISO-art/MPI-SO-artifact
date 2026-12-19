"""Build native MPI versions of the benchmark inputs."""
import argparse
import os
from pathlib import Path
import re
import shutil
import subprocess

HERE = Path(__file__).resolve().parent


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, default=HERE / "build")
    parser.add_argument("--generated", type=Path, default=HERE / "generated")
    parser.add_argument("--bundled-only", action="store_true", help="skip Congrad and Parallel Heat")
    args = parser.parse_args()
    out = args.out.resolve()
    out.mkdir(parents=True, exist_ok=True)
    cc = os.environ.get("MPICC", "mpicc")

    def compile_app(name, *files):
        print("Building", name, flush=True)
        subprocess.run([cc, "-O2", *files, "-lm", "-o", out/name], check=True)

    for label, samples, deviation, sources in [("S",1728,128,4), ("W",13824,256,8)]:
        folder = out / ("dt-src-" + label)
        folder.mkdir(exist_ok=True)
        for name in ("dt.c","DGraph.c","DGraph.h"):
            shutil.copyfile(HERE/"dt"/name, folder/name)
        header = (HERE/"dt/npbparams.h").read_text()
        for key, value in [("CLASS", repr(label)), ("NUM_SAMPLES", samples),
                           ("STD_DEVIATION", deviation), ("NUM_SOURCES", sources)]:
            header, n = re.subn(rf"^#define {key} .*", f"#define {key} {value}", header, flags=re.M)
            if n != 1:
                raise ValueError(key)
        (folder/"npbparams.h").write_text(header)
        compile_app("dt-" + label.lower(), folder/"dt.c", folder/"DGraph.c")
    for variant in ["blocking", "manual"]:
        adept = HERE / "adept" / variant
        main_file = "mpiso_stencil_manual_main.c" if variant == "manual" else "mpiso_stencil_main.c"
        # utils.h declares the same tentative signal flag in multiple translation units.
        compile_app("adept-"+variant, "-fcommon", "-DADEPT_STENCIL_POINTS=5", "-DREPS=100",
                    adept/main_file, adept/"stencil.c", adept/"utils.c")
        compile_app("poisson-"+variant, HERE/"poisson"/variant/"poisson_mpi.c")
        compile_app("prace-"+variant, "-DPRACE_HEAT_BLOCKING="+str(int(variant=="blocking")),
                    HERE/"prace/prace_heat.c")
    if not args.bundled_only:
        if not (args.generated / "congrad/test.c").is_file():
            raise SystemExit("Run restore.py first, or use --bundled-only.")
        compile_app("congrad", args.generated/"congrad/test.c")
        for variant in ["blocking","manual"]:
            compile_app("parallel-"+variant, args.generated/"parallel"/variant/"heat2d_mpi.c")


if __name__ == "__main__":
    main()
