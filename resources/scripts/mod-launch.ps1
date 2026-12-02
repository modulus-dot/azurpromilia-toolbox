# Starts Azur Promilia and loads the Mod loader DLL into it (run elevated by src/main/mods/launch.ts).
# Same steps as the standalone package that was verified in game (AP_Mod_Standalone\start.ps1):
#   inject: CreateProcess (suspended unless delayMs > 0) -> VirtualAllocEx/WriteProcessMemory -> CreateRemoteThread(LoadLibraryW) -> resume
#   hook:   SetWindowsHookEx(WH_CBT, CBTProc of the DLL) -> start the game -> unhook once the DLL is mapped (or on timeout)
# Request (JSON file): gameExe, dll, extraDlls (optional, loaded after dll by remote-thread LoadLibraryW in both modes,
# e.g. the AzurLua host), args, mode ('inject'|'hook'), delayMs, hookTimeoutSec, result (path for the result JSON).
# -ShareFor <pid>: (started by this script, elevated) waits for the loader's "Rocket" shared memory in that game and
# opens it to the signed-in user at medium integrity, so the unelevated toolbox can switch Mods live (see live.ts).
param([string]$Request, [int]$ShareFor = 0)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

if ($ShareFor -gt 0) {
    Add-Type -TypeDefinition @'
using System; using System.Runtime.InteropServices;
public static class AzurModShare {
  [DllImport("kernel32", SetLastError = true, CharSet = CharSet.Ansi)] static extern IntPtr OpenFileMappingA(uint access, bool inherit, string name);
  [DllImport("kernel32")] static extern bool CloseHandle(IntPtr h);
  [DllImport("advapi32", SetLastError = true, CharSet = CharSet.Unicode)] static extern bool ConvertStringSecurityDescriptorToSecurityDescriptorW(string sddl, uint rev, out IntPtr sd, IntPtr size);
  [DllImport("advapi32", SetLastError = true)] static extern bool SetKernelObjectSecurity(IntPtr h, uint info, IntPtr sd);
  [DllImport("kernel32")] static extern IntPtr LocalFree(IntPtr p);
  // 0 = not there yet, 1 = done, negative = Win32 error while changing it
  public static int Share(string userSid) {
    IntPtr h = OpenFileMappingA(0x00020000 | 0x00040000 | 0x00080000, false, "Rocket"); // READ_CONTROL | WRITE_DAC | WRITE_OWNER
    if (h == IntPtr.Zero) return 0;
    try {
      IntPtr sd;
      string sddl = "D:(A;;GA;;;SY)(A;;GA;;;BA)(A;;GA;;;" + userSid + ")S:(ML;;NW;;;ME)";
      if (!ConvertStringSecurityDescriptorToSecurityDescriptorW(sddl, 1, out sd, IntPtr.Zero)) return -Marshal.GetLastWin32Error();
      try { if (!SetKernelObjectSecurity(h, 0x4 | 0x10, sd)) return -Marshal.GetLastWin32Error(); } // DACL | LABEL
      finally { LocalFree(sd); }
      return 1;
    } finally { CloseHandle(h); }
  }
}
'@
    $sid = [Security.Principal.WindowsIdentity]::GetCurrent().User.Value
    $deadline = (Get-Date).AddMinutes(5)
    while ((Get-Date) -lt $deadline -and (Get-Process -Id $ShareFor -ErrorAction SilentlyContinue)) {
        if ([AzurModShare]::Share($sid) -ne 0) { break }
        Start-Sleep -Milliseconds 100
    }
    exit 0
}

$req = Get-Content -LiteralPath $Request -Raw -Encoding UTF8 | ConvertFrom-Json
$out = [ordered]@{ ok = $false }
function Save-Result {
    $json = $out | ConvertTo-Json -Compress
    [IO.File]::WriteAllText([string]$req.result, $json, (New-Object Text.UTF8Encoding($false)))
}
function Stop-Launch([string]$code, [string]$detail) {
    $out.ok = $false; $out.code = $code; $out.detail = $detail
    Save-Result
    exit 2
}

try {
    $admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    # Normally elevated: started without it, the game hands over to a fresh copy of itself within seconds and the
    # loader is lost (seen 2026-11-29). requireAdmin = false is kept for testing that path.
    if (-not $Request) { Stop-Launch 'missing' 'no request' }
    if ($req.requireAdmin -and -not $admin) { Stop-Launch 'admin' 'not running as administrator' }
    $out.elevated = [bool]$admin
    if (-not [Environment]::Is64BitProcess) { Stop-Launch 'arch' 'not a 64-bit PowerShell' }
    $GameExe = [string]$req.gameExe
    $Dll = [string]$req.dll
    if (-not (Test-Path -LiteralPath $GameExe -PathType Leaf)) { Stop-Launch 'missing' $GameExe }
    if (-not (Test-Path -LiteralPath $Dll -PathType Leaf)) { Stop-Launch 'missing' $Dll }
    $ExtraDlls = @(@($req.extraDlls) | Where-Object { $_ } | ForEach-Object { [string]$_ })
    if ($ExtraDlls.Count -gt 8) { Stop-Launch 'missing' 'too many extra DLLs' }
    foreach ($extra in $ExtraDlls) {
        if (-not [IO.Path]::IsPathRooted($extra) -or [IO.Path]::GetExtension($extra) -ine '.dll' -or -not (Test-Path -LiteralPath $extra -PathType Leaf)) { Stop-Launch 'missing' $extra }
    }
    if ([IO.Path]::GetFileName($GameExe) -inotmatch '^AzurPromilia(JP)?\.exe$') { Stop-Launch 'missing' $GameExe }
    if (Get-Process -Name 'AzurPromilia','AzurPromiliaJP' -ErrorAction SilentlyContinue) { Stop-Launch 'running' 'Game is already running' }
    $Mode = [string]$req.mode
    $DelayMs = [int]$req.delayMs
    $HookTimeoutSec = [int]$req.hookTimeoutSec
    $GameArgs = [string]$req.args

    Add-Type -TypeDefinition @'
using System; using System.Text; using System.Runtime.InteropServices;
public static class AzurModLoader {
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
  struct SI { public int cb; public string r, d, t; public int x, y, xs, ys, xc, yc, fa, fl; public short sw, r2; public IntPtr r3, i, o, e; }
  [StructLayout(LayoutKind.Sequential)] public struct PI { public IntPtr hProcess, hThread; public int pid, tid; }
  [DllImport("kernel32", SetLastError = true, CharSet = CharSet.Unicode)]
  static extern bool CreateProcessW(string app, StringBuilder cmd, IntPtr pa, IntPtr ta, bool inherit, uint flags, IntPtr env, string cwd, ref SI si, out PI pi);
  [DllImport("kernel32", SetLastError = true, CharSet = CharSet.Unicode)] static extern IntPtr LoadLibraryW(string p);
  [DllImport("kernel32", CharSet = CharSet.Unicode)] static extern IntPtr GetModuleHandleW(string n);
  [DllImport("kernel32", CharSet = CharSet.Ansi)] static extern IntPtr GetProcAddress(IntPtr h, string n);
  [DllImport("kernel32", SetLastError = true)] static extern IntPtr VirtualAllocEx(IntPtr h, IntPtr a, UIntPtr s, uint t, uint p);
  [DllImport("kernel32", SetLastError = true)] static extern bool WriteProcessMemory(IntPtr h, IntPtr a, byte[] b, UIntPtr s, out UIntPtr w);
  [DllImport("kernel32", SetLastError = true)] static extern IntPtr CreateRemoteThread(IntPtr h, IntPtr a, UIntPtr s, IntPtr fn, IntPtr p, uint f, out uint id);
  [DllImport("kernel32")] static extern uint WaitForSingleObject(IntPtr h, uint ms);
  [DllImport("kernel32")] static extern bool GetExitCodeThread(IntPtr h, out uint c);
  [DllImport("kernel32")] public static extern uint ResumeThread(IntPtr h);
  [DllImport("kernel32")] public static extern bool CloseHandle(IntPtr h);
  [DllImport("user32", SetLastError = true)] static extern IntPtr SetWindowsHookExW(int id, IntPtr fn, IntPtr mod, uint tid);
  [DllImport("user32")] public static extern bool UnhookWindowsHookEx(IntPtr h);
  [DllImport("kernel32", SetLastError = true, CharSet = CharSet.Ansi)] static extern IntPtr OpenFileMappingA(uint access, bool inherit, string name);
  [DllImport("advapi32", SetLastError = true, CharSet = CharSet.Unicode)] static extern bool ConvertStringSecurityDescriptorToSecurityDescriptorW(string sddl, uint rev, out IntPtr sd, IntPtr size);
  [DllImport("advapi32", SetLastError = true)] static extern bool SetKernelObjectSecurity(IntPtr h, uint info, IntPtr sd);
  [DllImport("kernel32")] static extern IntPtr LocalFree(IntPtr p);

  public static int ShareRocket(string userSid) {
    IntPtr h = OpenFileMappingA(0x00020000 | 0x00040000 | 0x00080000, false, "Rocket");
    if (h == IntPtr.Zero) return 0;
    try {
      IntPtr sd;
      string sddl = "D:(A;;GA;;;SY)(A;;GA;;;BA)(A;;GA;;;" + userSid + ")S:(ML;;NW;;;ME)";
      if (!ConvertStringSecurityDescriptorToSecurityDescriptorW(sddl, 1, out sd, IntPtr.Zero)) return -Marshal.GetLastWin32Error();
      try { if (!SetKernelObjectSecurity(h, 0x4 | 0x10, sd)) return -Marshal.GetLastWin32Error(); }
      finally { LocalFree(sd); }
      return 1;
    } finally { CloseHandle(h); }
  }

  public static PI Start(string exe, string args, bool suspended) {
    var si = new SI(); si.cb = Marshal.SizeOf(typeof(SI));
    PI pi; var cmd = new StringBuilder("\"" + exe + "\" " + args);
    if (!CreateProcessW(exe, cmd, IntPtr.Zero, IntPtr.Zero, false, suspended ? 4u : 0u, IntPtr.Zero,
                        System.IO.Path.GetDirectoryName(exe), ref si, out pi))
      throw new Exception("CreateProcess failed, Win32 error " + Marshal.GetLastWin32Error());
    return pi;
  }
  public static uint Inject(IntPtr hProc, string dll) {
    byte[] b = Encoding.Unicode.GetBytes(dll + "\0");
    IntPtr mem = VirtualAllocEx(hProc, IntPtr.Zero, (UIntPtr)b.Length, 0x3000, 0x04);
    if (mem == IntPtr.Zero) throw new Exception("VirtualAllocEx failed: " + Marshal.GetLastWin32Error());
    UIntPtr w; if (!WriteProcessMemory(hProc, mem, b, (UIntPtr)b.Length, out w)) throw new Exception("WriteProcessMemory failed: " + Marshal.GetLastWin32Error());
    IntPtr ll = GetProcAddress(GetModuleHandleW("kernel32.dll"), "LoadLibraryW");
    uint tid; IntPtr th = CreateRemoteThread(hProc, IntPtr.Zero, UIntPtr.Zero, ll, mem, 0, out tid);
    if (th == IntPtr.Zero) throw new Exception("CreateRemoteThread failed: " + Marshal.GetLastWin32Error());
    WaitForSingleObject(th, 30000); uint code; GetExitCodeThread(th, out code); CloseHandle(th);
    if (code == 0) throw new Exception("LoadLibraryW returned NULL inside the game");
    return code;
  }
  public static IntPtr InstallHook(string dll) {
    IntPtr mod = LoadLibraryW(dll);
    if (mod == IntPtr.Zero) throw new Exception("LoadLibrary failed: " + Marshal.GetLastWin32Error());
    IntPtr proc = GetProcAddress(mod, "CBTProc");
    if (proc == IntPtr.Zero) throw new Exception("DLL has no CBTProc export");
    IntPtr h = SetWindowsHookExW(5 /* WH_CBT */, proc, mod, 0);
    if (h == IntPtr.Zero) throw new Exception("SetWindowsHookEx failed: " + Marshal.GetLastWin32Error());
    return h;
  }
}
'@

    function Test-Loaded([int]$procId, [string]$path = $Dll) {
        try { return [bool]((Get-Process -Id $procId).Modules | Where-Object { $_.FileName -ieq $path }) } catch { return $false }
    }
    # Extra DLLs go in after the loader, with the same remote-thread LoadLibraryW; a failure leaves the game running.
    $extraResults = @()
    function Add-Extras($hProcess) {
        foreach ($extra in $ExtraDlls) {
            $item = [ordered]@{ path = $extra; injected = $false; loaded = $false }
            try { [AzurModLoader]::Inject($hProcess, $extra) | Out-Null; $item.injected = $true } catch { $item.detail = $_.Exception.Message }
            $script:extraResults += $item
        }
    }

    $log = Join-Path ([IO.Path]::GetDirectoryName($Dll)) 'd3d11_log.txt'
    if (Test-Path -LiteralPath $log) { Remove-Item -LiteralPath $log -Force -ErrorAction SilentlyContinue }

    if ($Mode -eq 'hook') {
        try { $hook = [AzurModLoader]::InstallHook($Dll) } catch { Stop-Launch 'hook' $_.Exception.Message }
        try {
            try { $pi = [AzurModLoader]::Start($GameExe, $GameArgs, $false) } catch { $m = $_.Exception.Message; if ($m -match 'error 740') { Stop-Launch 'elevation' $m } else { Stop-Launch 'create' $m } }
            $deadline = (Get-Date).AddSeconds($HookTimeoutSec)
            while ((Get-Date) -lt $deadline -and -not (Test-Loaded $pi.pid)) { Start-Sleep -Milliseconds 500 }
            $out.injected = (Test-Loaded $pi.pid)
        } finally { [AzurModLoader]::UnhookWindowsHookEx($hook) | Out-Null }
        if ($ExtraDlls.Count -and (Get-Process -Id $pi.pid -ErrorAction SilentlyContinue)) { Add-Extras $pi.hProcess }
    } else {
        $suspended = ($DelayMs -le 0)
        try { $pi = [AzurModLoader]::Start($GameExe, $GameArgs, $suspended) } catch { $m = $_.Exception.Message; if ($m -match 'error 740') { Stop-Launch 'elevation' $m } else { Stop-Launch 'create' $m } }
        try {
            if (-not $suspended) { Start-Sleep -Milliseconds $DelayMs }
            # Low 32 bits of the HMODULE LoadLibraryW returned; compared with our module below, because a d3d11
            # interceptor already in the game (OptiScaler hooks LoadLibrary by file name) can hand back another d3d11.dll.
            $script:returned = [AzurModLoader]::Inject($pi.hProcess, $Dll)
            $out.injected = $true
        } catch {
            # The game keeps running without Mods, as with Rocket.
            $out.injected = $false
            $out.detail = $_.Exception.Message
        }
        try {
            # Independent of the loader. For AzurLua this is AzurLuaBootstrap.dll, which waits inside the game until IL2CPP is up
            # and only then loads the host (loading the host itself here crashed il2cpp_init).
            if ($ExtraDlls.Count) { Add-Extras $pi.hProcess }
        } finally {
            if ($suspended) { [AzurModLoader]::ResumeThread($pi.hThread) | Out-Null }
        }
    }
    [AzurModLoader]::CloseHandle($pi.hThread) | Out-Null
    [AzurModLoader]::CloseHandle($pi.hProcess) | Out-Null
    $out.pid = $pi.pid

    $sid = [Security.Principal.WindowsIdentity]::GetCurrent().User.Value
    $shared = $false
    # Wait up to 5s to confirm the game stays alive with the loader; share "Rocket" inline as soon as it appears.
    $waitUntil = (Get-Date).AddSeconds(5)
    while ((Get-Date) -lt $waitUntil) {
        if ($admin -and -not $shared -and ([AzurModLoader]::ShareRocket($sid) -ne 0)) { $shared = $true }
        if (-not (Get-Process -Id $pi.pid -ErrorAction SilentlyContinue)) { break }
        Start-Sleep -Milliseconds 150
    }
    $out.loaded = (Test-Loaded $pi.pid)
    foreach ($item in $extraResults) { $item.loaded = (Test-Loaded $pi.pid $item.path) }
    if ($ExtraDlls.Count) { $out.extras = @($extraResults) }
    # A game that exits within seconds usually handed over to another copy (e.g. one the official launcher started).
    $out.exited = -not [bool](Get-Process -Id $pi.pid -ErrorAction SilentlyContinue)
    # Graphics modules in the game, for diagnosing other add-ons (OptiScaler, ReShade) next to the Mod loader.
    try {
        $mods = @((Get-Process -Id $pi.pid).Modules | Where-Object { $_.ModuleName -match '^(d3d11|dxgi|winmm|d3d12|d3d11on12|OptiScaler|ReShade.*|dlss5.*)\.(dll|addon64)$' -or $_.FileName -ieq $Dll })
        $out.modules = @($mods | ForEach-Object { $_.FileName })
        if ($script:returned) {
            $mine = $mods | Where-Object { $_.FileName -ieq $Dll } | Select-Object -First 1
            $other = $mods | Where-Object { ([uint64]$_.BaseAddress.ToInt64() -band 0xFFFFFFFF) -eq [uint64]$script:returned } | Select-Object -First 1
            if ($other -and -not ($mine -and $other.FileName -ieq $mine.FileName)) { $out.redirectedTo = $other.FileName }
        }
    } catch { }
    $out.log = (Test-Path -LiteralPath $log)
    $out.ok = $true
    Save-Result
    # Elevated game: if "Rocket" shared memory did not exist yet during startup, keep a background watcher for it.
    if ($admin -and -not $shared -and $out.loaded -and -not $out.exited) {
        try { Start-Process -FilePath (Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe') -WindowStyle Hidden -ArgumentList ('-NoProfile -NonInteractive -ExecutionPolicy Bypass -File "' + $PSCommandPath + '" -ShareFor ' + $pi.pid) } catch { }
    }
    exit 0
} catch {
    $e = $_.Exception; while ($e.InnerException) { $e = $e.InnerException }
    Stop-Launch 'error' $e.Message
}
