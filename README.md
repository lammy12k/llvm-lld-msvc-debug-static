# LLVM & LLD Static Debug SDK for Windows x64 (`/MTd`)

Pre-built static **Debug** (`MultiThreadedDebug` / `/MTd`) C++ headers, `.lib` archives, and CMake configuration files for **LLVM** and **LLD** on Windows x64 (MSVC).

Official LLVM Windows releases only ship Release (`/MD`) binaries and omit C++ development headers/libraries. This repository provides ready-to-link Debug SDK archives under **Releases** alongside the exact build script used to generate them.

---

## Pre-Built Downloads (Recommended)

Download the pre-compiled `.tar.zst` archive from the **[Releases](../../releases)** page and extract it to a clean path without spaces (e.g., `C:\llvm-23.1.7-mtd-debug`):

```powershell
mkdir C:\llvm-23.1.7-mtd-debug
tar --zstd -xf llvm-23.1.7-windows-x64-msvc-mtd-debug.tar.zst -C C:\llvm-23.1.7-mtd-debug
```

### Build Specifications
* **Architecture:** Windows `x64` (`X86` target backend)
* **Configuration:** `Debug` (`_ITERATOR_DEBUG_LEVEL=2`)
* **Linkage:** Static libraries (`BUILD_SHARED_LIBS=OFF`)
* **MSVC Runtime:** Static Debug CRT (`/MTd`, `CMAKE_MSVC_RUNTIME_LIBRARY=MultiThreadedDebug`)
* **Included Projects:** `LLVM` + `LLD` (`lldCommon`, `lldCOFF`, `lldELF`, `lldMachO`, `lldWasm`, `lldMinGW`)
* **Assertions:** Enabled (`LLVM_ENABLE_ASSERTIONS=ON`)
* **Compiler Toolset:** Built with MSVC `14.52` (`_MSC_VER=1952`). Ensure your project links with the same or a newer MSVC toolset.

---

## CMake Integration

Because these libraries are compiled against the static Debug runtime (`/MTd`), your CMake project **must** also use `MultiThreadedDebug` (`/MTd`) in Debug mode:

```cmake
cmake_minimum_required(VERSION 3.20)
project(MyCompiler LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Match LLVM/LLD's static Debug CRT (/MTd)
set(CMAKE_MSVC_RUNTIME_LIBRARY "MultiThreaded<<CONFIG:Debug>:Debug>")

find_package(LLVM REQUIRED CONFIG)
find_package(LLD REQUIRED CONFIG)

add_executable(my_compiler main.cpp)

target_include_directories(my_compiler PRIVATE
    \({LLVM_INCLUDE_DIRS}\){LLD_INCLUDE_DIRS}
)
target_compile_definitions(my_compiler PRIVATE
    \({LLVM_DEFINITIONS_LIST}\){LLD_DEFINITIONS_LIST}
)

llvm_map_components_to_libnames(llvm_libs core support native)

target_link_libraries(my_compiler PRIVATE
    \${llvm_libs}
    lldCommon
    lldCOFF
    lldELF
)
```

Configure and build:

```powershell
cmake -B build -DLLVM_DIR="C:/llvm-23.1.7-mtd-debug/lib/cmake/llvm" -DLLD_DIR="C:/llvm-23.1.7-mtd-debug/lib/cmake/lld"
cmake --build build --config Debug
```

---

## Building Any LLVM Version From Source Yourself

### Prerequisites
* **Visual Studio 2022 / 2026** (or VS Build Tools) with the **Desktop development with C++** workload (`cl.exe`, `vswhere.exe`)
* **CMake** (`>= 3.20`) and **Ninja** in your `PATH`
* ~45 GB of temporary disk space during compilation (reclaimable once installed)

### Steps
1. Download `llvm-project-<version>.src.tar.xz` from the [official LLVM GitHub Releases](https://github.com) and extract it.
2. Copy `build-llvm-static-debug.bat` from this repository into the root of the extracted `llvm-project-<version>.src` folder (alongside `llvm/`, `lld/`, `clang/`, etc.).
3. Run the script and specify your desired output folder:
   ```powershell
   .\build-llvm-static-debug.bat "C:\llvm-custom-install"
   ```
   *(Or run `.\build-llvm-static-debug.bat` with no arguments to enter the path interactively.)*
4. Once `[SUCCESS]` prints, delete the temporary `build-sdx64-static` folder to reclaim disk space.

---

## License

The build scripts in this repository are licensed under the **Apache License 2.0**. Pre-built LLVM and LLD binaries are distributed under the **Apache License 2.0 with LLVM Exceptions** (see `LICENSE.TXT` inside each release archive).
