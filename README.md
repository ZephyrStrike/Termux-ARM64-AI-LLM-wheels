# Termux ARM64 (`android_24_arm64_v8a`) Prebuilt AI & LLM Python Wheels

![GitHub Downloads (all assets, latest release)](https://img.shields.io/github/downloads/ZephyrStrike/Termux-ARM64-AI-LLM-wheels/latest/total)
![GitHub contributors](https://img.shields.io/github/contributors/ZephyrStrike/Termux-ARM64-AI-LLM-wheels?style=plastic)
![GitHub License](https://img.shields.io/github/license/ZephyrStrike/Termux-ARM64-AI-LLM-wheels?style=plastic)
![GitHub Issues](https://img.shields.io/github/issues/ZephyrStrike/Termux-ARM64-AI-LLM-wheels?style=plastic&color=red)
![GitHub Issues](https://img.shields.io/github/issues-closed/ZephyrStrike/Termux-ARM64-AI-LLM-wheels?style=plastic)



Pre-compiled, Android-patched native Python wheels (`.whl`) built directly on **Android (`aarch64` / Bionic `libc`)** inside Termux.

Installing core AI and LLM packages on Android normally requires compiling heavy Rust (`pyo3` / `maturin` / `setuptools-rust`) and C++ (`CMake` / `OpenBLAS`) extensions from source—which often takes over an hour and fails due to `sys.platform == "android"` checks in Python 3.14 or missing `libpython3.14.so` dynamic symbol links (`PyBaseObject_Type`). All wheels in this repository are pre-patched and repackaged with valid `RECORD` hashes for instant, zero-compile installation.

---

## 📦 Included Prebuilt Wheels

| Package | Version | Wheel Filename | Upstream License | Acceleration & Android Patches |
| :--- | :--- | :--- | :--- | :--- |
| **`llama-cpp-python`** | `0.3.38` | `llama_cpp_python-0.3.38-py3-none-android_24_arm64_v8a.whl` | **MIT** | Generic ARMv8-A NEON (`-DGGML_NATIVE=OFF -DGGML_NEON=ON`) + OpenBLAS; patched `_ctypes_extensions.py` for `sys.platform == "android"` |
| **`tokenizers`** | `0.23.3` | `tokenizers-0.23.3-cp310-abi3-android_24_arm64_v8a.whl` | **Apache-2.0** | Rust `pyo3` (`ANDROID_API_LEVEL=24`); `patchelf` linked against `libpython3.14.so` |
| **`pydantic-core`** | `2.50.5` | `pydantic_core-2.50.5-cp314-cp314-android_24_arm64_v8a.whl` | **MIT** | Rust `pyo3` (`ANDROID_API_LEVEL=24`); `patchelf` linked against `libpython3.14.so` |
| **`tiktoken`** | `0.14.0` | `tiktoken-0.14.0-cp314-cp314-android_24_arm64_v8a.whl` | **MIT** | Rust `setuptools-rust` (`ANDROID_API_LEVEL=24`); `patchelf` linked against `libpython3.14.so` |

> **Why isn't `sentencepiece` included?** Modern Hugging Face models (Llama 3, Qwen 2.5, Gemma 2/3, Mistral, Phi) use Rust `tokenizers` (`tokenizer.json`), and `llama-cpp-python` uses its own built-in C++ tokenizer for `.gguf` models—making `sentencepiece` unnecessary for most on-device LLM workflows.

---

## 📱 Device & Environment Compatibility

### Supported Devices
* **Any 64-bit ARM (`aarch64` / `arm64-v8a`) Android Device:** Because `-DGGML_NATIVE=OFF` was used during compilation, these wheels use baseline **ARMv8-A + NEON** instructions and run on **any modern 64-bit Android phone or tablet** (Qualcomm Snapdragon, MediaTek Helio/Dimensity, Samsung Exynos, Google Tensor, Unisoc)—not just the host build device.
* **Android OS Version:** **Android 7.0 (API 24) through Android 16+**.
* **No Root Required:** Standard Termux user space (`u0_aXXX`) is sufficient to install and run all wheels.

### Build Toolchain Metadata
* **Host Kernel:** `Linux 6.6.118-android15-8` (`aarch64`, 4K page size)
* **Python Version:** `Python 3.14.10`
* **C/C++ Compiler & Linker:** `clang 21.1.8` / `ld.lld 21.1.8`
* **Rust Compiler:** `rustc 1.100.1`
* **Linear Algebra Backend:** `OpenBLAS` (via Termux User Repository)

---

## ⚠️ Important Compatibility Notes & Known Caveats

1. **Strict Python 3.14 Requirement:**
   Although `llama_cpp_python` (`py3-none`) and `tokenizers` (`cp310-abi3`) carry broader wheel tags, the native `.so` extensions inside `tokenizers`, `pydantic-core`, and `tiktoken` were patched with `patchelf --add-needed libpython3.14.so` to resolve `PyBaseObject_Type` on Android's dynamic linker. Ensure your Termux Python is on **3.14.x** (`pkg upgrade python`).
2. **Avoid Compiling `hf-xet` on Install:**
   Installing `tokenizers` normally triggers `pip` to pull `huggingface-hub` -> `hf-xet`, which attempts a slow Rust compilation from source. Follow the `--no-deps` installation commands below to bypass `hf-xet` cleanly.
3. **16 KB Page-Size Devices (Android 15/16 Flagships):**
   These wheels were compiled and tested on a **4 KB page-size** kernel. While Clang 21's `ld.lld` defaults to 16 KB-aligned ELF `LOAD` segments on `aarch64`, devices configured with **16 KB kernel page sizes** (e.g., Pixel 9 series or newer Snapdragon 8 Elite devices) may require verifying `dlopen` alignment if any dynamic library fails to load.
4. **32-Bit (`armv7l`) & x86 Emulators Not Supported:**
   These binaries will not run on 32-bit Android installations or x86/x86_64 Android Studio emulators.

---

## 🚀 Installation Instructions (Termux)

### 1. Install Required System Libraries
`llama-cpp-python` dynamically links against `libopenblas.so` and `libc++_shared.so`. Install them via Termux's package manager first:

```bash
pkg update && pkg upgrade -y
pkg install -y python tur-repo libc++
pkg install -y openblas
curl -fsSL https://githubusercontent.com | bash

```

### 2. Download & Install the Prebuilt Wheels
Download the `.whl` files from the **[Releases](../../releases)** page into a local directory (e.g., `~/wheels`), then install them using `--no-deps` followed by their lightweight pure-Python runtime dependencies:

```bash
# 1. Install the 4 precompiled native wheels (skips unnecessary Rust sub-builds like hf-xet)
pip install --no-deps --find-links=~/wheels llama-cpp-python tokenizers pydantic-core tiktoken

# 2. Install lightweight pure-Python runtime dependencies
pip install typing-extensions numpy diskcache jinja2 markupsafe annotated-types typing-inspection regex requests
```

---

## 🧪 Verification

Run a one-line import check in Termux to confirm all four native extensions load cleanly without missing symbol or platform errors:

```bash
python -c "import llama_cpp, tokenizers, pydantic_core, tiktoken; print('SUCCESS:', llama_cpp.__version__, tokenizers.__version__, pydantic_core.__version__, tiktoken.__version__)"
```

Expected output:
```text
SUCCESS: 0.3.38 0.23.3 2.50.5 0.14.0
```

---

## 📄 Licensing & Third-Party Notices

This repository redistributes compiled binaries of upstream open-source projects. Each wheel remains governed by its respective upstream license:

* **`llama-cpp-python`** — Copyright (c) Andrei Betlen — [MIT License](https://github.com)
* **`tokenizers`** — Copyright (c) Hugging Face — [Apache License 2.0](https://github.com)
* **`pydantic-core`** — Copyright (c) Samuel Colvin & Pydantic Contributors — [MIT License](https://github.com)
* **`tiktoken`** — Copyright (c) OpenAI — [MIT License](https://github.com)

**Disclaimer:** These prebuilt binaries are provided **"AS IS"**, without warranty of any kind, express or implied. If you redistribute these wheels in derivative projects, please retain the upstream copyright and license notices.
