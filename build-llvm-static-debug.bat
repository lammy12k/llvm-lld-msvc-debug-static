@echo off
setlocal enabledelayedexpansion

set "SRC_DIR=%~dp0llvm"
set "DEFAULT_INSTALL_DIR=%~dp0install"

if not exist "%SRC_DIR%\CMakeLists.txt" (
    echo [ERROR] Could not find "%SRC_DIR%\CMakeLists.txt".
    echo Place this script in the root of your extracted llvm-project source folder.
    exit /b 1
)

set "INSTALL_DIR=%~1"
if not defined INSTALL_DIR (
    set /p "INSTALL_DIR=Enter install directory [Default: %DEFAULT_INSTALL_DIR%]: "
)
if not defined INSTALL_DIR (
    set "INSTALL_DIR=%DEFAULT_INSTALL_DIR%"
)

set "INSTALL_DIR=%INSTALL_DIR:"=%"
set "BUILD_DIR=%~dp0build-sdx64-static"

echo [INFO] Source directory : %SRC_DIR%
echo [INFO] Build directory  : %BUILD_DIR%
echo [INFO] Install directory: %INSTALL_DIR%
echo.

set "VSWHERE=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
if not exist "%VSWHERE%" (
    echo [ERROR] vswhere.exe not found. Make sure Visual Studio Build Tools are installed.
    exit /b 1
)

for /f "usebackq tokens=*" %%i in (`"%VSWHERE%" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath`) do (
    set "VS_PATH=%%i"
)

if not defined VS_PATH (
    echo [ERROR] Visual Studio C++ x64 toolset not found.
    exit /b 1
)

echo [INFO] Loading MSVC x64 environment from: %VS_PATH%
call "%VS_PATH%\VC\Auxiliary\Build\vcvars64.bat"
if errorlevel 1 exit /b 1

echo [INFO] Configuring LLVM + LLD with /MTd...
cmake -S "%SRC_DIR%" -B "%BUILD_DIR%" -G Ninja ^
  -DCMAKE_BUILD_TYPE=Debug ^
  -DCMAKE_INSTALL_PREFIX="%INSTALL_DIR%" ^
  -DBUILD_SHARED_LIBS=OFF ^
  -DCMAKE_MSVC_RUNTIME_LIBRARY=MultiThreadedDebug ^
  -DLLVM_ENABLE_PROJECTS="lld" ^
  -DLLVM_TARGETS_TO_BUILD="X86" ^
  -DLLVM_OPTIMIZED_TABLEGEN=ON ^
  -DLLVM_ENABLE_ASSERTIONS=ON ^
  -DLLVM_INCLUDE_TOOLS=ON ^
  -DLLVM_BUILD_TOOLS=OFF ^
  -DLLVM_INCLUDE_TESTS=OFF ^
  -DLLVM_BUILD_TESTS=OFF ^
  -DLLVM_PARALLEL_LINK_JOBS=1

if errorlevel 1 (
    echo [ERROR] CMake configuration failed.
    exit /b 1
)

echo [INFO] Building and installing LLVM + LLD...
cmake --build "%BUILD_DIR%" --target install install-lld
if errorlevel 1 (
    echo [ERROR] Build or install failed.
    exit /b 1
)

echo.
echo [SUCCESS] Pure /MTd LLVM + LLD installed to: %INSTALL_DIR%
echo [TIP] You can now delete "%BUILD_DIR%" to reclaim disk space.
endlocal
