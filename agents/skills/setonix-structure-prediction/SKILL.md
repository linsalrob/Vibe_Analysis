---
name: setonix-structure-prediction
description: "How to run biomolecular structure prediction and other GPU model ports on Setonix's MI250X GPUs (AlphaFold 3/af3jax, Boltz-2, Protenix, OpenDDE, ESMFold2, ColabFold, ProteinMPNN, MMseqs2-HIP) from gbouras13/setonix-ports containers, and where the licensed AlphaFold 3 parameters are staged. Use before installing, porting or running any structure-prediction model, or when AlphaFold 3 weights are needed."
---

# Setonix structure prediction

Part of the shared Pawsey agent guidance (`agents/AGENTS.md` in linsalrob/pawsey); loaded on demand to keep startup context small.

## Structure prediction and other GPU ports on Setonix

George Bouras maintains ports of biomolecular structure-prediction models to
Setonix's MI250X GPUs at **<https://github.com/gbouras13/setonix-ports>**. He
adds to it regularly, so **check the repository's current README rather than
this list** before concluding a model is unavailable or porting one yourself:

```bash
gh api repos/gbouras13/setonix-ports/readme --jq .content | base64 -d
```

At the time of writing it covers AlphaFold 3 (`af3jax`), Boltz-2, Protenix,
OpenDDE, ESMFold2, ColabFold, ProteinMPNN and a HIP build of MMseqs2, with
OpenFold3 flagged as coming. Each port is a container published to ghcr.io by
GitHub Actions, carrying the upstream model plus the patches, launcher and
size-dependent defaults it needs to be correct and fast on gfx90a.

**Prefer a port over a hand-rolled install.** These models fail on AMD in ways
that are not obvious and not always loud. Two examples from the repository: a
stock Boltz-2 pip install imports `cuequivariance_torch`, an NVIDIA-only fused
kernel, and dies; and above ~4,314 tokens hipBLASLt's default algorithm computes
AlphaFold 3's diffusion `pair_logits_projection` **wrongly, with no error**, so
chains misfold silently. The ports carry the fixes and name the digest they were
validated with.

Using one:

```bash
# pull in a job, not on a login node
sbatch --account=$PAWSEY_PROJECT slurm/pull_image.sbatch \
    ghcr.io/gbouras13/setonix-ports/af3jax:main /scratch/$PAWSEY_PROJECT/$USER/singularity
module load singularity/4.1.0-nohost      # binds /scratch, /software, /data/references
singularity exec $SIF af3jax check        # confirms GPU libraries came from the image
```

- **Never pass `--rocm`.** It binds the host's ROCm 6.3.0 libraries over the
  image's 7.2.4 ones, whose sonames match.
- Images contain **no model weights** (except ProteinMPNN, whose weights are MIT
  and part of upstream). Bind your own.

## AlphaFold 3 parameters

AlphaFold 3's code is open but its weights are not redistributable: DeepMind
grants them per request, so they are **not** on `/scratch/references`, which
carries only the AF3 sequence databases and AF2 parameters. Stage your own
granted copy in project or scratch storage:

- On Setonix, stage under `/scratch/$PAWSEY_PROJECT/$USER/af3_params/` (the
  directory `--model_dir` wants). Prefer `/scratch` over `$HOME`:
  `singularity/4.1.0-nohost` binds `/scratch`, `/software` and
  `/data/references`, and `$HOME` may not be bound.
- Keep a durable backup in object storage (e.g. Acacia via `module load
  rclone/1.68.1`, `rclone copy <remote>:<bucket>/af3.bin.zst ...`) because
  `/scratch` is purged after 21 days. Verify checksums after restoring rather
  than re-requesting or re-downloading the weights.
- `af3jax` wants the **directory** holding `af3.bin.zst`, not the file:
  `af3jax predict --model_dir <dir> ...`.
- These parameters are licensed per-grant and non-redistributable. Never copy
  them outside your authorised storage, into a container image, or into a
  repository.
