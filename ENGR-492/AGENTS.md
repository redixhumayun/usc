# ENGR 492 folder — working conventions

This folder holds course administration material (rosters, grading, correspondence), not a software project. Scripts written here are throwaway utilities for one-off tasks (reading/writing xlsx, csv, docx), not a maintained codebase.

## Python packages

Never install packages globally or into the pyenv/system Python (`pip install <pkg>` with no environment active). Use `uv` instead, which is already installed:

```
uv run --with openpyxl python script.py
uv run --with openpyxl python -c "..."
```

This creates an isolated, ephemeral environment per invocation — cached by `uv`, so repeat runs are fast — without touching global site-packages. Add more `--with <pkg>` flags as needed for other dependencies.

Do not create a persistent `.venv` for this folder unless a real recurring project justifies it. For ad hoc scripts, ephemeral `uv run --with` is preferred over a committed virtual environment.
