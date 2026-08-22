from pathlib import Path
from qdk import qsharp

# Adaptive profile is safer for this program because its returned Int
# depends on measurement outcomes.
qsharp.init(target_profile=qsharp.TargetProfile.Adaptive_RI)

script_dir = Path(__file__).parent
qsharp_source = (script_dir / "subsetsumQIR.qs").read_text(encoding="utf-8")
qsharp.eval(qsharp_source)

# Compile the quantum operation rather than Main().
qir = qsharp.compile("QuantumSubsetSum.RunOnce(8, 4)")

# Save textual LLVM QIR.
Path("subset_sum.ll").write_text(str(qir), encoding="utf-8")

print("QIR generated: subset_sum.ll")