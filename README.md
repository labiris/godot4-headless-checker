# Godot 4 Headless Checker

[日本語 (Japanese)](file:///home/yusuke/src/labo/godot-headless-checker/docs/README_JP.md)

A simple **Windows batch / Shell script** for verifying that a Godot 4.x project parses and builds cleanly in **headless mode**, without opening the editor.

## 🧩 Why this exists?

Typically, compilers return a non-zero exit code when they encounter an error. However, in **Godot 4.x**, the engine sometimes exits with **code 0** even if there are critical **Parse Errors** in scripts when running in `--headless` mode.

This behavior can break CI/CD pipelines (like GitHub Actions), as the build might be flagged as "successful" despite being broken.

This tool captures the engine's output and explicitly checks for the `"Parse Error:"` string to ensure your project is actually healthy.

---

## 🛠 Features

- Runs `godot --headless --quit` to parse-check all scripts.
- Saves logs to a timestamped file under `logs/`.
- Detects both non-zero exit codes and **“Parse Error:”** strings inside logs.
- Cross-platform support (Windows `.bat` & Linux/macOS `.sh`).

---

## 📂 Folder Structure

```text
your-godot-project/
├── project.godot
├── godot4_headless_checker.bat  (Windows)
├── godot4_headless_checker.sh   (Linux/macOS)
└── logs/
    └── build_log_YYYYMMDD_HHMMSS.txt
```

---

## ⚙️ Setup

### Windows

1. Copy `godot4_headless_checker.bat` to your project root.
2. Edit `GODOT_EXE` path in the script to point to your Godot executable.
3. Double-click to run.

### Linux / macOS

1. Copy `godot4_headless_checker.sh` to your project root.
2. Make it executable: `chmod +x godot4_headless_checker.sh`.
3. Run: `./godot4_headless_checker.sh`.

---

## ⚠️ Compatibility

- **Verified on**: Godot 4.5.1
- **Note**: Compatibility with versions newer than 4.5 is not guaranteed. If Godot fixes its exit code behavior in future releases, this script may become obsolete.

---

## 🧩 Alternatives & Superior Tools

If you need more advanced static analysis (linting/formatting), consider these tools:

- **[gdtoolkit](https://github.com/Scony/godot-gdscript-toolkit)**: The gold standard for GDScript linting (`gdlint`) and formatting (`gdformat`).
- **[Godot GDScript Linter](https://github.com/gift-of-gab/godot-gdscript-linter)**: A Godot editor addon for real-time linting.

### Why use this script instead?

- **Zero dependencies**: No Python, no pip, no addons required.
- **Engine-level check**: Uses the actual Godot compiler to verify integration.
- **Permanent Logs**: Keeps a history of build attempts in the `logs/` folder.

---

## 🧱 CI Integration Example

```yaml
- name: Run Headless Godot Parse Check
  run: |
    ./godot4_headless_checker.sh
    grep "Parse Error:" logs/build_log_*.txt && exit 1 || exit 0
```

---

## 📜 License

MIT License (c) 2026 labiris
