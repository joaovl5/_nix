_: {
  lav.storage.src_ignore_patterns = _: [
    # Curated from ~/src/**/.gitignore.
    # Keep this limited to generated artifacts and local cache directories.
    # .git syncing is intentional; it is intentionally omitted from ignore patterns.
    # Deliberately do not exclude env/config files such as .env, .npmrc, or .python-version.
    ".DS_Store"
    "(?d)__pycache__"
    "(?d)*.py[oc]"
    "(?d).pytest_cache"
    "(?d).ruff_cache"
    "(?d).mypy_cache"
    ".venv"
    "venv"
    "(?d)node_modules"
    "(?d)dist"
    "build"
    "coverage"
    "tmp"
    ".next"
    "out"
    "target"
    "/my/oops/jober/src-rs/.build"
    "/wrk/sics/hydra/legacy/on-hydra-bom/scripts/infinity_data/huggingface/hub"
    "/wrk/sics/hydra/on-hydra-app/ormlogs.log"
    "/my/tools/operator/old_python/tmp-docs/tree_structure_analysis/sqlite-tree-bench"
  ];
}
