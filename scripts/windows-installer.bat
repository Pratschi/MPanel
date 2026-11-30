@echo off
setlocal EnableExtensions DisableDelayedExpansion

if not defined LOCALAPPDATA goto localappdata_missing
if not defined TEMP goto temp_missing

where.exe powershell.exe >nul 2>nul
if errorlevel 1 goto powershell_missing
where.exe curl.exe >nul 2>nul
if errorlevel 1 goto curl_missing
where.exe php.exe >nul 2>nul
if errorlevel 1 goto php_missing

set "RELEASE_TAG="
for /f "usebackq delims=" %%V in (`powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -Command "$ProgressPreference='SilentlyContinue'; [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; try { $tag=(Invoke-RestMethod -Uri 'https://api.github.com/repos/Pratschi/MPanel/releases/latest').tag_name; if ($tag -notmatch '^v[0-9][A-Za-z0-9.+:~-]*$') { exit 1 }; $tag } catch { exit 1 }"`) do set "RELEASE_TAG=%%V"
if not defined RELEASE_TAG goto release_lookup_failed

set "VERSION=%RELEASE_TAG:~1%"
set "INSTALL_DIR=%LOCALAPPDATA%\Programs\MPanel"
set "WORK_DIR=%TEMP%\mpanel-installer-%RANDOM%-%RANDOM%"
mkdir "%WORK_DIR%" >nul 2>nul
if errorlevel 1 goto temp_directory_failed

set "DOWNLOAD_URL=https://github.com/Pratschi/MPanel/releases/download/%RELEASE_TAG%/mpanel-%VERSION%-windows-x86_64.exe"
curl.exe --fail --location --silent --show-error --retry 3 "%DOWNLOAD_URL%" --output "%WORK_DIR%\mpanel.exe"
if errorlevel 1 goto download_failed

set "BINARY_VERSION="
for /f "usebackq delims=" %%V in (`"%WORK_DIR%\mpanel.exe" --version`) do set "BINARY_VERSION=%%V"
if not "%BINARY_VERSION%"=="MPanel v%VERSION%" goto version_check_failed

if not exist "%INSTALL_DIR%" mkdir "%INSTALL_DIR%"
if errorlevel 1 goto install_directory_failed
copy /b /y "%WORK_DIR%\mpanel.exe" "%INSTALL_DIR%\mpanel.exe" >nul
if errorlevel 1 goto copy_failed

set "MPANEL_INSTALL_DIR=%INSTALL_DIR%"
powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -Command "$dir=[IO.Path]::GetFullPath($env:MPANEL_INSTALL_DIR); $path=[Environment]::GetEnvironmentVariable('Path','User'); $entries=@($path -split ';' | Where-Object { $_ }); if (-not ($entries | Where-Object { $_.TrimEnd('\') -ieq $dir.TrimEnd('\') })) { if ([string]::IsNullOrWhiteSpace($path)) { $newPath=$dir } else { $newPath=$path.TrimEnd(';') + ';' + $dir }; [Environment]::SetEnvironmentVariable('Path',$newPath,'User') }"
if errorlevel 1 goto path_update_failed

echo Installed MPanel %VERSION% to "%INSTALL_DIR%\mpanel.exe".
echo Open a new terminal to use the mpanel command.
rmdir /s /q "%WORK_DIR%" >nul 2>nul
exit /b 0

:localappdata_missing
echo Error: LOCALAPPDATA is not defined. 1>&2
goto failed

:temp_missing
echo Error: TEMP is not defined. 1>&2
goto failed

:powershell_missing
echo Error: PowerShell is required. 1>&2
goto failed

:curl_missing
echo Error: curl.exe is required. 1>&2
goto failed

:php_missing
echo Error: PHP CLI must be installed and php.exe must be on PATH. 1>&2
goto failed

:release_lookup_failed
echo Error: Could not determine a valid latest MPanel release from GitHub. 1>&2
goto failed

:temp_directory_failed
echo Error: Could not create the temporary download directory. 1>&2
goto failed

:download_failed
echo Error: Could not download the MPanel Windows release asset. 1>&2
goto failed

:version_check_failed
echo Error: The downloaded executable version does not match release %RELEASE_TAG%. 1>&2
goto failed

:install_directory_failed
echo Error: Could not create "%INSTALL_DIR%". 1>&2
goto failed

:copy_failed
echo Error: Could not install MPanel to "%INSTALL_DIR%". 1>&2
goto failed

:path_update_failed
echo Error: MPanel was installed, but could not add its directory to the user PATH. 1>&2
goto failed

:failed
if defined WORK_DIR if exist "%WORK_DIR%" rmdir /s /q "%WORK_DIR%" >nul 2>nul
exit /b 1
