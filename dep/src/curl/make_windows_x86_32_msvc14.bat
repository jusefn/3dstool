IF DEFINED VS140COMNTOOLS SET GENERATOR="Visual Studio 14 2015"
IF DEFINED GENERATOR GOTO FOUNDVS
SET "VSWHERE=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
IF NOT EXIST "%VSWHERE%" GOTO FOUNDVS
FOR /F "usebackq tokens=1 delims=." %%I IN (`"%VSWHERE%" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationVersion`) DO SET vsmajor=%%I
FOR /F "usebackq tokens=*" %%I IN (`"%VSWHERE%" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property catalog_productLineVersion`) DO SET vsyear=%%I
IF DEFINED vsmajor SET GENERATOR="Visual Studio %vsmajor% %vsyear%"
:FOUNDVS
SET target_lib_suffix=_msvc14
IF NOT DEFINED GENERATOR (
  ECHO Can not find VC2015 or later installed!
  GOTO ERROR
)
PUSHD "%~dp0"
SET rootdir=%~dp0
SET rootdir=%rootdir:~0,-1%
SET tmpdir=%~d0\tmp_libsundaowen_curl_with_openssl
SET target=windows_x86_32
SET prefix=%tmpdir%\%target%
FOR /F "usebackq delims=" %%V IN ("version.txt") DO SET version=%%V
RD /S /Q "%tmpdir%\%version%"
MD "%tmpdir%\%version%"
XCOPY "..\%version%" "%tmpdir%\%version%" /S /Y /Q || GOTO ERROR
PUSHD "%tmpdir%\%version%"
RD /S /Q build
MD build
CD build
cmake -C "%rootdir%\CMakeLists-MSVC.txt" -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_CURL_EXE=OFF -DBUILD_SHARED_LIBS=OFF -DCURL_STATIC_CRT=ON -DENABLE_INET_PTON=OFF -DCMAKE_USE_WINSSL=ON -DCURL_ZLIB=OFF -DCMAKE_USE_LIBSSH2=OFF -DHAVE_LIBIDN2=OFF -DHAVE_IDN2_H=OFF -DBUILD_TESTING=OFF -DCMAKE_INSTALL_PREFIX="%prefix%" -G %GENERATOR% -A Win32 .. || GOTO ERROR
cmake --build . --target install --config Release --clean-first || GOTO ERROR
POPD
MD "..\..\include\%target%"
XCOPY "%prefix%\include" "..\..\include\%target%" /S /Y || GOTO ERROR
MD "..\..\lib\%target%%target_lib_suffix%"
COPY /Y "%prefix%\lib\*.lib" "..\..\lib\%target%%target_lib_suffix%" || GOTO ERROR
POPD
RD /S /Q "%tmpdir%"
EXIT /B 0

:ERROR
ECHO Build failed!
EXIT /B 1
