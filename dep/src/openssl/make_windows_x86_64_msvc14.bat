IF DEFINED VS140COMNTOOLS SET VCVARSALL="%VS140COMNTOOLS%..\..\VC\vcvarsall.bat"
IF DEFINED VCVARSALL GOTO FOUNDVS
SET "VSWHERE=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
IF NOT EXIST "%VSWHERE%" GOTO FOUNDVS
FOR /F "usebackq tokens=*" %%I IN (`"%VSWHERE%" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath`) DO SET VCVARSALL="%%~I\VC\Auxiliary\Build\vcvarsall.bat"
:FOUNDVS
SET target_lib_suffix=_msvc14
IF NOT DEFINED VCVARSALL (
  ECHO Can not find VC2015 or later installed!
  GOTO ERROR
)
CALL %VCVARSALL% amd64
@ECHO ON
PUSHD "%~dp0"
SET tmpdir=%~d0\tmp_3dstool_openssl
SET target=windows_x86_64
SET prefix=%tmpdir%\%target%
SET openssldir=%prefix%\ssl
FOR /F "usebackq delims=" %%V IN ("version.txt") DO SET version=%%V
RD /S /Q "%tmpdir%\%version%"
MD "%tmpdir%\%version%"
XCOPY "..\%version%" "%tmpdir%\%version%" /S /Y /Q || GOTO ERROR
PUSHD "%tmpdir%\%version%"
perl Configure VC-WIN64A no-shared no-asm --prefix="%prefix%" --openssldir="%openssldir%" || GOTO ERROR
nmake || GOTO ERROR
nmake install_sw || GOTO ERROR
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
