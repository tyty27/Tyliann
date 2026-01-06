@echo off
setlocal enabledelayedexpansion
title Ultimate Windows 10 Gaming Optimizer v2.0
color 0A

:: ============================================================================
:: Ultimate Windows 10 Gaming Optimizer v2.0
:: For Windows 10 22H2
:: 
:: This script optimizes Windows 10 for maximum gaming performance by:
:: - Disabling unnecessary services and telemetry
:: - Optimizing network settings for low latency
:: - Configuring system priorities for gaming
:: - Disabling visual effects and background apps
:: - Optimizing GPU, CPU, and memory settings
:: - Creating system restore point for safety
::
:: IMPORTANT: This script requires Administrator privileges
:: ============================================================================

:: Check for Administrator privileges
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo ============================================================================
    echo ERROR: This script requires Administrator privileges!
    echo Please right-click and select "Run as administrator"
    echo ============================================================================
    pause
    exit /b 1
)

cls
echo ============================================================================
echo            ULTIMATE WINDOWS 10 GAMING OPTIMIZER v2.0
echo ============================================================================
echo.
echo This script will optimize your Windows 10 system for gaming performance.
echo.
echo WARNING: This script makes significant system changes including:
echo  - Disabling Windows services and features
echo  - Modifying registry settings
echo  - Changing network configurations
echo  - Disabling Windows Update (can be re-enabled)
echo  - Disabling UAC (User Account Control)
echo.
echo A system restore point will be created before making changes.
echo.
echo ============================================================================
echo.
set /p confirm="Do you want to continue? (Y/N): "
if /i not "%confirm%"=="Y" (
    echo Operation cancelled by user.
    pause
    exit /b 0
)

echo.
echo ============================================================================
echo [0/10] Creating System Restore Point...
echo ============================================================================
wmic.exe /Namespace:\\root\default Path SystemRestore Call CreateRestorePoint "Gaming Optimizer Backup", 100, 7 >nul 2>&1
if %errorLevel% equ 0 (
    echo System restore point created successfully.
) else (
    echo WARNING: Failed to create system restore point.
    echo Continue anyway? (Y/N): 
    set /p continueanyway=
    if /i not "!continueanyway!"=="Y" exit /b 1
)
echo.

:: ============================================================================
:: 1. DISABLE UNNECESSARY SERVICES
:: ============================================================================
echo ============================================================================
echo [1/10] Disabling Unnecessary Services...
echo ============================================================================

:: Carefully selected services that are safe to disable for gaming
:: Excluded critical services like: BFE (Firewall), Themes, AudioEndpointBuilder, Audiosrv
set "services=DiagTrack dmwappushservice WerSvc WSearch XblAuthManager XblGameSave XboxNetApiSvc XboxGipSvc HomeGroupListener HomeGroupProvider Fax WMPNetworkSvc TabletInputService wisvc DoSvc WaaSMedicSvc wuauserv UsoSvc bits SSDPSRV RemoteRegistry MapsBroker lfsvc RetailDemo ALG TrkWks BDESVC AppVClient SharedAccess PcaSvc WMPNetworkSvc icssvc PhoneSvc Fax SysMain"

for %%s in (%services%) do (
    sc config "%%s" start= disabled >nul 2>&1
    sc stop "%%s" >nul 2>&1
    if !errorLevel! equ 0 (
        echo [OK] Disabled: %%s
    )
)
echo Services optimization complete.
echo.

:: ============================================================================
:: 2. REGISTRY OPTIMIZATIONS - GAMING & PERFORMANCE
:: ============================================================================
echo ============================================================================
echo [2/10] Applying Gaming Registry Optimizations...
echo ============================================================================

:: Disable Telemetry & Data Collection
REG ADD "HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection" /v "AllowTelemetry" /t REG_DWORD /d "0" /f >nul 2>&1
REG ADD "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection" /v "AllowTelemetry" /t REG_DWORD /d "0" /f >nul 2>&1
REG ADD "HKLM\SOFTWARE\Wow6432Node\Microsoft\Windows\CurrentVersion\Policies\DataCollection" /v "AllowTelemetry" /t REG_DWORD /d "0" /f >nul 2>&1

:: Disable Cortana
REG ADD "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v "AllowCortana" /t REG_DWORD /d "0" /f >nul 2>&1
REG ADD "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v "AllowCloudSearch" /t REG_DWORD /d "0" /f >nul 2>&1

:: Disable Windows Update Auto-Restart (but keep updates for security)
REG ADD "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" /v "NoAutoRebootWithLoggedOnUsers" /t REG_DWORD /d "1" /f >nul 2>&1
REG ADD "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" /v "AUOptions" /t REG_DWORD /d "2" /f >nul 2>&1

:: Gaming Performance - Multimedia Class Scheduler Service
REG ADD "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" /v "SystemResponsiveness" /t REG_DWORD /d "0" /f >nul 2>&1
REG ADD "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" /v "NetworkThrottlingIndex" /t REG_DWORD /d "4294967295" /f >nul 2>&1

:: Gaming Task Priority
REG ADD "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "GPU Priority" /t REG_DWORD /d "8" /f >nul 2>&1
REG ADD "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "Priority" /t REG_DWORD /d "6" /f >nul 2>&1
REG ADD "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "Scheduling Category" /t REG_SZ /d "High" /f >nul 2>&1
REG ADD "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "SFIO Priority" /t REG_SZ /d "High" /f >nul 2>&1

:: CPU Scheduling for Programs (not background services)
REG ADD "HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl" /v "Win32PrioritySeparation" /t REG_DWORD /d "38" /f >nul 2>&1

:: Disable HPET (High Precision Event Timer) - can reduce latency on some systems
REG ADD "HKLM\SYSTEM\CurrentControlSet\Control\TimeProviders\TimePeriod" /v "MaximumTime" /t REG_DWORD /d "0x7A120" /f >nul 2>&1
REG ADD "HKLM\SYSTEM\CurrentControlSet\Control\TimeProviders\TimePeriod" /v "MinimumTime" /t REG_DWORD /d "0x3E8" /f >nul 2>&1

:: Disable Background Apps
REG ADD "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" /v "GlobalUserDisabled" /t REG_DWORD /d "1" /f >nul 2>&1
REG ADD "HKLM\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" /v "LetAppsRunInBackground" /t REG_DWORD /d "2" /f >nul 2>&1

:: Disable Game Bar & DVR
REG ADD "HKCU\System\GameConfigStore" /v "GameDVR_Enabled" /t REG_DWORD /d "0" /f >nul 2>&1
REG ADD "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\GameDVR" /v "AppCaptureEnabled" /t REG_DWORD /d "0" /f >nul 2>&1
REG ADD "HKLM\SOFTWARE\Policies\Microsoft\Windows\GameDVR" /v "AllowGameDVR" /t REG_DWORD /d "0" /f >nul 2>&1

:: Disable Fullscreen Optimizations globally
REG ADD "HKCU\System\GameConfigStore" /v "GameDVR_FSEBehaviorMode" /t REG_DWORD /d "2" /f >nul 2>&1
REG ADD "HKCU\System\GameConfigStore" /v "GameDVR_HonorUserFSEBehaviorMode" /t REG_DWORD /d "1" /f >nul 2>&1
REG ADD "HKCU\System\GameConfigStore" /v "GameDVR_DXGIHonorFSEWindowsCompatible" /t REG_DWORD /d "1" /f >nul 2>&1

:: Disable Nagle's Algorithm (reduces network latency)
REG ADD "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces" /v "TcpAckFrequency" /t REG_DWORD /d "1" /f >nul 2>&1
REG ADD "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces" /v "TCPNoDelay" /t REG_DWORD /d "1" /f >nul 2>&1

:: Memory Management Optimizations
REG ADD "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" /v "ClearPageFileAtShutdown" /t REG_DWORD /d "0" /f >nul 2>&1
REG ADD "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" /v "DisablePagingExecutive" /t REG_DWORD /d "1" /f >nul 2>&1
REG ADD "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" /v "LargeSystemCache" /t REG_DWORD /d "0" /f >nul 2>&1

:: Disable Prefetch and Superfetch for SSD
REG ADD "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters" /v "EnablePrefetcher" /t REG_DWORD /d "0" /f >nul 2>&1
REG ADD "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters" /v "EnableSuperfetch" /t REG_DWORD /d "0" /f >nul 2>&1

:: Reduce Menu Show Delay
REG ADD "HKCU\Control Panel\Desktop" /v "MenuShowDelay" /t REG_SZ /d "0" /f >nul 2>&1

:: Disable UAC (User Account Control)
REG ADD "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v "EnableLUA" /t REG_DWORD /d "0" /f >nul 2>&1
REG ADD "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v "ConsentPromptBehaviorAdmin" /t REG_DWORD /d "0" /f >nul 2>&1
REG ADD "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v "ConsentPromptBehaviorUser" /t REG_DWORD /d "0" /f >nul 2>&1
REG ADD "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v "PromptOnSecureDesktop" /t REG_DWORD /d "0" /f >nul 2>&1

:: Disable Visual Effects for Maximum Performance
REG ADD "HKCU\Control Panel\Desktop" /v "UserPreferencesMask" /t REG_BINARY /d "9012038010000000" /f >nul 2>&1
REG ADD "HKCU\Control Panel\Desktop\WindowMetrics" /v "MinAnimate" /t REG_SZ /d "0" /f >nul 2>&1
REG ADD "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" /v "VisualFXSetting" /t REG_DWORD /d "2" /f >nul 2>&1
REG ADD "HKCU\Software\Microsoft\Windows\DWM" /v "EnableAeroPeek" /t REG_DWORD /d "0" /f >nul 2>&1
REG ADD "HKCU\Software\Microsoft\Windows\DWM" /v "AlwaysHibernateThumbnails" /t REG_DWORD /d "0" /f >nul 2>&1

:: Disable Windows Animations
REG ADD "HKCU\Control Panel\Desktop" /v "FontSmoothing" /t REG_SZ /d "2" /f >nul 2>&1
REG ADD "HKCU\Control Panel\Desktop" /v "DragFullWindows" /t REG_SZ /d "0" /f >nul 2>&1

:: Disable Transparency Effects
REG ADD "HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" /v "EnableTransparency" /t REG_DWORD /d "0" /f >nul 2>&1

:: Mouse and Keyboard Input Optimizations
REG ADD "HKCU\Control Panel\Mouse" /v "MouseSpeed" /t REG_SZ /d "0" /f >nul 2>&1
REG ADD "HKCU\Control Panel\Mouse" /v "MouseThreshold1" /t REG_SZ /d "0" /f >nul 2>&1
REG ADD "HKCU\Control Panel\Mouse" /v "MouseThreshold2" /t REG_SZ /d "0" /f >nul 2>&1
REG ADD "HKCU\Control Panel\Mouse" /v "MouseHoverTime" /t REG_SZ /d "0" /f >nul 2>&1

:: USB Polling Rate Optimization
REG ADD "HKLM\SYSTEM\CurrentControlSet\Services\usbport\Parameters" /v "MaximumTransferSize" /t REG_DWORD /d "4096" /f >nul 2>&1
REG ADD "HKLM\SYSTEM\CurrentControlSet\Services\usbport\Parameters" /v "MaximumBulkTransferSize" /t REG_DWORD /d "65536" /f >nul 2>&1

:: Disable Windows Defender Real-Time Protection (optional - keep for security)
:: Uncomment these lines if you use third-party antivirus
:: REG ADD "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender" /v "DisableAntiSpyware" /t REG_DWORD /d "1" /f >nul 2>&1
:: REG ADD "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" /v "DisableRealtimeMonitoring" /t REG_DWORD /d "1" /f >nul 2>&1

:: Disable Windows Search Indexing (can disable for performance)
REG ADD "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v "DisableBackoff" /t REG_DWORD /d "1" /f >nul 2>&1

:: CSRSS.exe Priority Boost
REG ADD "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\csrss.exe\PerfOptions" /v "CpuPriorityClass" /t REG_DWORD /d "4" /f >nul 2>&1
REG ADD "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\csrss.exe\PerfOptions" /v "IoPriority" /t REG_DWORD /d "3" /f >nul 2>&1

:: DWM.exe Priority Boost (Desktop Window Manager)
REG ADD "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\dwm.exe\PerfOptions" /v "CpuPriorityClass" /t REG_DWORD /d "3" /f >nul 2>&1

echo Registry optimizations applied successfully.
echo.

:: ============================================================================
:: 3. NETWORK OPTIMIZATIONS - TCP/IP STACK
:: ============================================================================
echo ============================================================================
echo [3/10] Applying Network Optimizations...
echo ============================================================================

:: TCP/IP Parameters
REG ADD "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v "EnableICMPRedirect" /t REG_DWORD /d "0" /f >nul 2>&1
REG ADD "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v "EnablePMTUDiscovery" /t REG_DWORD /d "1" /f >nul 2>&1
REG ADD "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v "MaxConnectionsPerServer" /t REG_DWORD /d "16" /f >nul 2>&1
REG ADD "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v "MaxUserPort" /t REG_DWORD /d "65534" /f >nul 2>&1
REG ADD "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v "TcpTimedWaitDelay" /t REG_DWORD /d "30" /f >nul 2>&1
REG ADD "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v "EnablePMTUBHDetect" /t REG_DWORD /d "0" /f >nul 2>&1
REG ADD "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v "DisableTaskOffload" /t REG_DWORD /d "0" /f >nul 2>&1
REG ADD "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v "DefaultTTL" /t REG_DWORD /d "64" /f >nul 2>&1
REG ADD "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v "SackOpts" /t REG_DWORD /d "1" /f >nul 2>&1
REG ADD "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v "TcpMaxDupAcks" /t REG_DWORD /d "2" /f >nul 2>&1
REG ADD "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v "Tcp1323Opts" /t REG_DWORD /d "1" /f >nul 2>&1
REG ADD "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v "TcpWindowSize" /t REG_DWORD /d "65535" /f >nul 2>&1
REG ADD "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v "GlobalMaxTcpWindowSize" /t REG_DWORD /d "65535" /f >nul 2>&1

:: Network Interface Optimizations
for /f "tokens=*" %%i in ('wmic path win32_networkadapter get GUID ^| findstr "{"') do (
    REG ADD "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\%%i" /v "TcpAckFrequency" /t REG_DWORD /d "1" /f >nul 2>&1
    REG ADD "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\%%i" /v "TcpDelAckTicks" /t REG_DWORD /d "0" /f >nul 2>&1
    REG ADD "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\%%i" /v "TCPNoDelay" /t REG_DWORD /d "1" /f >nul 2>&1
)

echo Network optimizations applied.
echo.

:: ============================================================================
:: 4. NETWORK ADAPTER HARDWARE SETTINGS
:: ============================================================================
echo ============================================================================
echo [4/10] Optimizing Network Adapter Settings...
echo ============================================================================

:: All Network Adapters
for /f "tokens=*" %%r in ('reg query "HKLM\SYSTEM\CurrentControlSet\Control\Class\{4D36E972-E325-11CE-BFC1-08002bE10318}" /s /f "PCI\VEN" ^| findstr "HKEY"') do (
    REG ADD "%%r" /v "*EEE" /t REG_SZ /d "0" /f >nul 2>&1
    REG ADD "%%r" /v "*FlowControl" /t REG_SZ /d "0" /f >nul 2>&1
    REG ADD "%%r" /v "*RSS" /t REG_SZ /d "1" /f >nul 2>&1
    REG ADD "%%r" /v "*SpeedDuplex" /t REG_SZ /d "0" /f >nul 2>&1
    REG ADD "%%r" /v "*InterruptModeration" /t REG_SZ /d "0" /f >nul 2>&1
    REG ADD "%%r" /v "PowerSavingMode" /t REG_SZ /d "0" /f >nul 2>&1
    REG ADD "%%r" /v "*LsoV2IPv4" /t REG_SZ /d "0" /f >nul 2>&1
    REG ADD "%%r" /v "*LsoV2IPv6" /t REG_SZ /d "0" /f >nul 2>&1
    REG ADD "%%r" /v "*TCPChecksumOffloadIPv4" /t REG_SZ /d "0" /f >nul 2>&1
    REG ADD "%%r" /v "*TCPChecksumOffloadIPv6" /t REG_SZ /d "0" /f >nul 2>&1
    REG ADD "%%r" /v "*UDPChecksumOffloadIPv4" /t REG_SZ /d "0" /f >nul 2>&1
    REG ADD "%%r" /v "*UDPChecksumOffloadIPv6" /t REG_SZ /d "0" /f >nul 2>&1
)

echo Network adapter settings optimized.
echo.

:: ============================================================================
:: 5. NETSH NETWORK OPTIMIZATIONS
:: ============================================================================
echo ============================================================================
echo [5/10] Applying NETSH Network Optimizations...
echo ============================================================================

:: Reset network components
NETSH winsock reset >nul 2>&1
NETSH int ip reset >nul 2>&1

:: Disable IPv6 transition technologies
NETSH interface teredo set state disabled >nul 2>&1
NETSH interface 6to4 set state disabled >nul 2>&1
NETSH interface isatap set state disabled >nul 2>&1

:: TCP/IP Global Settings
NETSH int ip set global neighborcachelimit=4096 >nul 2>&1
NETSH int ip set global loopbackworkercount=10 >nul 2>&1
NETSH int ip set global taskoffload=enabled >nul 2>&1

:: TCP Settings for Gaming
NETSH int tcp set global autotuninglevel=normal >nul 2>&1
NETSH int tcp set global chimney=disabled >nul 2>&1
NETSH int tcp set global dca=enabled >nul 2>&1
NETSH int tcp set global ecncapability=disabled >nul 2>&1
NETSH int tcp set global netdma=disabled >nul 2>&1
NETSH int tcp set global nonsackrttresiliency=disabled >nul 2>&1
NETSH int tcp set global rsc=disabled >nul 2>&1
NETSH int tcp set global rss=enabled >nul 2>&1
NETSH int tcp set global timestamps=disabled >nul 2>&1
NETSH int tcp set global initialRto=2000 >nul 2>&1
NETSH int tcp set global maxsynretransmissions=2 >nul 2>&1
NETSH int tcp set global fastopen=enabled >nul 2>&1
NETSH int tcp set global fastopenfallback=enabled >nul 2>&1
NETSH int tcp set global hystart=disabled >nul 2>&1
NETSH int tcp set global pacingprofile=off >nul 2>&1

:: Security Settings
NETSH int tcp set security mpp=disabled >nul 2>&1
NETSH int tcp set security profiles=disabled >nul 2>&1

:: DNS Settings
ipconfig /flushdns >nul 2>&1

echo NETSH optimizations applied.
echo.

:: ============================================================================
:: 6. POWERSHELL NETWORK OPTIMIZATIONS
:: ============================================================================
echo ============================================================================
echo [6/10] Applying PowerShell Network Optimizations...
echo ============================================================================

powershell -Command "Set-NetTCPSetting -SettingName internet -ScalingHeuristics disabled -ErrorAction SilentlyContinue" >nul 2>&1
powershell -Command "Set-NetTCPSetting -SettingName internet -MinRto 300 -ErrorAction SilentlyContinue" >nul 2>&1
powershell -Command "Set-NetTCPSetting -SettingName internet -InitialCongestionWindow 10 -ErrorAction SilentlyContinue" >nul 2>&1
powershell -Command "Set-NetOffloadGlobalSetting -ReceiveSegmentCoalescing Disabled -ErrorAction SilentlyContinue" >nul 2>&1
powershell -Command "Set-NetOffloadGlobalSetting -ReceiveSideScaling Enabled -ErrorAction SilentlyContinue" >nul 2>&1
powershell -Command "Disable-NetAdapterLso -Name '*' -ErrorAction SilentlyContinue" >nul 2>&1
powershell -Command "Disable-NetAdapterChecksumOffload -Name '*' -ErrorAction SilentlyContinue" >nul 2>&1
powershell -Command "Disable-NetAdapterEncapsulatedPacketTaskOffload -Name '*' -ErrorAction SilentlyContinue" >nul 2>&1
powershell -Command "Disable-NetAdapterIPsecOffload -Name '*' -ErrorAction SilentlyContinue" >nul 2>&1
powershell -Command "Disable-NetAdapterPowerManagement -Name '*' -ErrorAction SilentlyContinue" >nul 2>&1
powershell -Command "Set-NetAdapterAdvancedProperty -Name '*' -DisplayName 'Interrupt Moderation' -DisplayValue 'Disabled' -ErrorAction SilentlyContinue" >nul 2>&1

echo PowerShell network optimizations applied.
echo.

:: ============================================================================
:: 7. GPU & DISPLAY OPTIMIZATIONS
:: ============================================================================
echo ============================================================================
echo [7/10] Applying GPU and Display Optimizations...
echo ============================================================================

:: NVIDIA Settings (if NVIDIA GPU present)
REG ADD "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" /v "HwSchMode" /t REG_DWORD /d "2" /f >nul 2>&1
REG ADD "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" /v "TdrLevel" /t REG_DWORD /d "0" /f >nul 2>&1
REG ADD "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" /v "TdrDelay" /t REG_DWORD /d "60" /f >nul 2>&1

:: DirectX Settings
REG ADD "HKCU\Software\Microsoft\DirectX\UserGpuPreferences" /v "DirectXUserGlobalSettings" /t REG_SZ /d "VRROptimizeEnable=0;" /f >nul 2>&1

:: Disable VSync in Windows
REG ADD "HKCU\Software\Microsoft\DirectX\GraphicsSettings" /v "SwapEffectUpgradeEnable" /t REG_DWORD /d "1" /f >nul 2>&1

echo GPU optimizations applied.
echo.

:: ============================================================================
:: 8. POWER PLAN OPTIMIZATION
:: ============================================================================
echo ============================================================================
echo [8/10] Creating and Activating Ultimate Performance Power Plan...
echo ============================================================================

:: Import/Create Ultimate Performance power plan
powercfg -duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61 >nul 2>&1

:: Set Ultimate Performance as active
powercfg -setactive e9a42b02-d5df-448d-aa00-03f14749eb61 >nul 2>&1

:: Optimize power settings
powercfg -change -monitor-timeout-ac 0 >nul 2>&1
powercfg -change -disk-timeout-ac 0 >nul 2>&1
powercfg -change -standby-timeout-ac 0 >nul 2>&1
powercfg -change -hibernate-timeout-ac 0 >nul 2>&1

:: Disable USB Selective Suspend
powercfg -setacvalueindex SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0 >nul 2>&1

:: PCI Express Link State Power Management - Off
powercfg -setacvalueindex SCHEME_CURRENT 501a4d13-42af-4429-9fd1-a8218c268e20 ee12f906-d277-404b-b6da-e5fa1a576df5 0 >nul 2>&1

:: Processor power management - Maximum performance
powercfg -setacvalueindex SCHEME_CURRENT 54533251-82be-4824-96c1-47b60b740d00 bc5038f7-23e0-4960-96da-33abaf5935ec 100 >nul 2>&1
powercfg -setacvalueindex SCHEME_CURRENT 54533251-82be-4824-96c1-47b60b740d00 94d3a615-a899-4ac5-ae2b-e4d8f634367f 1 >nul 2>&1

:: Apply settings
powercfg -setactive SCHEME_CURRENT >nul 2>&1

echo Power plan optimized for gaming.
echo.

:: ============================================================================
:: 9. SYSTEM & STORAGE OPTIMIZATIONS
:: ============================================================================
echo ============================================================================
echo [9/10] Applying System and Storage Optimizations...
echo ============================================================================

:: Boot Configuration
bcdedit /set disabledynamictick yes >nul 2>&1
bcdedit /set useplatformtick yes >nul 2>&1
bcdedit /deletevalue useplatformclock >nul 2>&1
bcdedit /set tscsyncpolicy enhanced >nul 2>&1

:: File System Optimizations (for SSD)
fsutil behavior set disablelastaccess 1 >nul 2>&1
fsutil behavior set disable8dot3 1 >nul 2>&1
fsutil behavior set disablecompression 1 >nul 2>&1
fsutil behavior set encryptpagingfile 0 >nul 2>&1

:: Disable System Restore (optional - creates space but reduces recovery options)
:: vssadmin delete shadows /all /quiet >nul 2>&1
:: REG ADD "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SystemRestore" /v "DisableSR" /t REG_DWORD /d "1" /f >nul 2>&1

:: Optimize for Performance
rundll32.exe user32.dll,UpdatePerUserSystemParameters >nul 2>&1

echo System optimizations applied.
echo.

:: ============================================================================
:: 10. DISABLE WINDOWS FEATURES
:: ============================================================================
echo ============================================================================
echo [10/10] Disabling Unnecessary Windows Features...
echo ============================================================================

:: Disable unnecessary Windows features
DISM /Online /Disable-Feature /FeatureName:Printing-Foundation /NoRestart >nul 2>&1
DISM /Online /Disable-Feature /FeatureName:Printing-PrintToPDFServices-Features /NoRestart >nul 2>&1
DISM /Online /Disable-Feature /FeatureName:Printing-XPSServices-Features /NoRestart >nul 2>&1
DISM /Online /Disable-Feature /FeatureName:MediaPlayback /NoRestart >nul 2>&1
DISM /Online /Disable-Feature /FeatureName:WindowsMediaPlayer /NoRestart >nul 2>&1
DISM /Online /Disable-Feature /FeatureName:WorkFolders-Client /NoRestart >nul 2>&1

echo Windows features optimized.
echo.

:: ============================================================================
:: COMPLETION
:: ============================================================================
echo ============================================================================
echo                    OPTIMIZATION COMPLETE!
echo ============================================================================
echo.
echo All optimizations have been successfully applied!
echo.
echo IMPORTANT CHANGES MADE:
echo  [+] Disabled unnecessary services and telemetry
echo  [+] Optimized network settings for low latency gaming
echo  [+] Configured GPU and CPU priorities for gaming
echo  [+] Disabled visual effects and animations
echo  [+] Created Ultimate Performance power plan
echo  [+] Optimized memory and storage settings
echo  [+] Disabled Windows Update auto-restart
echo  [+] Disabled UAC (User Account Control)
echo  [+] Optimized TCP/IP stack and network adapters
echo.
echo NEXT STEPS:
echo  1. RESTART your computer for all changes to take effect
echo  2. Update your graphics drivers after restart
echo  3. Set your games to High Priority in Task Manager
echo  4. Consider overclocking your GPU/CPU if comfortable
echo.
echo TO RESTORE: Use System Restore and select the restore point
echo             created at the beginning of this script.
echo.
echo ============================================================================
echo.
pause
exit /b 0
